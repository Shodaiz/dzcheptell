-- ============================================================================
-- Audit triggers — DO NOT EDIT BY HAND.
-- Generated from manifest.yaml by generate.py.
-- Re-run after editing the manifest:
--     python generate.py
--
-- Idempotent: every CREATE is preceded by DROP TRIGGER IF EXISTS.
-- ============================================================================

-- ----- users (User) -----

DROP TRIGGER IF EXISTS audit_users_insert;
DELIMITER //
CREATE TRIGGER audit_users_insert AFTER INSERT ON users FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'User',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'username', NEW.username,
            'email', NEW.email,
            'first_name', NEW.first_name,
            'last_name', NEW.last_name,
            'phone', NEW.phone,
            'role', NEW.role,
            'is_active', NEW.is_active,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_users_update;
DELIMITER //
CREATE TRIGGER audit_users_update AFTER UPDATE ON users FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.username <=> NEW.username) THEN
        SET v_old = JSON_SET(v_old, '$.username', OLD.username),
            v_new = JSON_SET(v_new, '$.username', NEW.username),
            v_changed = 1;
    END IF;
    IF NOT (OLD.email <=> NEW.email) THEN
        SET v_old = JSON_SET(v_old, '$.email', OLD.email),
            v_new = JSON_SET(v_new, '$.email', NEW.email),
            v_changed = 1;
    END IF;
    IF NOT (OLD.first_name <=> NEW.first_name) THEN
        SET v_old = JSON_SET(v_old, '$.first_name', OLD.first_name),
            v_new = JSON_SET(v_new, '$.first_name', NEW.first_name),
            v_changed = 1;
    END IF;
    IF NOT (OLD.last_name <=> NEW.last_name) THEN
        SET v_old = JSON_SET(v_old, '$.last_name', OLD.last_name),
            v_new = JSON_SET(v_new, '$.last_name', NEW.last_name),
            v_changed = 1;
    END IF;
    IF NOT (OLD.phone <=> NEW.phone) THEN
        SET v_old = JSON_SET(v_old, '$.phone', OLD.phone),
            v_new = JSON_SET(v_new, '$.phone', NEW.phone),
            v_changed = 1;
    END IF;
    IF NOT (OLD.role <=> NEW.role) THEN
        SET v_old = JSON_SET(v_old, '$.role', OLD.role),
            v_new = JSON_SET(v_new, '$.role', NEW.role),
            v_changed = 1;
    END IF;
    IF NOT (OLD.is_active <=> NEW.is_active) THEN
        SET v_old = JSON_SET(v_old, '$.is_active', OLD.is_active),
            v_new = JSON_SET(v_new, '$.is_active', NEW.is_active),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'User',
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

DROP TRIGGER IF EXISTS audit_users_delete;
DELIMITER //
CREATE TRIGGER audit_users_delete AFTER DELETE ON users FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'User',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'username', OLD.username,
            'email', OLD.email,
            'first_name', OLD.first_name,
            'last_name', OLD.last_name,
            'phone', OLD.phone,
            'role', OLD.role,
            'is_active', OLD.is_active,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- farms (Farm) -----

DROP TRIGGER IF EXISTS audit_farms_insert;
DELIMITER //
CREATE TRIGGER audit_farms_insert AFTER INSERT ON farms FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Farm',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'owner_id', NEW.owner_id,
            'name', NEW.name,
            'location', NEW.location,
            'latitude', NEW.latitude,
            'longitude', NEW.longitude,
            'capacity', NEW.capacity,
            'status', NEW.status,
            'is_verified', NEW.is_verified,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_farms_update;
DELIMITER //
CREATE TRIGGER audit_farms_update AFTER UPDATE ON farms FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.owner_id <=> NEW.owner_id) THEN
        SET v_old = JSON_SET(v_old, '$.owner_id', OLD.owner_id),
            v_new = JSON_SET(v_new, '$.owner_id', NEW.owner_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.name <=> NEW.name) THEN
        SET v_old = JSON_SET(v_old, '$.name', OLD.name),
            v_new = JSON_SET(v_new, '$.name', NEW.name),
            v_changed = 1;
    END IF;
    IF NOT (OLD.location <=> NEW.location) THEN
        SET v_old = JSON_SET(v_old, '$.location', OLD.location),
            v_new = JSON_SET(v_new, '$.location', NEW.location),
            v_changed = 1;
    END IF;
    IF NOT (OLD.latitude <=> NEW.latitude) THEN
        SET v_old = JSON_SET(v_old, '$.latitude', OLD.latitude),
            v_new = JSON_SET(v_new, '$.latitude', NEW.latitude),
            v_changed = 1;
    END IF;
    IF NOT (OLD.longitude <=> NEW.longitude) THEN
        SET v_old = JSON_SET(v_old, '$.longitude', OLD.longitude),
            v_new = JSON_SET(v_new, '$.longitude', NEW.longitude),
            v_changed = 1;
    END IF;
    IF NOT (OLD.capacity <=> NEW.capacity) THEN
        SET v_old = JSON_SET(v_old, '$.capacity', OLD.capacity),
            v_new = JSON_SET(v_new, '$.capacity', NEW.capacity),
            v_changed = 1;
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
        SET v_old = JSON_SET(v_old, '$.status', OLD.status),
            v_new = JSON_SET(v_new, '$.status', NEW.status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.is_verified <=> NEW.is_verified) THEN
        SET v_old = JSON_SET(v_old, '$.is_verified', OLD.is_verified),
            v_new = JSON_SET(v_new, '$.is_verified', NEW.is_verified),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Farm',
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

DROP TRIGGER IF EXISTS audit_farms_delete;
DELIMITER //
CREATE TRIGGER audit_farms_delete AFTER DELETE ON farms FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Farm',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'owner_id', OLD.owner_id,
            'name', OLD.name,
            'location', OLD.location,
            'latitude', OLD.latitude,
            'longitude', OLD.longitude,
            'capacity', OLD.capacity,
            'status', OLD.status,
            'is_verified', OLD.is_verified,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- rfid_tags (RfidTag) -----

