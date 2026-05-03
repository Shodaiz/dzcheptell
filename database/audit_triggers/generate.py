#!/usr/bin/env python3
"""
Audit-trigger generator.

Reads `manifest.yaml` and emits two SQL files:
  - 01_install_audit_triggers.sql    (idempotent: DROP IF EXISTS + CREATE)
  - 99_uninstall_audit_triggers.sql  (DROP IF EXISTS only)

Modes:
  python generate.py                 # generate the SQL files
  python generate.py --check ...     # diff manifest vs live DB (CI)

Pure stdlib — no `pip install` required. The manifest parser handles only
the subset of YAML this manifest uses; do not add fancy YAML features without
extending the parser.
"""

import argparse
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).parent
MANIFEST = HERE / "manifest.yaml"
INSTALL_SQL = HERE / "01_install_audit_triggers.sql"
UNINSTALL_SQL = HERE / "99_uninstall_audit_triggers.sql"


# ---------------------------------------------------------------------------
# Tiny YAML parser (handles only the dialect used by manifest.yaml)
# ---------------------------------------------------------------------------

def parse_manifest(path):
    """Parse the manifest. Returns {'tables': [ {table, entity_type, has_updated_at, columns: [...] } ]}."""
    text = path.read_text(encoding="utf-8")
    lines = []
    for raw in text.splitlines():
        # strip full-line comments and trailing comments
        stripped = raw.rstrip()
        # remove trailing inline comment, but only if not inside a brace
        in_brace = False
        out = []
        for ch in stripped:
            if ch == '{':
                in_brace = True
            elif ch == '}':
                in_brace = False
            if ch == '#' and not in_brace:
                break
            out.append(ch)
        cleaned = ''.join(out).rstrip()
        if cleaned.strip() == '' and not raw.startswith('#'):
            continue
        if cleaned.lstrip().startswith('#'):
            continue
        if not cleaned.strip():
            continue
        lines.append(cleaned)

    tables = []
    current = None
    in_columns = False
    for line in lines:
        if line.startswith('tables:'):
            continue
        # detect a new table entry: "  - table: xyz"
        m_table_start = re.match(r'^\s*-\s*table:\s*(\S+)\s*$', line)
        if m_table_start:
            if current:
                tables.append(current)
            current = {'table': m_table_start.group(1), 'columns': []}
            in_columns = False
            continue

        if current is None:
            continue

        # entity_type / has_updated_at on the table-level (or `columns:` opener)
        m_kv = re.match(r'^\s+(\w+):\s*(.*)$', line)
        if m_kv and not line.lstrip().startswith('-'):
            key = m_kv.group(1)
            val = m_kv.group(2).strip()
            if key == 'columns':
                in_columns = True
                continue
            in_columns = False
            current[key] = _coerce(val)
            continue

        # column line: "    - {name: foo, audit: false, ...}"
        m_col = re.match(r'^\s+-\s*\{(.*)\}\s*$', line)
        if m_col and in_columns:
            current['columns'].append(_parse_inline_dict(m_col.group(1)))
            continue

    if current:
        tables.append(current)

    return {'tables': tables}


def _coerce(val):
    """Convert YAML scalar string to Python value."""
    v = val.strip()
    if v.lower() == 'true':
        return True
    if v.lower() == 'false':
        return False
    if v.lower() in ('null', '~', ''):
        return None
    if re.match(r'^-?\d+$', v):
        return int(v)
    # quoted string?
    if (v.startswith('"') and v.endswith('"')) or (v.startswith("'") and v.endswith("'")):
        return v[1:-1]
    return v


def _parse_inline_dict(body):
    """Parse 'name: foo, audit: false, reason: security' into a dict."""
    out = {}
    # split by commas at top level (no nested braces in our manifest)
    for part in body.split(','):
        if ':' not in part:
            continue
        k, v = part.split(':', 1)
        out[k.strip()] = _coerce(v.strip())
    return out


# ---------------------------------------------------------------------------
# SQL emission
# ---------------------------------------------------------------------------

HEADER = """\
-- ============================================================================
-- Audit triggers — DO NOT EDIT BY HAND.
-- Generated from manifest.yaml by generate.py.
-- Re-run after editing the manifest:
--     python generate.py
--
-- Idempotent: every CREATE is preceded by DROP TRIGGER IF EXISTS.
-- ============================================================================

"""

UNINSTALL_HEADER = """\
-- ============================================================================
-- Uninstall script — drops every audit_<table>_<event> trigger.
-- Generated from manifest.yaml by generate.py.
-- ============================================================================

"""


def trigger_name(table, event):
    return f"audit_{table}_{event}"


def insert_trigger(table_def):
    """Build the AFTER INSERT trigger for one table."""
    table = table_def['table']
    entity_type = table_def['entity_type']
    cols = [c for c in table_def['columns'] if c.get('audit', True)]

    # JSON_OBJECT pairs from NEW.*
    pairs = []
    for c in cols:
        pairs.append(f"            '{c['name']}', NEW.{c['name']}")
    json_pairs = ",\n".join(pairs)

    name = trigger_name(table, 'insert')
    return f"""\
DROP TRIGGER IF EXISTS {name};
DELIMITER //
CREATE TRIGGER {name} AFTER INSERT ON {table} FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        '{entity_type}',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
{json_pairs}
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;
"""


