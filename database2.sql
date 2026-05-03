-- ================================================================
-- dz_cheptel_db_1 — Bootstrap complet
-- Tables · Index · Triggers métier · Triggers audit · Données de test
-- ================================================================

DROP DATABASE IF EXISTS dz_cheptel_db_1;
CREATE DATABASE dz_cheptel_db_1
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE dz_cheptel_db_1;

-- ================================================================
-- TABLES
-- ================================================================

CREATE TABLE IF NOT EXISTS users (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(100) NOT NULL UNIQUE,
    email         VARCHAR(191) NOT NULL UNIQUE,
    password      VARCHAR(255) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    last_name     VARCHAR(100) NOT NULL,
    phone         VARCHAR(20),
    role          ENUM('Administrator','Veterinarian','Farmer','Inspector') NOT NULL,
    is_active     BOOLEAN DEFAULT TRUE,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    reset_code              VARCHAR(255) DEFAULT NULL,
    reset_code_expiration   DATETIME     DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS farms (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    owner_id    BIGINT NOT NULL,
    name        VARCHAR(150) NOT NULL,
    location    VARCHAR(255),
    latitude    DECIMAL(10,8),
    longitude   DECIMAL(11,8),
    capacity    INT DEFAULT 0,
    status      ENUM('Active','Suspended','Closed') DEFAULT 'Active',
    is_verified BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_farms_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_farms_owner_id ON farms(owner_id);

CREATE TABLE IF NOT EXISTS rfid_tags (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    rfid_code   VARCHAR(100) NOT NULL UNIQUE,
    tag_type    ENUM('UHF','NFC') DEFAULT 'UHF',
    tag_status  ENUM('InStock','Assigned','Defective','Lost') DEFAULT 'InStock',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS animals (
    id                   BIGINT AUTO_INCREMENT PRIMARY KEY,
    rfid_tag_id          BIGINT UNIQUE,
    owner_id             BIGINT NOT NULL,
    farm_id              BIGINT NOT NULL,
    species              ENUM('Ovin','Bovin','Caprin','Autre') NOT NULL,
    breed                VARCHAR(100),
    gender               ENUM('Male','Female','Unknown') DEFAULT 'Unknown',
    birth_date           DATE,
    birth_place          VARCHAR(100),
    acquisition_place    VARCHAR(100),
    weight               DECIMAL(10,2),
    origin_type          ENUM('Born','Purchased','Imported') DEFAULT 'Born',
    life_status          ENUM('Active','Sold','Lost','Dead','Slaughtered') DEFAULT 'Active',
    health_status        ENUM('Healthy','UnderTreatment','Critical','Quarantined') DEFAULT 'Healthy',
    reproduction_status  ENUM('None','Pregnant','Breeding','Castrated') DEFAULT 'None',
    vaccination_status   ENUM('UpToDate','Expired','Not_vaccinated') DEFAULT 'Not_vaccinated',
    mother_id            BIGINT,
    father_id            BIGINT,
    notes                TEXT,
    created_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at           TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_animals_rfid   FOREIGN KEY (rfid_tag_id) REFERENCES rfid_tags(id) ON DELETE SET NULL,
    CONSTRAINT fk_animals_owner  FOREIGN KEY (owner_id)    REFERENCES users(id)     ON DELETE RESTRICT,
    CONSTRAINT fk_animals_farm   FOREIGN KEY (farm_id)     REFERENCES farms(id)     ON DELETE RESTRICT,
    CONSTRAINT fk_animals_mother FOREIGN KEY (mother_id)   REFERENCES animals(id)   ON DELETE SET NULL,
    CONSTRAINT fk_animals_father FOREIGN KEY (father_id)   REFERENCES animals(id)   ON DELETE SET NULL,
    CONSTRAINT chk_positive_weight CHECK (weight IS NULL OR weight > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_animals_owner_id    ON animals(owner_id);
CREATE INDEX idx_animals_farm_id     ON animals(farm_id);
CREATE INDEX idx_animals_mother_id   ON animals(mother_id);
CREATE INDEX idx_animals_father_id   ON animals(father_id);
CREATE INDEX idx_animals_rfid_tag_id ON animals(rfid_tag_id);
CREATE INDEX idx_animals_life_status ON animals(life_status);

CREATE TABLE IF NOT EXISTS movements (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    animal_id       BIGINT NOT NULL,
    from_farm_id    BIGINT NOT NULL,
    to_farm_id      BIGINT NOT NULL,
    reason          VARCHAR(255),
    move_date       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    approved_by     BIGINT,
    approval_status ENUM('Pending','Approved','Rejected') DEFAULT 'Pending',
    notes           TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_movements_animal      FOREIGN KEY (animal_id)    REFERENCES animals(id) ON DELETE RESTRICT,
    CONSTRAINT fk_movements_from_farm   FOREIGN KEY (from_farm_id) REFERENCES farms(id)   ON DELETE RESTRICT,
    CONSTRAINT fk_movements_to_farm     FOREIGN KEY (to_farm_id)   REFERENCES farms(id)   ON DELETE RESTRICT,
    CONSTRAINT fk_movements_approved_by FOREIGN KEY (approved_by)  REFERENCES users(id)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_movements_animal_id    ON movements(animal_id);
CREATE INDEX idx_movements_from_farm_id ON movements(from_farm_id);
CREATE INDEX idx_movements_to_farm_id   ON movements(to_farm_id);
CREATE INDEX idx_movements_approved_by  ON movements(approved_by);
CREATE INDEX idx_movements_approval     ON movements(approval_status);

CREATE TABLE IF NOT EXISTS health_records (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    animal_id        BIGINT NOT NULL,
    veterinarian_id  BIGINT,
    record_type      ENUM('Vaccination','Treatment','Disease','Checkup','Surgery','LabTest','Injury') NOT NULL,
    diagnosis        TEXT,
    symptoms         TEXT,
    treatment_plan   TEXT,
    visit_date       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    next_visit_date  DATE,
    is_validated     BOOLEAN DEFAULT FALSE,
    geo_latitude     DECIMAL(10,8),
    geo_longitude    DECIMAL(11,8),
    notes            TEXT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_health_records_animal       FOREIGN KEY (animal_id)       REFERENCES animals(id) ON DELETE RESTRICT,
    CONSTRAINT fk_health_records_veterinarian FOREIGN KEY (veterinarian_id) REFERENCES users(id)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_health_records_animal_id       ON health_records(animal_id);
CREATE INDEX idx_health_records_veterinarian_id ON health_records(veterinarian_id);
CREATE INDEX idx_health_records_record_type     ON health_records(record_type);

CREATE TABLE IF NOT EXISTS vaccinations (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    health_record_id  BIGINT NOT NULL,
    vaccine_name      VARCHAR(100) NOT NULL,
    vaccine_type      VARCHAR(50),
    manufacturer      VARCHAR(100),
    batch_number      VARCHAR(50),
    dose              VARCHAR(50),
    expiration_date   DATE,
    next_dose_date    DATE,
    administered_by   BIGINT,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_vaccinations_health_record   FOREIGN KEY (health_record_id) REFERENCES health_records(id) ON DELETE CASCADE,
    CONSTRAINT fk_vaccinations_administered_by FOREIGN KEY (administered_by)  REFERENCES users(id)          ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_vaccinations_health_record_id ON vaccinations(health_record_id);
CREATE INDEX idx_vaccinations_administered_by  ON vaccinations(administered_by);
CREATE INDEX idx_vaccinations_next_dose_date   ON vaccinations(next_dose_date);

CREATE TABLE IF NOT EXISTS subsidies (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    animal_id     BIGINT,
    amount        DECIMAL(12,2) NOT NULL,
    subsidy_type  VARCHAR(100),
    status        ENUM('Pending','Approved','Rejected','Paid') DEFAULT 'Pending',
    request_date  DATE,
    approved_date DATE,
    paid_date     DATE,
    approved_by   BIGINT,
    notes         TEXT,
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_subsidies_animal      FOREIGN KEY (animal_id)   REFERENCES animals(id) ON DELETE SET NULL,
    CONSTRAINT fk_subsidies_approved_by FOREIGN KEY (approved_by) REFERENCES users(id)   ON DELETE SET NULL,
    CONSTRAINT chk_subsidy_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_subsidies_animal_id   ON subsidies(animal_id);
CREATE INDEX idx_subsidies_approved_by ON subsidies(approved_by);
CREATE INDEX idx_subsidies_status      ON subsidies(status);

CREATE TABLE IF NOT EXISTS inspections (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    inspector_id     BIGINT NOT NULL,
    farm_id          BIGINT,
    inspection_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    constat_type     VARCHAR(50) DEFAULT 'General',
    result           ENUM('Compliant','Fraud','Suspicious','Pending') DEFAULT 'Pending',
    description      TEXT,
    scanned_count    INT DEFAULT 0,
    registered_count INT DEFAULT 0,
    difference       INT GENERATED ALWAYS AS (scanned_count - registered_count) STORED,
    status           ENUM('Pending','UnderReview','Resolved','Rejected') DEFAULT 'Pending',
    resolved_at      TIMESTAMP NULL,
    resolved_by      BIGINT,
    notes            TEXT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_inspections_inspector   FOREIGN KEY (inspector_id) REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_inspections_farm        FOREIGN KEY (farm_id)      REFERENCES farms(id) ON DELETE SET NULL,
    CONSTRAINT fk_inspections_resolved_by FOREIGN KEY (resolved_by)  REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_inspections_inspector_id ON inspections(inspector_id);
CREATE INDEX idx_inspections_farm_id      ON inspections(farm_id);
CREATE INDEX idx_inspections_result       ON inspections(result);

CREATE TABLE IF NOT EXISTS inspection_missing_tags (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    inspection_id BIGINT NOT NULL,
    tag_id        BIGINT NOT NULL,
    CONSTRAINT fk_missing_tags_inspection FOREIGN KEY (inspection_id) REFERENCES inspections(id) ON DELETE CASCADE,
    CONSTRAINT fk_missing_tags_tag        FOREIGN KEY (tag_id)        REFERENCES rfid_tags(id)   ON DELETE CASCADE,
    UNIQUE KEY uk_missing_tags (inspection_id, tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inspection_unknown_tags (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    inspection_id BIGINT NOT NULL,
    tag_id        BIGINT NOT NULL,
    CONSTRAINT fk_unknown_tags_inspection FOREIGN KEY (inspection_id) REFERENCES inspections(id) ON DELETE CASCADE,
    CONSTRAINT fk_unknown_tags_tag        FOREIGN KEY (tag_id)        REFERENCES rfid_tags(id)   ON DELETE CASCADE,
    UNIQUE KEY uk_unknown_tags (inspection_id, tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS inspection_images (
    id            BIGINT AUTO_INCREMENT PRIMARY KEY,
    inspection_id BIGINT NOT NULL,
    image_url     TEXT NOT NULL,
    image_type    ENUM('Photo','Screenshot','Document') DEFAULT 'Photo',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_inspection_images_inspection FOREIGN KEY (inspection_id) REFERENCES inspections(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_inspection_images_inspection_id ON inspection_images(inspection_id);

CREATE TABLE IF NOT EXISTS scan_sessions (
    id               BIGINT AUTO_INCREMENT PRIMARY KEY,
    controller_id    BIGINT NOT NULL,
    farm_id          BIGINT NOT NULL,
    session_date     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_scanned    INT DEFAULT 0,
    total_registered INT DEFAULT 0,
    difference       INT GENERATED ALWAYS AS (total_scanned - total_registered) STORED,
    is_consistent    BOOLEAN DEFAULT FALSE,
    status           ENUM('Pending','Confirmed','Disputed') DEFAULT 'Pending',
    confirmed_at     TIMESTAMP NULL,
    notes            TEXT,
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_scan_sessions_controller FOREIGN KEY (controller_id) REFERENCES users(id)  ON DELETE RESTRICT,
    CONSTRAINT fk_scan_sessions_farm       FOREIGN KEY (farm_id)       REFERENCES farms(id)  ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_scan_sessions_controller_id ON scan_sessions(controller_id);
CREATE INDEX idx_scan_sessions_farm_id       ON scan_sessions(farm_id);

CREATE TABLE IF NOT EXISTS scanned_tags (
    id              BIGINT AUTO_INCREMENT PRIMARY KEY,
    scan_session_id BIGINT NOT NULL,
    tag_id          BIGINT NOT NULL,
    scanned_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_scanned_tags_session FOREIGN KEY (scan_session_id) REFERENCES scan_sessions(id) ON DELETE CASCADE,
    CONSTRAINT fk_scanned_tags_tag     FOREIGN KEY (tag_id)          REFERENCES rfid_tags(id)     ON DELETE CASCADE,
    UNIQUE KEY uk_scanned_tags (scan_session_id, tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS notifications (
    id         BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id    BIGINT NOT NULL,
    title      VARCHAR(200) NOT NULL,
    body       TEXT,
    type       ENUM('Alert','Reminder','Warning','Info') DEFAULT 'Info',
    is_read    BOOLEAN DEFAULT FALSE,
    animal_id  BIGINT,
    farm_id    BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifications_user   FOREIGN KEY (user_id)   REFERENCES users(id)   ON DELETE CASCADE,
    CONSTRAINT fk_notifications_animal FOREIGN KEY (animal_id) REFERENCES animals(id) ON DELETE SET NULL,
    CONSTRAINT fk_notifications_farm   FOREIGN KEY (farm_id)   REFERENCES farms(id)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_notifications_user_id   ON notifications(user_id);
CREATE INDEX idx_notifications_animal_id ON notifications(animal_id);
CREATE INDEX idx_notifications_farm_id   ON notifications(farm_id);
CREATE INDEX idx_notifications_is_read   ON notifications(is_read);

CREATE TABLE IF NOT EXISTS audit_logs (
    id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id     BIGINT,
    action      VARCHAR(255) NOT NULL,
    entity_type VARCHAR(50),
    entity_id   BIGINT,
    old_values  JSON,
    new_values  JSON,
    details     TEXT,
    ip_address  VARCHAR(45),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_logs_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_audit_logs_user_id    ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity     ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

CREATE TABLE IF NOT EXISTS animal_status_history (
    id                BIGINT AUTO_INCREMENT PRIMARY KEY,
    animal_id         BIGINT NOT NULL,
    changed_by        BIGINT,
    old_life_status   VARCHAR(50),
    new_life_status   VARCHAR(50),
    old_health_status VARCHAR(50),
    new_health_status VARCHAR(50),
    reason            TEXT,
    changed_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ash_animal FOREIGN KEY (animal_id)  REFERENCES animals(id) ON DELETE CASCADE,
    CONSTRAINT fk_ash_user   FOREIGN KEY (changed_by) REFERENCES users(id)   ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE INDEX idx_ash_animal_id  ON animal_status_history(animal_id);
CREATE INDEX idx_ash_changed_at ON animal_status_history(changed_at);

-- ================================================================
-- TRIGGERS MÉTIER (8)
-- ================================================================
DELIMITER //

DROP TRIGGER IF EXISTS after_animal_status_update//
CREATE TRIGGER after_animal_status_update AFTER UPDATE ON animals FOR EACH ROW
BEGIN
    IF NEW.life_status IN ('Dead','Sold','Slaughtered') AND OLD.rfid_tag_id IS NOT NULL THEN
        UPDATE rfid_tags SET tag_status = 'InStock' WHERE id = OLD.rfid_tag_id;
    END IF;
END//

DROP TRIGGER IF EXISTS after_animal_insert//
CREATE TRIGGER after_animal_insert AFTER INSERT ON animals FOR EACH ROW
BEGIN
    IF NEW.rfid_tag_id IS NOT NULL THEN
        UPDATE rfid_tags SET tag_status = 'Assigned' WHERE id = NEW.rfid_tag_id;
    END IF;
END//

DROP TRIGGER IF EXISTS after_animal_tag_update//
CREATE TRIGGER after_animal_tag_update AFTER UPDATE ON animals FOR EACH ROW
BEGIN
    IF NOT (OLD.rfid_tag_id <=> NEW.rfid_tag_id) THEN
        IF OLD.rfid_tag_id IS NOT NULL THEN
            UPDATE rfid_tags SET tag_status = 'InStock' WHERE id = OLD.rfid_tag_id;
        END IF;
        IF NEW.rfid_tag_id IS NOT NULL THEN
            UPDATE rfid_tags SET tag_status = 'Assigned' WHERE id = NEW.rfid_tag_id;
        END IF;
    END IF;
END//

DROP TRIGGER IF EXISTS after_animal_status_history//
CREATE TRIGGER after_animal_status_history AFTER UPDATE ON animals FOR EACH ROW
BEGIN
    IF NOT (OLD.life_status <=> NEW.life_status) OR NOT (OLD.health_status <=> NEW.health_status) THEN
        INSERT INTO animal_status_history
            (animal_id, old_life_status, new_life_status, old_health_status, new_health_status)
        VALUES
            (OLD.id, OLD.life_status, NEW.life_status, OLD.health_status, NEW.health_status);
    END IF;
END//

DROP TRIGGER IF EXISTS before_movement_insert//
CREATE TRIGGER before_movement_insert BEFORE INSERT ON movements FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(50);
    SELECT life_status INTO v_status FROM animals WHERE id = NEW.animal_id;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : animal introuvable.';
    END IF;
    IF v_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : impossible de déplacer un animal non actif.';
    END IF;
    IF NEW.from_farm_id = NEW.to_farm_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : la ferme de départ et d\'arrivée doivent être différentes.';
    END IF;
END//

DROP TRIGGER IF EXISTS after_movement_approved//
CREATE TRIGGER after_movement_approved AFTER UPDATE ON movements FOR EACH ROW
BEGIN
    IF OLD.approval_status <> NEW.approval_status AND NEW.approval_status = 'Approved' THEN
        UPDATE animals SET farm_id = NEW.to_farm_id WHERE id = NEW.animal_id;
    END IF;
END//

DROP TRIGGER IF EXISTS before_animal_insert_tag_check//
CREATE TRIGGER before_animal_insert_tag_check BEFORE INSERT ON animals FOR EACH ROW
BEGIN
    DECLARE v_tag_status VARCHAR(50);
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : la date de naissance ne peut pas être dans le futur.';
    END IF;
    IF NEW.rfid_tag_id IS NOT NULL THEN
        SELECT tag_status INTO v_tag_status FROM rfid_tags WHERE id = NEW.rfid_tag_id;
        IF v_tag_status IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : tag RFID introuvable.';
        END IF;
        IF v_tag_status <> 'InStock' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : tag RFID non disponible (défectueux, perdu ou déjà assigné).';
        END IF;
    END IF;
END//

DROP TRIGGER IF EXISTS before_animal_update_tag_check//
CREATE TRIGGER before_animal_update_tag_check BEFORE UPDATE ON animals FOR EACH ROW
BEGIN
    DECLARE v_tag_status VARCHAR(50);
    IF NEW.birth_date IS NOT NULL AND NEW.birth_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : la date de naissance ne peut pas être dans le futur.';
    END IF;
    IF NEW.rfid_tag_id IS NOT NULL AND NOT (OLD.rfid_tag_id <=> NEW.rfid_tag_id) THEN
        SELECT tag_status INTO v_tag_status FROM rfid_tags WHERE id = NEW.rfid_tag_id;
        IF v_tag_status IS NULL THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : tag RFID introuvable.';
        END IF;
        IF v_tag_status <> 'InStock' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Opération refusée : tag RFID non disponible.';
        END IF;
    END IF;
END//

DELIMITER ;

-- ================================================================
-- TRIGGERS AUDIT (48) — générés par database/audit_triggers/generate.py
-- Pour régénérer : python database/audit_triggers/generate.py
-- ================================================================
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



-- ================================================================
-- VUES
-- ================================================================

CREATE OR REPLACE VIEW v_active_animals AS
SELECT
    a.id,
    a.species,
    a.breed,
    a.gender,
    a.birth_date,
    a.weight,
    a.health_status,
    a.vaccination_status,
    CONCAT(u.first_name, ' ', u.last_name) AS owner_name,
    f.name AS farm_name,
    f.location AS farm_location,
    rt.rfid_code
FROM animals a
JOIN users u ON u.id = a.owner_id
JOIN farms f ON f.id = a.farm_id
LEFT JOIN rfid_tags rt ON rt.id = a.rfid_tag_id
WHERE a.life_status = 'Active';

-- ================================================================
-- DONNEES DE SIMULATION
-- Mot de passe pour tous les utilisateurs : Test1234!
-- Hash BCrypt : $2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y
-- ================================================================

-- Les triggers audit se declenchent pendant le seed ; les marquer SEED
SET @audit_user_id := NULL;
SET @audit_ip      := 'SEED';

-- ---- users (8 lignes) ----
INSERT INTO users (username, email, password, first_name, last_name, phone, role, is_active) VALUES
('admin',        'admin@cheptel.dz',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Karim',   'Benali',   '+213 555 001 001', 'Administrator', TRUE),
('vet_amira',    'amira@cheptel.dz',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Amira',   'Hadj',     '+213 555 002 001', 'Veterinarian',  TRUE),
('vet_youssef',  'youssef@cheptel.dz',  '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Youssef', 'Mebrouk',  '+213 555 002 002', 'Veterinarian',  TRUE),
('farmer_said',  'said@cheptel.dz',     '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Said',    'Bouzidi',  '+213 555 003 001', 'Farmer',        TRUE),
('farmer_nadia', 'nadia@cheptel.dz',    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Nadia',   'Cherif',   '+213 555 003 002', 'Farmer',        TRUE),
('farmer_omar',  'omar@cheptel.dz',     '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Omar',    'Tlemcani', '+213 555 003 003', 'Farmer',        TRUE),
('insp_dalila',  'dalila@cheptel.dz',   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Dalila',  'Mansouri', '+213 555 004 001', 'Inspector',     TRUE),
('insp_rachid',  'rachid@cheptel.dz',   '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lh7y', 'Rachid',  'Zerrouki', '+213 555 004 002', 'Inspector',     TRUE);

-- ---- rfid_tags (30 lignes) ----
-- Tags 1-8 seront assignes aux animaux 1-8 via after_animal_insert
-- Tags 29=Defective, 30=Lost (inseres directement avec statut final)
INSERT INTO rfid_tags (rfid_code, tag_type, tag_status) VALUES
('DZA-UHF-000001', 'UHF', 'InStock'),
('DZA-UHF-000002', 'UHF', 'InStock'),
('DZA-UHF-000003', 'UHF', 'InStock'),
('DZA-UHF-000004', 'UHF', 'InStock'),
('DZA-UHF-000005', 'UHF', 'InStock'),
('DZA-UHF-000006', 'UHF', 'InStock'),
('DZA-UHF-000007', 'UHF', 'InStock'),
('DZA-UHF-000008', 'UHF', 'InStock'),
('DZA-UHF-000009', 'UHF', 'InStock'),
('DZA-UHF-000010', 'UHF', 'InStock'),
('DZA-UHF-000011', 'UHF', 'InStock'),
('DZA-UHF-000012', 'UHF', 'InStock'),
('DZA-UHF-000013', 'UHF', 'InStock'),
('DZA-UHF-000014', 'UHF', 'InStock'),
('DZA-UHF-000015', 'UHF', 'InStock'),
('DZA-NFC-000016', 'NFC', 'InStock'),
('DZA-NFC-000017', 'NFC', 'InStock'),
('DZA-NFC-000018', 'NFC', 'InStock'),
('DZA-UHF-000019', 'UHF', 'InStock'),
('DZA-UHF-000020', 'UHF', 'InStock'),
('DZA-UHF-000021', 'UHF', 'InStock'),
('DZA-UHF-000022', 'UHF', 'InStock'),
('DZA-UHF-000023', 'UHF', 'InStock'),
('DZA-UHF-000024', 'UHF', 'InStock'),
('DZA-UHF-000025', 'UHF', 'InStock'),
('DZA-UHF-000026', 'UHF', 'InStock'),
('DZA-UHF-000027', 'UHF', 'InStock'),
('DZA-UHF-000028', 'UHF', 'InStock'),
('DZA-UHF-000029', 'UHF', 'Defective'),
('DZA-UHF-000030', 'UHF', 'Lost');

-- ---- farms (5 lignes) ----
-- owner: said=4, nadia=5, omar=6
INSERT INTO farms (owner_id, name, location, latitude, longitude, capacity, status, is_verified) VALUES
(4, 'Ferme Bouzidi',       'Setif, Algerie',   36.19112,  5.41373,  120, 'Active',    TRUE),
(4, 'Paturage El-Hajar',   'Batna, Algerie',   35.55970,  6.17415,   60, 'Active',    FALSE),
(5, 'Exploitation Cherif', 'Blida, Algerie',   36.47004,  2.82966,   80, 'Active',    TRUE),
(6, 'Ferme Tlemcani',      'Tlemcen, Algerie', 34.87833,  1.31667,  100, 'Active',    TRUE),
(6, 'Domaine El-Wadi',     'Djelfa, Algerie',  34.67040,  3.25190,   40, 'Suspended', FALSE);

-- ---- animals (20 lignes) ----
-- rfid_tag_id 1-8 declenchent after_animal_insert => tag_status='Assigned'
-- animals 15 (Sold) et 16 (Dead) ont un statut final non-Active
INSERT INTO animals (rfid_tag_id, owner_id, farm_id, species, breed, gender, birth_date, birth_place, weight, origin_type, life_status, health_status, reproduction_status, vaccination_status, notes) VALUES
(1,    4, 1, 'Ovin',   'Ouled Djellal', 'Male',   '2022-03-15', 'Setif',   72.5,  'Born',      'Active',  'Healthy',        'None',      'UpToDate',       NULL),
(2,    4, 1, 'Ovin',   'Ouled Djellal', 'Female', '2022-05-20', 'Setif',   58.0,  'Born',      'Active',  'Healthy',        'Pregnant',  'UpToDate',       'Gestante - agnelage prevu mars 2026'),
(3,    4, 2, 'Bovin',  'Charolais',     'Male',   '2020-08-10', 'Batna',   480.0, 'Purchased', 'Active',  'Healthy',        'Breeding',  'UpToDate',       NULL),
(4,    4, 2, 'Bovin',  'Montbeliarde',  'Female', '2021-01-25', 'Batna',   390.0, 'Purchased', 'Active',  'UnderTreatment', 'None',      'Expired',        'Traitement mammite en cours'),
(5,    5, 3, 'Caprin', 'Alpine',        'Female', '2023-02-14', 'Blida',   38.5,  'Born',      'Active',  'Healthy',        'None',      'UpToDate',       NULL),
(6,    5, 3, 'Caprin', 'Alpine',        'Male',   '2023-02-14', 'Blida',   42.0,  'Born',      'Active',  'Healthy',        'None',      'UpToDate',       NULL),
(7,    6, 4, 'Ovin',   'Hamra',         'Female', '2021-11-03', 'Tlemcen', 54.0,  'Born',      'Active',  'Healthy',        'Breeding',  'UpToDate',       NULL),
(8,    6, 4, 'Ovin',   'Hamra',         'Male',   '2021-11-03', 'Tlemcen', 66.5,  'Born',      'Active',  'Healthy',        'None',      'UpToDate',       NULL),
(NULL, 4, 1, 'Ovin',   'Rembi',         'Female', '2023-07-01', 'Setif',   49.0,  'Born',      'Active',  'Healthy',        'None',      'Not_vaccinated', NULL),
(NULL, 4, 1, 'Ovin',   'Rembi',         'Male',   '2023-07-01', 'Setif',   55.0,  'Born',      'Active',  'Healthy',        'None',      'Not_vaccinated', NULL),
(NULL, 5, 3, 'Ovin',   'Kabyle',        'Female', '2022-09-18', 'Blida',   47.0,  'Imported',  'Active',  'Quarantined',    'None',      'Not_vaccinated', 'Quarantaine import - J7/21'),
(NULL, 5, 3, 'Caprin', 'Chevre locale', 'Female', '2020-06-30', 'Blida',   35.0,  'Born',      'Active',  'Healthy',        'Pregnant',  'UpToDate',       NULL),
(NULL, 6, 4, 'Bovin',  'Brune des Alpes','Female','2019-04-12', 'Tlemcen', 420.0, 'Purchased', 'Active',  'Healthy',        'None',      'UpToDate',       NULL),
(NULL, 6, 4, 'Bovin',  'Limousin',      'Male',   '2018-09-05', 'Tlemcen', 610.0, 'Purchased', 'Active',  'Healthy',        'Breeding',  'UpToDate',       NULL),
(NULL, 4, 1, 'Ovin',   'Ouled Djellal', 'Female', '2020-12-01', 'Setif',   61.0,  'Born',      'Sold',    'Healthy',        'None',      'UpToDate',       'Vendu le 2025-01-10'),
(NULL, 4, 2, 'Bovin',  'Charolais',     'Male',   '2017-03-22', 'Batna',   550.0, 'Purchased', 'Dead',    'Healthy',        'None',      'UpToDate',       'Decede - cause naturelle 2025-03-05'),
(NULL, 5, 3, 'Caprin', 'Alpine',        'Male',   '2024-01-10', 'Blida',   18.0,  'Born',      'Active',  'Healthy',        'None',      'Not_vaccinated', NULL),
(NULL, 6, 5, 'Ovin',   'Hamra',         'Female', '2023-05-15', 'Djelfa',  46.0,  'Born',      'Active',  'Critical',       'None',      'Expired',        'Fievre persistante - suivi veterinaire urgent'),
(NULL, 6, 4, 'Bovin',  'Montbeliarde',  'Female', '2022-08-20', 'Tlemcen', 375.0, 'Born',      'Active',  'Healthy',        'Pregnant',  'UpToDate',       NULL),
(NULL, 4, 1, 'Ovin',   'Rembi',         'Male',   '2024-04-01', 'Setif',   22.0,  'Born',      'Active',  'Healthy',        'None',      'Not_vaccinated', NULL);

-- ---- movements (6 lignes) ----
-- Mouvements Approved declenchent after_movement_approved => animals.farm_id mis a jour
-- NOTE: animaux 15 (Sold) et 16 (Dead) ne peuvent pas etre deplaces => on les exclut
INSERT INTO movements (animal_id, from_farm_id, to_farm_id, reason, approved_by, approval_status, notes) VALUES
(3,  2, 1, 'Regroupement troupeau',          1,    'Approved', 'Valide par admin'),
(7,  4, 3, 'Pret reproducteur',              1,    'Approved', 'Accord verbal proprietaires'),
(9,  1, 2, 'Surpopulation ferme principale', NULL, 'Pending',  NULL),
(13, 4, 1, 'Vente partielle',                NULL, 'Pending',  'En attente confirmation'),
(5,  3, 4, 'Echange reproducteur caprin',    NULL, 'Pending',  NULL),
(11, 3, 2, 'Deplacement quarantaine',        1,    'Rejected', 'Refus inspection sanitaire');

-- ---- health_records (10 lignes) ----
INSERT INTO health_records (animal_id, veterinarian_id, record_type, diagnosis, symptoms, treatment_plan, visit_date, next_visit_date, is_validated, geo_latitude, geo_longitude, notes) VALUES
(1,  2, 'Vaccination',  NULL,                          NULL,                           NULL,                                   '2025-09-15 09:00:00', '2026-09-15', TRUE,  36.19112, 5.41373, 'Vaccination annuelle FMD'),
(2,  2, 'Checkup',      'Gestation confirmee',         NULL,                           'Surveillance mensuelle',               '2025-11-20 10:30:00', '2026-01-20', TRUE,  36.19112, 5.41373, 'Gestation 4e mois'),
(4,  3, 'Treatment',    'Mammite subclinique',          'Gonflement quartier droit',    'Antibiotiques 5j + anti-inflam.',      '2025-12-10 08:00:00', '2025-12-17', TRUE,  35.55970, 6.17415, NULL),
(5,  2, 'Vaccination',  NULL,                          NULL,                           NULL,                                   '2025-08-01 11:00:00', '2026-08-01', TRUE,  36.47004, 2.82966, 'Primo-vaccination rage'),
(7,  3, 'Checkup',      'Bonne condition corporelle',  NULL,                           NULL,                                   '2025-10-05 09:30:00', NULL,         TRUE,  34.87833, 1.31667, NULL),
(11, 2, 'Disease',      'Suspicion brucellose',         'Avortement tardif, fievre',    'Isolement + serologie + declaration',  '2025-11-30 14:00:00', '2025-12-07', FALSE, 36.47004, 2.82966, 'En attente resultats labo'),
(13, 3, 'Checkup',      'Etat general satisfaisant',   NULL,                           NULL,                                   '2025-09-22 10:00:00', NULL,         TRUE,  34.87833, 1.31667, NULL),
(18, 2, 'Disease',      'Fievre hemorragique',          'Hyperthermie 41.5C, prostration','Antipyretiques + rehydratation',    '2025-12-20 08:30:00', '2025-12-23', FALSE, 34.67040, 3.25190, 'Cas critique - surveillance 24h'),
(3,  3, 'Vaccination',  NULL,                          NULL,                           NULL,                                   '2025-07-10 09:00:00', '2026-07-10', TRUE,  36.19112, 5.41373, 'FMD rappel annuel post-transfert'),
(8,  2, 'Checkup',      'Condition corporelle 3/5',    NULL,                           'Complement alimentaire recommande',    '2025-10-18 11:30:00', '2026-01-18', TRUE,  34.87833, 1.31667, NULL);

-- ---- vaccinations (5 lignes, liees aux health_records de type Vaccination) ----
INSERT INTO vaccinations (health_record_id, vaccine_name, vaccine_type, manufacturer, batch_number, dose, expiration_date, next_dose_date, administered_by) VALUES
(1, 'Aftovax',   'FMD bivalent',  'MCI Sante Animale', 'AFT-2025-0047', '2ml SC', '2026-06-30', '2026-09-15', 2),
(4, 'Rabisin',   'Antirabique',   'Merial',             'RAB-2025-1123', '1ml IM', '2027-01-31', '2026-08-01', 2),
(9, 'Aftovax',   'FMD bivalent',  'MCI Sante Animale', 'AFT-2025-0048', '2ml SC', '2026-06-30', '2026-07-10', 3),
(1, 'Pastovax',  'Pasteurellose', 'Ceva',               'PAS-2025-0312', '1ml IM', '2026-12-31', '2026-09-15', 2),
(4, 'Caprivax',  'Enterotoxemie', 'Biopharma',          'CAP-2025-0098', '1ml SC', '2026-08-01', '2026-08-01', 2);

-- ---- subsidies (6 lignes) ----
INSERT INTO subsidies (animal_id, amount, subsidy_type, status, request_date, approved_date, paid_date, approved_by, notes) VALUES
(1,  15000.00, 'Prime naissance ovin',     'Paid',     '2024-04-01', '2024-04-15', '2024-05-01', 1,    'Verse par virement'),
(2,  15000.00, 'Prime naissance ovin',     'Paid',     '2024-06-01', '2024-06-20', '2024-07-05', 1,    NULL),
(3,  45000.00, 'Aide modernisation bovin', 'Approved', '2025-02-10', '2025-03-01', NULL,         1,    'Paiement en cours'),
(5,  12000.00, 'Prime elevage caprin',     'Pending',  '2025-10-01', NULL,         NULL,         NULL, NULL),
(13, 40000.00, 'Aide reproduction bovin',  'Rejected', '2025-08-15', NULL,         NULL,         NULL, 'Dossier incomplet'),
(18, 20000.00, 'Indemnisation maladie',    'Pending',  '2025-12-21', NULL,         NULL,         NULL, 'Lie au cas fievre hemorragique');

-- ---- inspections (4 lignes) ----
INSERT INTO inspections (inspector_id, farm_id, inspection_date, constat_type, result, description, scanned_count, registered_count, status, resolved_at, resolved_by, notes) VALUES
(7, 1, '2025-10-12 09:00:00', 'Routine',   'Compliant',  'Controle annuel ferme Bouzidi - conformite totale.',             15, 15, 'Resolved',   '2025-10-12 11:30:00', 1,    'RAS'),
(8, 4, '2025-11-05 10:30:00', 'Routine',   'Fraud',      'Tags RFID manquants sur 3 animaux - signalement fraude.',       10,  8, 'Resolved',   '2025-11-20 09:00:00', 1,    '3 animaux non traces'),
(7, 3, '2025-12-01 08:00:00', 'Sanitaire', 'Suspicious', 'Animal 11 en quarantaine - suspicion brucellose.',               6,  6, 'UnderReview', NULL,                 NULL, 'Attente resultats labo'),
(8, 2, '2025-12-18 14:00:00', 'Routine',   'Pending',    NULL,                                                              0,  0, 'Pending',    NULL,                 NULL, NULL);

-- ---- inspection_images (3 lignes) ----
INSERT INTO inspection_images (inspection_id, image_url, image_type) VALUES
(1, 'https://storage.cheptel.dz/inspections/1/photo_ferme_bouzidi.jpg',   'Photo'),
(2, 'https://storage.cheptel.dz/inspections/2/fraude_tags_manquants.jpg', 'Photo'),
(2, 'https://storage.cheptel.dz/inspections/2/rapport_fraude.pdf',        'Document');

-- ---- scan_sessions (3 lignes) ----
INSERT INTO scan_sessions (controller_id, farm_id, session_date, total_scanned, total_registered, is_consistent, status, confirmed_at, notes) VALUES
(7, 1, '2025-10-12 09:30:00', 15, 15, TRUE,  'Confirmed', '2025-10-12 10:00:00', 'Session liee inspection #1'),
(8, 4, '2025-11-05 11:00:00', 10,  8, FALSE, 'Disputed',  NULL,                  'Ecart de 2 - fraude suspectee'),
(7, 3, '2025-12-01 08:30:00',  6,  6, TRUE,  'Confirmed', '2025-12-01 09:00:00', NULL);

-- ---- scanned_tags (8 lignes) ----
INSERT INTO scanned_tags (scan_session_id, tag_id, scanned_at) VALUES
(1,  1, '2025-10-12 09:31:00'),
(1,  2, '2025-10-12 09:32:00'),
(1,  9, '2025-10-12 09:33:00'),
(1, 10, '2025-10-12 09:34:00'),
(1, 11, '2025-10-12 09:35:00'),
(2,  7, '2025-11-05 11:01:00'),
(2,  8, '2025-11-05 11:02:00'),
(3,  5, '2025-12-01 08:31:00');

-- ---- notifications (8 lignes) ----
INSERT INTO notifications (user_id, title, body, type, is_read, animal_id, farm_id) VALUES
(4, 'Rappel vaccination',           'Animal #1 (Ovin) - vaccin FMD a renouveler en septembre 2026.',             'Reminder', TRUE,  1,    1),
(4, 'Gestation confirmee',          'Animal #2 est en gestation. Prochain controle : 20 jan 2026.',              'Info',     TRUE,  2,    1),
(4, 'Traitement en cours',          'Animal #4 sous antibiotiques - mammite subclinique. Controle 17/12.',       'Alert',    FALSE, 4,    2),
(5, 'Quarantaine obligatoire',      'Animal #11 - quarantaine brucellose. Declaration DSV obligatoire.',         'Alert',    FALSE, 11,   3),
(6, 'Cas critique detecte',         'Animal #18 en etat critique - fievre hemorragique. Intervention urgente.', 'Alert',    FALSE, 18,   5),
(7, 'Resultat inspection',          'Inspection #1 ferme Bouzidi : Conforme. Aucune anomalie detectee.',        'Info',     TRUE,  NULL, 1),
(8, 'Fraude detectee',              'Inspection #2 ferme Tlemcani : 3 animaux non traces. Dossier transmis.',   'Warning',  TRUE,  NULL, 4),
(1, 'Subvention en attente',        'Subvention #4 (animal #5) - prime elevage caprin a examiner.',              'Reminder', FALSE, 5,    3);