DROP TRIGGER IF EXISTS audit_rfid_tags_insert;
DELIMITER //
CREATE TRIGGER audit_rfid_tags_insert AFTER INSERT ON rfid_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'RfidTag',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'rfid_code', NEW.rfid_code,
            'tag_type', NEW.tag_type,
            'tag_status', NEW.tag_status,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_rfid_tags_update;
DELIMITER //
CREATE TRIGGER audit_rfid_tags_update AFTER UPDATE ON rfid_tags FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.rfid_code <=> NEW.rfid_code) THEN
        SET v_old = JSON_SET(v_old, '$.rfid_code', OLD.rfid_code),
            v_new = JSON_SET(v_new, '$.rfid_code', NEW.rfid_code),
            v_changed = 1;
    END IF;
    IF NOT (OLD.tag_type <=> NEW.tag_type) THEN
        SET v_old = JSON_SET(v_old, '$.tag_type', OLD.tag_type),
            v_new = JSON_SET(v_new, '$.tag_type', NEW.tag_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.tag_status <=> NEW.tag_status) THEN
        SET v_old = JSON_SET(v_old, '$.tag_status', OLD.tag_status),
            v_new = JSON_SET(v_new, '$.tag_status', NEW.tag_status),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'RfidTag',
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

DROP TRIGGER IF EXISTS audit_rfid_tags_delete;
DELIMITER //
CREATE TRIGGER audit_rfid_tags_delete AFTER DELETE ON rfid_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'RfidTag',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'rfid_code', OLD.rfid_code,
            'tag_type', OLD.tag_type,
            'tag_status', OLD.tag_status,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- animals (Animal) -----

DROP TRIGGER IF EXISTS audit_animals_insert;
DELIMITER //
CREATE TRIGGER audit_animals_insert AFTER INSERT ON animals FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Animal',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'rfid_tag_id', NEW.rfid_tag_id,
            'owner_id', NEW.owner_id,
            'farm_id', NEW.farm_id,
            'species', NEW.species,
            'breed', NEW.breed,
            'gender', NEW.gender,
            'birth_date', NEW.birth_date,
            'birth_place', NEW.birth_place,
            'acquisition_place', NEW.acquisition_place,
            'weight', NEW.weight,
            'origin_type', NEW.origin_type,
            'life_status', NEW.life_status,
            'health_status', NEW.health_status,
            'reproduction_status', NEW.reproduction_status,
            'vaccination_status', NEW.vaccination_status,
            'mother_id', NEW.mother_id,
            'father_id', NEW.father_id,
            'notes', NEW.notes,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_animals_update;
