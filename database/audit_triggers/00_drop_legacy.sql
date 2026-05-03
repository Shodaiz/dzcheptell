-- ============================================================================
-- Phase A.1 — Drop the legacy audit-writing trigger
-- ============================================================================
-- The trigger `after_animal_health_update` (defined in database2.sql lines
-- 581–597) currently INSERTs into audit_logs whenever an animal's health
-- changes. With the new audit_animals_update trigger installed, keeping this
-- legacy trigger would produce DUPLICATE audit log rows for animal updates.
--
-- Run this script ONCE before installing the new triggers.
-- Idempotent: safe to run multiple times.
-- ============================================================================

DROP TRIGGER IF EXISTS after_animal_health_update;

-- Drop partial audit triggers created by TriggerInitializer.java (superseded by audit_* triggers)
DROP TRIGGER IF EXISTS trg_animals_audit_update;
DROP TRIGGER IF EXISTS trg_users_audit_update;
