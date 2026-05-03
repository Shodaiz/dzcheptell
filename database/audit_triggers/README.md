# Audit triggers — DB-driven audit_logs

This directory replaces the Java `HibernateAuditListener` with MySQL triggers.
Any backend that writes to the schema (current Spring Boot, future mobile
backend, manual SQL, …) now produces the same `audit_logs` rows.

## Layout

| File | Purpose |
|---|---|
| `manifest.yaml` | Source of truth — list of audited tables and columns. **Edit this**, never edit the generated SQL by hand. |
| `generate.py` | Reads the manifest and emits the install + uninstall scripts. Pure stdlib (no `pip install`). |
| `00_drop_legacy.sql` | Drops `after_animal_health_update` (which used to write audit logs from `database2.sql`). Run once before install. |
| `01_install_audit_triggers.sql` | Generated. Idempotent: every trigger is preceded by `DROP TRIGGER IF EXISTS`. |
| `99_uninstall_audit_triggers.sql` | Generated. Drops all `audit_*` triggers. |

## Per-backend contract

Before any INSERT/UPDATE/DELETE on an audited table within a request/transaction,
run on the same connection:

```sql
SET @audit_user_id := <authenticated user id, or NULL>,
    @audit_ip      := <client IP, normalized; default 'SYSTEM' if unknown>;
```

Forgetting → audit row is still created with `user_id = NULL` and
`ip_address = 'SYSTEM'`. Detect via:

```sql
SELECT COUNT(*) FROM audit_logs
WHERE user_id IS NULL AND ip_address = 'SYSTEM'
  AND created_at > NOW() - INTERVAL 1 HOUR;
```

## Install / re-install

```bash
mysql -u root -p dz_cheptel_db_1 < 00_drop_legacy.sql
python generate.py
mysql -u root -p dz_cheptel_db_1 < 01_install_audit_triggers.sql
```

`generate.py` produces deterministic, sorted output — re-running it on an
unchanged manifest yields a byte-identical SQL file (good for diff/CI).

## Schema-drift check (CI)

```bash
python generate.py --check \
    --db-host localhost --db-name dz_cheptel_db_1 \
    --db-user root --db-pass <pwd>
```

Exits non-zero if any audited table has columns that aren't in the manifest
(or vice versa). Wire into CI to block PRs that add a column to an entity
without updating `manifest.yaml`.

## Audited tables (16)

`users`, `farms`, `animals`, `animal_status_history`, `movements`,
`health_records`, `vaccinations`, `subsidies`, `inspections`,
`inspection_images`, `inspection_missing_tags`, `inspection_unknown_tags`,
`rfid_tags`, `notifications`, `scan_sessions`, `scanned_tags`.

`audit_logs` itself has **no** audit triggers — recursion guard by construction.

## Excluded columns

| Table | Column | Reason |
|---|---|---|
| `users` | `password` | security (avoid logging BCrypt hashes) |
| `users` | `reset_code` | security |
| `users` | `reset_code_expiration` | security |
| `inspections` | `difference` | generated column — auto-recomputes; would create false-positive UPDATE logs |
| `scan_sessions` | `difference` | generated column |

## Casing convention

Trigger output uses **snake_case** (DB column names) — e.g.,
`{"first_name": "Wassim", "farm_id": 5}`. This is a documented change from the
old listener's camelCase output. The frontend `AuditLog.vue` doesn't reference
inner JSON keys, so display still works.

## Phasing

1. **Phase A** (dual-write, verification): listener + triggers both fire.
   Set `audit.use-db-triggers=false` in `application.properties`.
   Expect 2 audit rows per write. Compare via reconciliation script.
2. **Phase B** (triggers-only): set `audit.use-db-triggers=true`. Listener
   becomes a no-op. Expect 1 audit row per write. Soak ≥ 1 week.
3. **Phase C** (cleanup): delete the Java audit package. See plan file.