DELIMITER //
CREATE TRIGGER audit_animals_update AFTER UPDATE ON animals FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.rfid_tag_id <=> NEW.rfid_tag_id) THEN
        SET v_old = JSON_SET(v_old, '$.rfid_tag_id', OLD.rfid_tag_id),
            v_new = JSON_SET(v_new, '$.rfid_tag_id', NEW.rfid_tag_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.owner_id <=> NEW.owner_id) THEN
        SET v_old = JSON_SET(v_old, '$.owner_id', OLD.owner_id),
            v_new = JSON_SET(v_new, '$.owner_id', NEW.owner_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.farm_id <=> NEW.farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.farm_id', OLD.farm_id),
            v_new = JSON_SET(v_new, '$.farm_id', NEW.farm_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.species <=> NEW.species) THEN
        SET v_old = JSON_SET(v_old, '$.species', OLD.species),
            v_new = JSON_SET(v_new, '$.species', NEW.species),
            v_changed = 1;
    END IF;
    IF NOT (OLD.breed <=> NEW.breed) THEN
        SET v_old = JSON_SET(v_old, '$.breed', OLD.breed),
            v_new = JSON_SET(v_new, '$.breed', NEW.breed),
            v_changed = 1;
    END IF;
    IF NOT (OLD.gender <=> NEW.gender) THEN
        SET v_old = JSON_SET(v_old, '$.gender', OLD.gender),
            v_new = JSON_SET(v_new, '$.gender', NEW.gender),
            v_changed = 1;
    END IF;
    IF NOT (OLD.birth_date <=> NEW.birth_date) THEN
        SET v_old = JSON_SET(v_old, '$.birth_date', OLD.birth_date),
            v_new = JSON_SET(v_new, '$.birth_date', NEW.birth_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.birth_place <=> NEW.birth_place) THEN
        SET v_old = JSON_SET(v_old, '$.birth_place', OLD.birth_place),
            v_new = JSON_SET(v_new, '$.birth_place', NEW.birth_place),
            v_changed = 1;
    END IF;
    IF NOT (OLD.acquisition_place <=> NEW.acquisition_place) THEN
        SET v_old = JSON_SET(v_old, '$.acquisition_place', OLD.acquisition_place),
            v_new = JSON_SET(v_new, '$.acquisition_place', NEW.acquisition_place),
            v_changed = 1;
    END IF;
    IF NOT (OLD.weight <=> NEW.weight) THEN
        SET v_old = JSON_SET(v_old, '$.weight', OLD.weight),
            v_new = JSON_SET(v_new, '$.weight', NEW.weight),
            v_changed = 1;
    END IF;
    IF NOT (OLD.origin_type <=> NEW.origin_type) THEN
        SET v_old = JSON_SET(v_old, '$.origin_type', OLD.origin_type),
            v_new = JSON_SET(v_new, '$.origin_type', NEW.origin_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.life_status <=> NEW.life_status) THEN
        SET v_old = JSON_SET(v_old, '$.life_status', OLD.life_status),
            v_new = JSON_SET(v_new, '$.life_status', NEW.life_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.health_status <=> NEW.health_status) THEN
        SET v_old = JSON_SET(v_old, '$.health_status', OLD.health_status),
            v_new = JSON_SET(v_new, '$.health_status', NEW.health_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.reproduction_status <=> NEW.reproduction_status) THEN
        SET v_old = JSON_SET(v_old, '$.reproduction_status', OLD.reproduction_status),
            v_new = JSON_SET(v_new, '$.reproduction_status', NEW.reproduction_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.vaccination_status <=> NEW.vaccination_status) THEN
        SET v_old = JSON_SET(v_old, '$.vaccination_status', OLD.vaccination_status),
            v_new = JSON_SET(v_new, '$.vaccination_status', NEW.vaccination_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.mother_id <=> NEW.mother_id) THEN
        SET v_old = JSON_SET(v_old, '$.mother_id', OLD.mother_id),
            v_new = JSON_SET(v_new, '$.mother_id', NEW.mother_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.father_id <=> NEW.father_id) THEN
        SET v_old = JSON_SET(v_old, '$.father_id', OLD.father_id),
            v_new = JSON_SET(v_new, '$.father_id', NEW.father_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Animal',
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

DROP TRIGGER IF EXISTS audit_animals_delete;
DELIMITER //
CREATE TRIGGER audit_animals_delete AFTER DELETE ON animals FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Animal',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'rfid_tag_id', OLD.rfid_tag_id,
            'owner_id', OLD.owner_id,
            'farm_id', OLD.farm_id,
            'species', OLD.species,
            'breed', OLD.breed,
            'gender', OLD.gender,
            'birth_date', OLD.birth_date,
            'birth_place', OLD.birth_place,
            'acquisition_place', OLD.acquisition_place,
            'weight', OLD.weight,
            'origin_type', OLD.origin_type,
            'life_status', OLD.life_status,
            'health_status', OLD.health_status,
            'reproduction_status', OLD.reproduction_status,
            'vaccination_status', OLD.vaccination_status,
            'mother_id', OLD.mother_id,
            'father_id', OLD.father_id,
            'notes', OLD.notes,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- movements (Movement) -----

DROP TRIGGER IF EXISTS audit_movements_insert;
DELIMITER //
CREATE TRIGGER audit_movements_insert AFTER INSERT ON movements FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Movement',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'animal_id', NEW.animal_id,
            'from_farm_id', NEW.from_farm_id,
            'to_farm_id', NEW.to_farm_id,
            'reason', NEW.reason,
            'move_date', NEW.move_date,
            'approved_by', NEW.approved_by,
            'approval_status', NEW.approval_status,
            'notes', NEW.notes,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_movements_update;
DELIMITER //
CREATE TRIGGER audit_movements_update AFTER UPDATE ON movements FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.animal_id <=> NEW.animal_id) THEN
        SET v_old = JSON_SET(v_old, '$.animal_id', OLD.animal_id),
            v_new = JSON_SET(v_new, '$.animal_id', NEW.animal_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.from_farm_id <=> NEW.from_farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.from_farm_id', OLD.from_farm_id),
            v_new = JSON_SET(v_new, '$.from_farm_id', NEW.from_farm_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.to_farm_id <=> NEW.to_farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.to_farm_id', OLD.to_farm_id),
            v_new = JSON_SET(v_new, '$.to_farm_id', NEW.to_farm_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.reason <=> NEW.reason) THEN
        SET v_old = JSON_SET(v_old, '$.reason', OLD.reason),
            v_new = JSON_SET(v_new, '$.reason', NEW.reason),
            v_changed = 1;
    END IF;
    IF NOT (OLD.move_date <=> NEW.move_date) THEN
        SET v_old = JSON_SET(v_old, '$.move_date', OLD.move_date),
            v_new = JSON_SET(v_new, '$.move_date', NEW.move_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.approved_by <=> NEW.approved_by) THEN
        SET v_old = JSON_SET(v_old, '$.approved_by', OLD.approved_by),
            v_new = JSON_SET(v_new, '$.approved_by', NEW.approved_by),
            v_changed = 1;
    END IF;
    IF NOT (OLD.approval_status <=> NEW.approval_status) THEN
        SET v_old = JSON_SET(v_old, '$.approval_status', OLD.approval_status),
            v_new = JSON_SET(v_new, '$.approval_status', NEW.approval_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Movement',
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

DROP TRIGGER IF EXISTS audit_movements_delete;
DELIMITER //
CREATE TRIGGER audit_movements_delete AFTER DELETE ON movements FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Movement',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'animal_id', OLD.animal_id,
            'from_farm_id', OLD.from_farm_id,
            'to_farm_id', OLD.to_farm_id,
            'reason', OLD.reason,
            'move_date', OLD.move_date,
            'approved_by', OLD.approved_by,
            'approval_status', OLD.approval_status,
            'notes', OLD.notes,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- health_records (HealthRecord) -----

DROP TRIGGER IF EXISTS audit_health_records_insert;
DELIMITER //
CREATE TRIGGER audit_health_records_insert AFTER INSERT ON health_records FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'HealthRecord',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'animal_id', NEW.animal_id,
            'veterinarian_id', NEW.veterinarian_id,
            'record_type', NEW.record_type,
            'diagnosis', NEW.diagnosis,
            'symptoms', NEW.symptoms,
            'treatment_plan', NEW.treatment_plan,
            'visit_date', NEW.visit_date,
            'next_visit_date', NEW.next_visit_date,
            'is_validated', NEW.is_validated,
            'geo_latitude', NEW.geo_latitude,
            'geo_longitude', NEW.geo_longitude,
            'notes', NEW.notes,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_health_records_update;
DELIMITER //
CREATE TRIGGER audit_health_records_update AFTER UPDATE ON health_records FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.animal_id <=> NEW.animal_id) THEN
        SET v_old = JSON_SET(v_old, '$.animal_id', OLD.animal_id),
            v_new = JSON_SET(v_new, '$.animal_id', NEW.animal_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.veterinarian_id <=> NEW.veterinarian_id) THEN
        SET v_old = JSON_SET(v_old, '$.veterinarian_id', OLD.veterinarian_id),
            v_new = JSON_SET(v_new, '$.veterinarian_id', NEW.veterinarian_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.record_type <=> NEW.record_type) THEN
        SET v_old = JSON_SET(v_old, '$.record_type', OLD.record_type),
            v_new = JSON_SET(v_new, '$.record_type', NEW.record_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.diagnosis <=> NEW.diagnosis) THEN
        SET v_old = JSON_SET(v_old, '$.diagnosis', OLD.diagnosis),
            v_new = JSON_SET(v_new, '$.diagnosis', NEW.diagnosis),
            v_changed = 1;
    END IF;
    IF NOT (OLD.symptoms <=> NEW.symptoms) THEN
        SET v_old = JSON_SET(v_old, '$.symptoms', OLD.symptoms),
            v_new = JSON_SET(v_new, '$.symptoms', NEW.symptoms),
            v_changed = 1;
    END IF;
    IF NOT (OLD.treatment_plan <=> NEW.treatment_plan) THEN
        SET v_old = JSON_SET(v_old, '$.treatment_plan', OLD.treatment_plan),
            v_new = JSON_SET(v_new, '$.treatment_plan', NEW.treatment_plan),
            v_changed = 1;
    END IF;
    IF NOT (OLD.visit_date <=> NEW.visit_date) THEN
        SET v_old = JSON_SET(v_old, '$.visit_date', OLD.visit_date),
            v_new = JSON_SET(v_new, '$.visit_date', NEW.visit_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.next_visit_date <=> NEW.next_visit_date) THEN
        SET v_old = JSON_SET(v_old, '$.next_visit_date', OLD.next_visit_date),
            v_new = JSON_SET(v_new, '$.next_visit_date', NEW.next_visit_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.is_validated <=> NEW.is_validated) THEN
        SET v_old = JSON_SET(v_old, '$.is_validated', OLD.is_validated),
            v_new = JSON_SET(v_new, '$.is_validated', NEW.is_validated),
            v_changed = 1;
    END IF;
    IF NOT (OLD.geo_latitude <=> NEW.geo_latitude) THEN
        SET v_old = JSON_SET(v_old, '$.geo_latitude', OLD.geo_latitude),
            v_new = JSON_SET(v_new, '$.geo_latitude', NEW.geo_latitude),
            v_changed = 1;
    END IF;
    IF NOT (OLD.geo_longitude <=> NEW.geo_longitude) THEN
        SET v_old = JSON_SET(v_old, '$.geo_longitude', OLD.geo_longitude),
            v_new = JSON_SET(v_new, '$.geo_longitude', NEW.geo_longitude),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'HealthRecord',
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

DROP TRIGGER IF EXISTS audit_health_records_delete;
DELIMITER //
CREATE TRIGGER audit_health_records_delete AFTER DELETE ON health_records FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'HealthRecord',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'animal_id', OLD.animal_id,
            'veterinarian_id', OLD.veterinarian_id,
            'record_type', OLD.record_type,
            'diagnosis', OLD.diagnosis,
            'symptoms', OLD.symptoms,
            'treatment_plan', OLD.treatment_plan,
            'visit_date', OLD.visit_date,
            'next_visit_date', OLD.next_visit_date,
            'is_validated', OLD.is_validated,
            'geo_latitude', OLD.geo_latitude,
            'geo_longitude', OLD.geo_longitude,
            'notes', OLD.notes,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- vaccinations (Vaccination) -----

DROP TRIGGER IF EXISTS audit_vaccinations_insert;
DELIMITER //
CREATE TRIGGER audit_vaccinations_insert AFTER INSERT ON vaccinations FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Vaccination',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'health_record_id', NEW.health_record_id,
            'vaccine_name', NEW.vaccine_name,
            'vaccine_type', NEW.vaccine_type,
            'manufacturer', NEW.manufacturer,
            'batch_number', NEW.batch_number,
            'dose', NEW.dose,
            'expiration_date', NEW.expiration_date,
            'next_dose_date', NEW.next_dose_date,
            'administered_by', NEW.administered_by,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_vaccinations_update;
DELIMITER //
CREATE TRIGGER audit_vaccinations_update AFTER UPDATE ON vaccinations FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.health_record_id <=> NEW.health_record_id) THEN
        SET v_old = JSON_SET(v_old, '$.health_record_id', OLD.health_record_id),
            v_new = JSON_SET(v_new, '$.health_record_id', NEW.health_record_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.vaccine_name <=> NEW.vaccine_name) THEN
        SET v_old = JSON_SET(v_old, '$.vaccine_name', OLD.vaccine_name),
            v_new = JSON_SET(v_new, '$.vaccine_name', NEW.vaccine_name),
            v_changed = 1;
    END IF;
    IF NOT (OLD.vaccine_type <=> NEW.vaccine_type) THEN
        SET v_old = JSON_SET(v_old, '$.vaccine_type', OLD.vaccine_type),
            v_new = JSON_SET(v_new, '$.vaccine_type', NEW.vaccine_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.manufacturer <=> NEW.manufacturer) THEN
        SET v_old = JSON_SET(v_old, '$.manufacturer', OLD.manufacturer),
            v_new = JSON_SET(v_new, '$.manufacturer', NEW.manufacturer),
            v_changed = 1;
    END IF;
    IF NOT (OLD.batch_number <=> NEW.batch_number) THEN
        SET v_old = JSON_SET(v_old, '$.batch_number', OLD.batch_number),
            v_new = JSON_SET(v_new, '$.batch_number', NEW.batch_number),
            v_changed = 1;
    END IF;
    IF NOT (OLD.dose <=> NEW.dose) THEN
        SET v_old = JSON_SET(v_old, '$.dose', OLD.dose),
            v_new = JSON_SET(v_new, '$.dose', NEW.dose),
            v_changed = 1;
    END IF;
    IF NOT (OLD.expiration_date <=> NEW.expiration_date) THEN
        SET v_old = JSON_SET(v_old, '$.expiration_date', OLD.expiration_date),
            v_new = JSON_SET(v_new, '$.expiration_date', NEW.expiration_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.next_dose_date <=> NEW.next_dose_date) THEN
        SET v_old = JSON_SET(v_old, '$.next_dose_date', OLD.next_dose_date),
            v_new = JSON_SET(v_new, '$.next_dose_date', NEW.next_dose_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.administered_by <=> NEW.administered_by) THEN
        SET v_old = JSON_SET(v_old, '$.administered_by', OLD.administered_by),
            v_new = JSON_SET(v_new, '$.administered_by', NEW.administered_by),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Vaccination',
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

DROP TRIGGER IF EXISTS audit_vaccinations_delete;
DELIMITER //
CREATE TRIGGER audit_vaccinations_delete AFTER DELETE ON vaccinations FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Vaccination',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'health_record_id', OLD.health_record_id,
            'vaccine_name', OLD.vaccine_name,
            'vaccine_type', OLD.vaccine_type,
            'manufacturer', OLD.manufacturer,
            'batch_number', OLD.batch_number,
            'dose', OLD.dose,
            'expiration_date', OLD.expiration_date,
            'next_dose_date', OLD.next_dose_date,
            'administered_by', OLD.administered_by,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- subsidies (Subsidy) -----

DROP TRIGGER IF EXISTS audit_subsidies_insert;
DELIMITER //
CREATE TRIGGER audit_subsidies_insert AFTER INSERT ON subsidies FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Subsidy',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'animal_id', NEW.animal_id,
            'amount', NEW.amount,
            'subsidy_type', NEW.subsidy_type,
            'status', NEW.status,
            'request_date', NEW.request_date,
            'approved_date', NEW.approved_date,
            'paid_date', NEW.paid_date,
            'approved_by', NEW.approved_by,
            'notes', NEW.notes,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_subsidies_update;
DELIMITER //
CREATE TRIGGER audit_subsidies_update AFTER UPDATE ON subsidies FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.animal_id <=> NEW.animal_id) THEN
        SET v_old = JSON_SET(v_old, '$.animal_id', OLD.animal_id),
            v_new = JSON_SET(v_new, '$.animal_id', NEW.animal_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.amount <=> NEW.amount) THEN
        SET v_old = JSON_SET(v_old, '$.amount', OLD.amount),
            v_new = JSON_SET(v_new, '$.amount', NEW.amount),
            v_changed = 1;
    END IF;
    IF NOT (OLD.subsidy_type <=> NEW.subsidy_type) THEN
        SET v_old = JSON_SET(v_old, '$.subsidy_type', OLD.subsidy_type),
            v_new = JSON_SET(v_new, '$.subsidy_type', NEW.subsidy_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
        SET v_old = JSON_SET(v_old, '$.status', OLD.status),
            v_new = JSON_SET(v_new, '$.status', NEW.status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.request_date <=> NEW.request_date) THEN
        SET v_old = JSON_SET(v_old, '$.request_date', OLD.request_date),
            v_new = JSON_SET(v_new, '$.request_date', NEW.request_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.approved_date <=> NEW.approved_date) THEN
        SET v_old = JSON_SET(v_old, '$.approved_date', OLD.approved_date),
            v_new = JSON_SET(v_new, '$.approved_date', NEW.approved_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.paid_date <=> NEW.paid_date) THEN
        SET v_old = JSON_SET(v_old, '$.paid_date', OLD.paid_date),
            v_new = JSON_SET(v_new, '$.paid_date', NEW.paid_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.approved_by <=> NEW.approved_by) THEN
        SET v_old = JSON_SET(v_old, '$.approved_by', OLD.approved_by),
            v_new = JSON_SET(v_new, '$.approved_by', NEW.approved_by),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Subsidy',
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

DROP TRIGGER IF EXISTS audit_subsidies_delete;
DELIMITER //
CREATE TRIGGER audit_subsidies_delete AFTER DELETE ON subsidies FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Subsidy',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'animal_id', OLD.animal_id,
            'amount', OLD.amount,
            'subsidy_type', OLD.subsidy_type,
            'status', OLD.status,
            'request_date', OLD.request_date,
            'approved_date', OLD.approved_date,
            'paid_date', OLD.paid_date,
            'approved_by', OLD.approved_by,
            'notes', OLD.notes,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- inspections (Inspection) -----

DROP TRIGGER IF EXISTS audit_inspections_insert;
DELIMITER //
CREATE TRIGGER audit_inspections_insert AFTER INSERT ON inspections FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Inspection',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'inspector_id', NEW.inspector_id,
            'farm_id', NEW.farm_id,
            'inspection_date', NEW.inspection_date,
            'constat_type', NEW.constat_type,
            'result', NEW.result,
            'description', NEW.description,
            'scanned_count', NEW.scanned_count,
            'registered_count', NEW.registered_count,
            'status', NEW.status,
            'resolved_at', NEW.resolved_at,
            'resolved_by', NEW.resolved_by,
            'notes', NEW.notes,
            'created_at', NEW.created_at,
            'updated_at', NEW.updated_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_inspections_update;
DELIMITER //
CREATE TRIGGER audit_inspections_update AFTER UPDATE ON inspections FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.inspector_id <=> NEW.inspector_id) THEN
        SET v_old = JSON_SET(v_old, '$.inspector_id', OLD.inspector_id),
            v_new = JSON_SET(v_new, '$.inspector_id', NEW.inspector_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.farm_id <=> NEW.farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.farm_id', OLD.farm_id),
            v_new = JSON_SET(v_new, '$.farm_id', NEW.farm_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.inspection_date <=> NEW.inspection_date) THEN
        SET v_old = JSON_SET(v_old, '$.inspection_date', OLD.inspection_date),
            v_new = JSON_SET(v_new, '$.inspection_date', NEW.inspection_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.constat_type <=> NEW.constat_type) THEN
        SET v_old = JSON_SET(v_old, '$.constat_type', OLD.constat_type),
            v_new = JSON_SET(v_new, '$.constat_type', NEW.constat_type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.result <=> NEW.result) THEN
        SET v_old = JSON_SET(v_old, '$.result', OLD.result),
            v_new = JSON_SET(v_new, '$.result', NEW.result),
            v_changed = 1;
    END IF;
    IF NOT (OLD.description <=> NEW.description) THEN
        SET v_old = JSON_SET(v_old, '$.description', OLD.description),
            v_new = JSON_SET(v_new, '$.description', NEW.description),
            v_changed = 1;
    END IF;
    IF NOT (OLD.scanned_count <=> NEW.scanned_count) THEN
        SET v_old = JSON_SET(v_old, '$.scanned_count', OLD.scanned_count),
            v_new = JSON_SET(v_new, '$.scanned_count', NEW.scanned_count),
            v_changed = 1;
    END IF;
    IF NOT (OLD.registered_count <=> NEW.registered_count) THEN
        SET v_old = JSON_SET(v_old, '$.registered_count', OLD.registered_count),
            v_new = JSON_SET(v_new, '$.registered_count', NEW.registered_count),
            v_changed = 1;
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
        SET v_old = JSON_SET(v_old, '$.status', OLD.status),
            v_new = JSON_SET(v_new, '$.status', NEW.status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.resolved_at <=> NEW.resolved_at) THEN
        SET v_old = JSON_SET(v_old, '$.resolved_at', OLD.resolved_at),
            v_new = JSON_SET(v_new, '$.resolved_at', NEW.resolved_at),
            v_changed = 1;
    END IF;
    IF NOT (OLD.resolved_by <=> NEW.resolved_by) THEN
        SET v_old = JSON_SET(v_old, '$.resolved_by', OLD.resolved_by),
            v_new = JSON_SET(v_new, '$.resolved_by', NEW.resolved_by),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        SET v_old = JSON_SET(v_old, '$.updated_at', OLD.updated_at),
            v_new = JSON_SET(v_new, '$.updated_at', NEW.updated_at);

        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Inspection',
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

DROP TRIGGER IF EXISTS audit_inspections_delete;
DELIMITER //
CREATE TRIGGER audit_inspections_delete AFTER DELETE ON inspections FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Inspection',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'inspector_id', OLD.inspector_id,
            'farm_id', OLD.farm_id,
            'inspection_date', OLD.inspection_date,
            'constat_type', OLD.constat_type,
            'result', OLD.result,
            'description', OLD.description,
            'scanned_count', OLD.scanned_count,
            'registered_count', OLD.registered_count,
            'status', OLD.status,
            'resolved_at', OLD.resolved_at,
            'resolved_by', OLD.resolved_by,
            'notes', OLD.notes,
            'created_at', OLD.created_at,
            'updated_at', OLD.updated_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- inspection_missing_tags (InspectionMissingTag) -----

DROP TRIGGER IF EXISTS audit_inspection_missing_tags_insert;
DELIMITER //
CREATE TRIGGER audit_inspection_missing_tags_insert AFTER INSERT ON inspection_missing_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'InspectionMissingTag',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'inspection_id', NEW.inspection_id,
            'tag_id', NEW.tag_id
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_inspection_missing_tags_update;
DELIMITER //
CREATE TRIGGER audit_inspection_missing_tags_update AFTER UPDATE ON inspection_missing_tags FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.inspection_id <=> NEW.inspection_id) THEN
        SET v_old = JSON_SET(v_old, '$.inspection_id', OLD.inspection_id),
            v_new = JSON_SET(v_new, '$.inspection_id', NEW.inspection_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.tag_id <=> NEW.tag_id) THEN
        SET v_old = JSON_SET(v_old, '$.tag_id', OLD.tag_id),
            v_new = JSON_SET(v_new, '$.tag_id', NEW.tag_id),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'InspectionMissingTag',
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

DROP TRIGGER IF EXISTS audit_inspection_missing_tags_delete;
DELIMITER //
CREATE TRIGGER audit_inspection_missing_tags_delete AFTER DELETE ON inspection_missing_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'InspectionMissingTag',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'inspection_id', OLD.inspection_id,
            'tag_id', OLD.tag_id
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- inspection_unknown_tags (InspectionUnknownTag) -----

DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_insert;
DELIMITER //
CREATE TRIGGER audit_inspection_unknown_tags_insert AFTER INSERT ON inspection_unknown_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'InspectionUnknownTag',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'inspection_id', NEW.inspection_id,
            'tag_id', NEW.tag_id
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_update;
DELIMITER //
CREATE TRIGGER audit_inspection_unknown_tags_update AFTER UPDATE ON inspection_unknown_tags FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.inspection_id <=> NEW.inspection_id) THEN
        SET v_old = JSON_SET(v_old, '$.inspection_id', OLD.inspection_id),
            v_new = JSON_SET(v_new, '$.inspection_id', NEW.inspection_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.tag_id <=> NEW.tag_id) THEN
        SET v_old = JSON_SET(v_old, '$.tag_id', OLD.tag_id),
            v_new = JSON_SET(v_new, '$.tag_id', NEW.tag_id),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'InspectionUnknownTag',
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

