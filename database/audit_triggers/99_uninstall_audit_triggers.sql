-- ============================================================================
-- Uninstall script — drops every audit_<table>_<event> trigger.
-- Generated from manifest.yaml by generate.py.
-- ============================================================================

DROP TRIGGER IF EXISTS audit_users_insert;
DROP TRIGGER IF EXISTS audit_users_update;
DROP TRIGGER IF EXISTS audit_users_delete;
DROP TRIGGER IF EXISTS audit_farms_insert;
DROP TRIGGER IF EXISTS audit_farms_update;
DROP TRIGGER IF EXISTS audit_farms_delete;
DROP TRIGGER IF EXISTS audit_rfid_tags_insert;
DROP TRIGGER IF EXISTS audit_rfid_tags_update;
DROP TRIGGER IF EXISTS audit_rfid_tags_delete;
DROP TRIGGER IF EXISTS audit_animals_insert;
DROP TRIGGER IF EXISTS audit_animals_update;
DROP TRIGGER IF EXISTS audit_animals_delete;
DROP TRIGGER IF EXISTS audit_movements_insert;
DROP TRIGGER IF EXISTS audit_movements_update;
DROP TRIGGER IF EXISTS audit_movements_delete;
DROP TRIGGER IF EXISTS audit_health_records_insert;
DROP TRIGGER IF EXISTS audit_health_records_update;
DROP TRIGGER IF EXISTS audit_health_records_delete;
DROP TRIGGER IF EXISTS audit_vaccinations_insert;
DROP TRIGGER IF EXISTS audit_vaccinations_update;
DROP TRIGGER IF EXISTS audit_vaccinations_delete;
DROP TRIGGER IF EXISTS audit_subsidies_insert;
DROP TRIGGER IF EXISTS audit_subsidies_update;
DROP TRIGGER IF EXISTS audit_subsidies_delete;
DROP TRIGGER IF EXISTS audit_inspections_insert;
DROP TRIGGER IF EXISTS audit_inspections_update;
DROP TRIGGER IF EXISTS audit_inspections_delete;
DROP TRIGGER IF EXISTS audit_inspection_missing_tags_insert;
DROP TRIGGER IF EXISTS audit_inspection_missing_tags_update;
DROP TRIGGER IF EXISTS audit_inspection_missing_tags_delete;
DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_insert;
DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_update;
DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_delete;
DROP TRIGGER IF EXISTS audit_inspection_images_insert;
DROP TRIGGER IF EXISTS audit_inspection_images_update;
DROP TRIGGER IF EXISTS audit_inspection_images_delete;
DROP TRIGGER IF EXISTS audit_scan_sessions_insert;
DROP TRIGGER IF EXISTS audit_scan_sessions_update;
DROP TRIGGER IF EXISTS audit_scan_sessions_delete;
DROP TRIGGER IF EXISTS audit_scanned_tags_insert;
DROP TRIGGER IF EXISTS audit_scanned_tags_update;
DROP TRIGGER IF EXISTS audit_scanned_tags_delete;
DROP TRIGGER IF EXISTS audit_notifications_insert;
DROP TRIGGER IF EXISTS audit_notifications_update;
DROP TRIGGER IF EXISTS audit_notifications_delete;
DROP TRIGGER IF EXISTS audit_animal_status_history_insert;
DROP TRIGGER IF EXISTS audit_animal_status_history_update;
DROP TRIGGER IF EXISTS audit_animal_status_history_delete;