def delete_trigger(table_def):
    """Build the AFTER DELETE trigger for one table."""
    table = table_def['table']
    entity_type = table_def['entity_type']
    cols = [c for c in table_def['columns'] if c.get('audit', True)]

    pairs = []
    for c in cols:
        pairs.append(f"            '{c['name']}', OLD.{c['name']}")
    json_pairs = ",\n".join(pairs)

    name = trigger_name(table, 'delete')
    return f"""\
DROP TRIGGER IF EXISTS {name};
DELIMITER //
CREATE TRIGGER {name} AFTER DELETE ON {table} FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        '{entity_type}',
        OLD.id,
        JSON_OBJECT(
{json_pairs}
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;
"""


def update_trigger(table_def):
    """Build the AFTER UPDATE trigger for one table.

    Per-column IF NOT (OLD.x <=> NEW.x) blocks; if any field changed AND the
    table has updated_at, append OLD/NEW updated_at; then insert.
    """
    table = table_def['table']
    entity_type = table_def['entity_type']
    has_updated_at = bool(table_def.get('has_updated_at', False))

    # Updatable columns: must be audited, not pk, not insert_only, not db_managed
    diffable = [
        c for c in table_def['columns']
        if c.get('audit', True)
        and not c.get('pk', False)
        and not c.get('insert_only', False)
        and not c.get('db_managed', False)
    ]

    if not diffable:
        # Tables with no updatable columns (rare — pure junctions like inspection_missing_tags
        # have no updatable fields). Skip generating an UPDATE trigger.
        return None

    blocks = []
    for c in diffable:
        col = c['name']
        blocks.append(f"""\
    IF NOT (OLD.{col} <=> NEW.{col}) THEN
        SET v_old = JSON_SET(v_old, '$.{col}', OLD.{col}),
            v_new = JSON_SET(v_new, '$.{col}', NEW.{col}),
            v_changed = 1;
    END IF;""")
    diff_blocks = "\n".join(blocks)

    if has_updated_at:
        updated_at_block = """\
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

"""
    else:
        updated_at_block = ""

    name = trigger_name(table, 'update')
    return f"""\
DROP TRIGGER IF EXISTS {name};
DELIMITER //
CREATE TRIGGER {name} AFTER UPDATE ON {table} FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

{diff_blocks}

    IF v_changed = 1 THEN
{updated_at_block}\
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            '{entity_type}',
            NEW.id,
            v_old,
            v_new,
            '',
            COALESCE(@audit_ip, 'SYSTEM'),
            NOW(6)
        );
    END IF;
END//
DELIMITER ;
"""


def emit_install(manifest):
    parts = [HEADER]
    for t in manifest['tables']:
        parts.append(f"-- ----- {t['table']} ({t['entity_type']}) -----\n\n")
        parts.append(insert_trigger(t))
        parts.append("\n")
        upd = update_trigger(t)
        if upd:
            parts.append(upd)
            parts.append("\n")
        parts.append(delete_trigger(t))
        parts.append("\n")
    return "".join(parts)


def emit_uninstall(manifest):
    parts = [UNINSTALL_HEADER]
    for t in manifest['tables']:
        for evt in ('insert', 'update', 'delete'):
            if evt == 'update' and update_trigger(t) is None:
                continue
            parts.append(f"DROP TRIGGER IF EXISTS {trigger_name(t['table'], evt)};\n")
    return "".join(parts)


# ---------------------------------------------------------------------------
# CI drift check
# ---------------------------------------------------------------------------

def check_drift(manifest, host, name, user, password):
    """Compare manifest column lists with INFORMATION_SCHEMA. Exit non-zero on diff.

    Requires PyMySQL or mysql-connector — falls back to printing a hint if absent.
    """
    try:
        import pymysql
    except ImportError:
        print("ERROR: --check requires PyMySQL. Install with: pip install pymysql", file=sys.stderr)
        return 2

    conn = pymysql.connect(host=host, user=user, password=password, db=name)
    try:
        cur = conn.cursor()
        ok = True
        for t in manifest['tables']:
            cur.execute(
                "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS "
                "WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s ORDER BY ORDINAL_POSITION",
                (name, t['table']),
            )
            db_cols = {row[0] for row in cur.fetchall()}
            manifest_cols = {c['name'] for c in t['columns']}
            missing = db_cols - manifest_cols
            extra = manifest_cols - db_cols
            if missing or extra:
                ok = False
                print(f"[drift] {t['table']}:", file=sys.stderr)
                if missing:
                    print(f"    in DB but not in manifest: {sorted(missing)}", file=sys.stderr)
                if extra:
                    print(f"    in manifest but not in DB: {sorted(extra)}", file=sys.stderr)
        return 0 if ok else 1
    finally:
        conn.close()


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    p = argparse.ArgumentParser()
    p.add_argument('--check', action='store_true',
                   help='compare manifest against live DB columns (CI mode)')
    p.add_argument('--db-host', default='localhost')
    p.add_argument('--db-name', default='dz_cheptel_db_1')
    p.add_argument('--db-user', default='root')
    p.add_argument('--db-pass', default='')
    args = p.parse_args()

    manifest = parse_manifest(MANIFEST)

    if args.check:
        rc = check_drift(manifest, args.db_host, args.db_name, args.db_user, args.db_pass)
        sys.exit(rc)

    INSTALL_SQL.write_text(emit_install(manifest), encoding='utf-8')
    UNINSTALL_SQL.write_text(emit_uninstall(manifest), encoding='utf-8')
    print(f"Wrote {INSTALL_SQL}")
    print(f"Wrote {UNINSTALL_SQL}")
    print(f"Generated {sum(1 for t in manifest['tables']) * 3} triggers from {len(manifest['tables'])} tables.")


if __name__ == '__main__':
    main()