DROP TRIGGER IF EXISTS audit_inspection_unknown_tags_delete;
DELIMITER //
CREATE TRIGGER audit_inspection_unknown_tags_delete AFTER DELETE ON inspection_unknown_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'InspectionUnknownTag',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'inspection_id', OLD.inspection_id,
            'tag_id', OLD.tag_id
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- inspection_images (InspectionImage) -----

DROP TRIGGER IF EXISTS audit_inspection_images_insert;
DELIMITER //
CREATE TRIGGER audit_inspection_images_insert AFTER INSERT ON inspection_images FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'InspectionImage',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'inspection_id', NEW.inspection_id,
            'image_url', NEW.image_url,
            'image_type', NEW.image_type,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_inspection_images_update;
DELIMITER //
CREATE TRIGGER audit_inspection_images_update AFTER UPDATE ON inspection_images FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.inspection_id <=> NEW.inspection_id) THEN
        SET v_old = JSON_SET(v_old, '$.inspection_id', OLD.inspection_id),
            v_new = JSON_SET(v_new, '$.inspection_id', NEW.inspection_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.image_url <=> NEW.image_url) THEN
        SET v_old = JSON_SET(v_old, '$.image_url', OLD.image_url),
            v_new = JSON_SET(v_new, '$.image_url', NEW.image_url),
            v_changed = 1;
    END IF;
    IF NOT (OLD.image_type <=> NEW.image_type) THEN
        SET v_old = JSON_SET(v_old, '$.image_type', OLD.image_type),
            v_new = JSON_SET(v_new, '$.image_type', NEW.image_type),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'InspectionImage',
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

