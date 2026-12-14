CREATE DATABASE IF NOT EXISTS sency_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE sency_db;

CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    salt VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS cycles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    start_date DATE NOT NULL,
    bleeding_days INT NOT NULL,
    flow_level ENUM('LIGHT', 'MEDIUM', 'HEAVY') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cycles_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_start_date UNIQUE (user_id, start_date),
    CONSTRAINT chk_bleeding_days CHECK (bleeding_days BETWEEN 1 AND 14)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS symptoms (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    log_date DATE NOT NULL,
    symptom_type ENUM(
        'CRAMPS',
        'HEADACHE',
        'FATIGUE',
        'BLOATING',
        'BACK_PAIN',
        'NAUSEA',
        'ACNE',
        'BREAST_TENDERNESS'
    ) NOT NULL,
    severity INT NOT NULL,
    mood ENUM('HAPPY', 'NEUTRAL', 'SAD') NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_symptoms_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT uq_user_date_symptom UNIQUE (user_id, log_date, symptom_type),
    CONSTRAINT chk_severity CHECK (severity BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE INDEX idx_cycles_user_date ON cycles (user_id, start_date ASC);
CREATE INDEX idx_symptoms_user_date ON symptoms (user_id, log_date DESC);