DROP TRIGGER IF EXISTS audit_inspection_images_delete;
DELIMITER //
CREATE TRIGGER audit_inspection_images_delete AFTER DELETE ON inspection_images FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'InspectionImage',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'inspection_id', OLD.inspection_id,
            'image_url', OLD.image_url,
            'image_type', OLD.image_type,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- scan_sessions (ScanSession) -----

DROP TRIGGER IF EXISTS audit_scan_sessions_insert;
DELIMITER //
CREATE TRIGGER audit_scan_sessions_insert AFTER INSERT ON scan_sessions FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'ScanSession',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'controller_id', NEW.controller_id,
            'farm_id', NEW.farm_id,
            'session_date', NEW.session_date,
            'total_scanned', NEW.total_scanned,
            'total_registered', NEW.total_registered,
            'is_consistent', NEW.is_consistent,
            'status', NEW.status,
            'confirmed_at', NEW.confirmed_at,
            'notes', NEW.notes,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_scan_sessions_update;
DELIMITER //
CREATE TRIGGER audit_scan_sessions_update AFTER UPDATE ON scan_sessions FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.controller_id <=> NEW.controller_id) THEN
        SET v_old = JSON_SET(v_old, '$.controller_id', OLD.controller_id),
            v_new = JSON_SET(v_new, '$.controller_id', NEW.controller_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.farm_id <=> NEW.farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.farm_id', OLD.farm_id),
            v_new = JSON_SET(v_new, '$.farm_id', NEW.farm_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.session_date <=> NEW.session_date) THEN
        SET v_old = JSON_SET(v_old, '$.session_date', OLD.session_date),
            v_new = JSON_SET(v_new, '$.session_date', NEW.session_date),
            v_changed = 1;
    END IF;
    IF NOT (OLD.total_scanned <=> NEW.total_scanned) THEN
        SET v_old = JSON_SET(v_old, '$.total_scanned', OLD.total_scanned),
            v_new = JSON_SET(v_new, '$.total_scanned', NEW.total_scanned),
            v_changed = 1;
    END IF;
    IF NOT (OLD.total_registered <=> NEW.total_registered) THEN
        SET v_old = JSON_SET(v_old, '$.total_registered', OLD.total_registered),
            v_new = JSON_SET(v_new, '$.total_registered', NEW.total_registered),
            v_changed = 1;
    END IF;
    IF NOT (OLD.is_consistent <=> NEW.is_consistent) THEN
        SET v_old = JSON_SET(v_old, '$.is_consistent', OLD.is_consistent),
            v_new = JSON_SET(v_new, '$.is_consistent', NEW.is_consistent),
            v_changed = 1;
    END IF;
    IF NOT (OLD.status <=> NEW.status) THEN
        SET v_old = JSON_SET(v_old, '$.status', OLD.status),
            v_new = JSON_SET(v_new, '$.status', NEW.status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.confirmed_at <=> NEW.confirmed_at) THEN
        SET v_old = JSON_SET(v_old, '$.confirmed_at', OLD.confirmed_at),
            v_new = JSON_SET(v_new, '$.confirmed_at', NEW.confirmed_at),
            v_changed = 1;
    END IF;
    IF NOT (OLD.notes <=> NEW.notes) THEN
        SET v_old = JSON_SET(v_old, '$.notes', OLD.notes),
            v_new = JSON_SET(v_new, '$.notes', NEW.notes),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'ScanSession',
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

DROP TRIGGER IF EXISTS audit_scan_sessions_delete;
DELIMITER //
CREATE TRIGGER audit_scan_sessions_delete AFTER DELETE ON scan_sessions FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'ScanSession',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'controller_id', OLD.controller_id,
            'farm_id', OLD.farm_id,
            'session_date', OLD.session_date,
            'total_scanned', OLD.total_scanned,
            'total_registered', OLD.total_registered,
            'is_consistent', OLD.is_consistent,
            'status', OLD.status,
            'confirmed_at', OLD.confirmed_at,
            'notes', OLD.notes,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- scanned_tags (ScannedTag) -----

DROP TRIGGER IF EXISTS audit_scanned_tags_insert;
DELIMITER //
CREATE TRIGGER audit_scanned_tags_insert AFTER INSERT ON scanned_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'ScannedTag',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'scan_session_id', NEW.scan_session_id,
            'tag_id', NEW.tag_id,
            'scanned_at', NEW.scanned_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_scanned_tags_update;
DELIMITER //
CREATE TRIGGER audit_scanned_tags_update AFTER UPDATE ON scanned_tags FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.scan_session_id <=> NEW.scan_session_id) THEN
        SET v_old = JSON_SET(v_old, '$.scan_session_id', OLD.scan_session_id),
            v_new = JSON_SET(v_new, '$.scan_session_id', NEW.scan_session_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.tag_id <=> NEW.tag_id) THEN
        SET v_old = JSON_SET(v_old, '$.tag_id', OLD.tag_id),
            v_new = JSON_SET(v_new, '$.tag_id', NEW.tag_id),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'ScannedTag',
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

DROP TRIGGER IF EXISTS audit_scanned_tags_delete;
DELIMITER //
CREATE TRIGGER audit_scanned_tags_delete AFTER DELETE ON scanned_tags FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'ScannedTag',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'scan_session_id', OLD.scan_session_id,
            'tag_id', OLD.tag_id,
            'scanned_at', OLD.scanned_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- notifications (Notification) -----

DROP TRIGGER IF EXISTS audit_notifications_insert;
DELIMITER //
CREATE TRIGGER audit_notifications_insert AFTER INSERT ON notifications FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'Notification',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'user_id', NEW.user_id,
            'title', NEW.title,
            'body', NEW.body,
            'type', NEW.type,
            'is_read', NEW.is_read,
            'animal_id', NEW.animal_id,
            'farm_id', NEW.farm_id,
            'created_at', NEW.created_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_notifications_update;
DELIMITER //
CREATE TRIGGER audit_notifications_update AFTER UPDATE ON notifications FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.user_id <=> NEW.user_id) THEN
        SET v_old = JSON_SET(v_old, '$.user_id', OLD.user_id),
            v_new = JSON_SET(v_new, '$.user_id', NEW.user_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.title <=> NEW.title) THEN
        SET v_old = JSON_SET(v_old, '$.title', OLD.title),
            v_new = JSON_SET(v_new, '$.title', NEW.title),
            v_changed = 1;
    END IF;
    IF NOT (OLD.body <=> NEW.body) THEN
        SET v_old = JSON_SET(v_old, '$.body', OLD.body),
            v_new = JSON_SET(v_new, '$.body', NEW.body),
            v_changed = 1;
    END IF;
    IF NOT (OLD.type <=> NEW.type) THEN
        SET v_old = JSON_SET(v_old, '$.type', OLD.type),
            v_new = JSON_SET(v_new, '$.type', NEW.type),
            v_changed = 1;
    END IF;
    IF NOT (OLD.is_read <=> NEW.is_read) THEN
        SET v_old = JSON_SET(v_old, '$.is_read', OLD.is_read),
            v_new = JSON_SET(v_new, '$.is_read', NEW.is_read),
            v_changed = 1;
    END IF;
    IF NOT (OLD.animal_id <=> NEW.animal_id) THEN
        SET v_old = JSON_SET(v_old, '$.animal_id', OLD.animal_id),
            v_new = JSON_SET(v_new, '$.animal_id', NEW.animal_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.farm_id <=> NEW.farm_id) THEN
        SET v_old = JSON_SET(v_old, '$.farm_id', OLD.farm_id),
            v_new = JSON_SET(v_new, '$.farm_id', NEW.farm_id),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'Notification',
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

DROP TRIGGER IF EXISTS audit_notifications_delete;
DELIMITER //
CREATE TRIGGER audit_notifications_delete AFTER DELETE ON notifications FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'Notification',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'user_id', OLD.user_id,
            'title', OLD.title,
            'body', OLD.body,
            'type', OLD.type,
            'is_read', OLD.is_read,
            'animal_id', OLD.animal_id,
            'farm_id', OLD.farm_id,
            'created_at', OLD.created_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

-- ----- animal_status_history (AnimalStatusHistory) -----

DROP TRIGGER IF EXISTS audit_animal_status_history_insert;
DELIMITER //
CREATE TRIGGER audit_animal_status_history_insert AFTER INSERT ON animal_status_history FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'CREATE',
        'AnimalStatusHistory',
        NEW.id,
        JSON_OBJECT(),
        JSON_OBJECT(
            'id', NEW.id,
            'animal_id', NEW.animal_id,
            'changed_by', NEW.changed_by,
            'old_life_status', NEW.old_life_status,
            'new_life_status', NEW.new_life_status,
            'old_health_status', NEW.old_health_status,
            'new_health_status', NEW.new_health_status,
            'reason', NEW.reason,
            'changed_at', NEW.changed_at
        ),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

DROP TRIGGER IF EXISTS audit_animal_status_history_update;
DELIMITER //
CREATE TRIGGER audit_animal_status_history_update AFTER UPDATE ON animal_status_history FOR EACH ROW
BEGIN
    DECLARE v_old JSON DEFAULT JSON_OBJECT();
    DECLARE v_new JSON DEFAULT JSON_OBJECT();
    DECLARE v_changed TINYINT DEFAULT 0;

    IF NOT (OLD.animal_id <=> NEW.animal_id) THEN
        SET v_old = JSON_SET(v_old, '$.animal_id', OLD.animal_id),
            v_new = JSON_SET(v_new, '$.animal_id', NEW.animal_id),
            v_changed = 1;
    END IF;
    IF NOT (OLD.changed_by <=> NEW.changed_by) THEN
        SET v_old = JSON_SET(v_old, '$.changed_by', OLD.changed_by),
            v_new = JSON_SET(v_new, '$.changed_by', NEW.changed_by),
            v_changed = 1;
    END IF;
    IF NOT (OLD.old_life_status <=> NEW.old_life_status) THEN
        SET v_old = JSON_SET(v_old, '$.old_life_status', OLD.old_life_status),
            v_new = JSON_SET(v_new, '$.old_life_status', NEW.old_life_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.new_life_status <=> NEW.new_life_status) THEN
        SET v_old = JSON_SET(v_old, '$.new_life_status', OLD.new_life_status),
            v_new = JSON_SET(v_new, '$.new_life_status', NEW.new_life_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.old_health_status <=> NEW.old_health_status) THEN
        SET v_old = JSON_SET(v_old, '$.old_health_status', OLD.old_health_status),
            v_new = JSON_SET(v_new, '$.old_health_status', NEW.old_health_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.new_health_status <=> NEW.new_health_status) THEN
        SET v_old = JSON_SET(v_old, '$.new_health_status', OLD.new_health_status),
            v_new = JSON_SET(v_new, '$.new_health_status', NEW.new_health_status),
            v_changed = 1;
    END IF;
    IF NOT (OLD.reason <=> NEW.reason) THEN
        SET v_old = JSON_SET(v_old, '$.reason', OLD.reason),
            v_new = JSON_SET(v_new, '$.reason', NEW.reason),
            v_changed = 1;
    END IF;

    IF v_changed = 1 THEN
        INSERT INTO audit_logs
            (user_id, action, entity_type, entity_id,
             old_values, new_values, details, ip_address, created_at)
        VALUES (
            @audit_user_id,
            'UPDATE',
            'AnimalStatusHistory',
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

DROP TRIGGER IF EXISTS audit_animal_status_history_delete;
DELIMITER //
CREATE TRIGGER audit_animal_status_history_delete AFTER DELETE ON animal_status_history FOR EACH ROW
BEGIN
    INSERT INTO audit_logs
        (user_id, action, entity_type, entity_id,
         old_values, new_values, details, ip_address, created_at)
    VALUES (
        @audit_user_id,
        'DELETE',
        'AnimalStatusHistory',
        OLD.id,
        JSON_OBJECT(
            'id', OLD.id,
            'animal_id', OLD.animal_id,
            'changed_by', OLD.changed_by,
            'old_life_status', OLD.old_life_status,
            'new_life_status', OLD.new_life_status,
            'old_health_status', OLD.old_health_status,
            'new_health_status', OLD.new_health_status,
            'reason', OLD.reason,
            'changed_at', OLD.changed_at
        ),
        JSON_OBJECT(),
        '',
        COALESCE(@audit_ip, 'SYSTEM'),
        NOW(6)
    );
END//
DELIMITER ;

