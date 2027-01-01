-- Part 1: Initializing Database
drop database if exists medical_center;

create database MedicalCenter CHARACTER SET utf8mb4;
use MedicalCenter;

set session sql_mode = 'STRICT_TRANS_TABLES,ONLY_FULL_GROUP_BY,NO_ENGINE_SUBSTITUTION';
select version();

SELECT @@SESSION.sql_mode;




-- Part 2: Table Creation
-- Patient
CREATE TABLE Patient (
    patientID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    last_name VARCHAR(30) NOT NULL,
    dob DATE NOT NULL,
    address VARCHAR(50) NOT NULL,
    phone INT NOT NULL,
    email VARCHAR(30) NOT NULL,
    emergency_contact_name VARCHAR(60) NOT NULL,
    emergency_contact_phone INT NOT NULL,
    medical_history VARCHAR (5000) NOT NULL DEFAULT 'NONE',
    reg_date DATE NOT NULL DEFAULT '2000-01-01',
    CONSTRAINT chk_patient_1 CHECK (phone BETWEEN 100000000 AND 999999999),
    CONSTRAINT chk_patient_2 CHECK (emergency_contact_phone BETWEEN 100000000 AND 999999999),
    CONSTRAINT chk_patient_3 CHECK (email REGEXP '^[^@[:space:]]+@[^@[:space:].]+[.][^@[:space:]]+$')
);

ALTER TABLE Patient
RENAME COLUMN patientID TO patient_id;

-- User
CREATE TABLE User (
    user_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    passwd_salt VARCHAR(255) NOT NULL,
    passwd_hash VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL,
    active_status BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_user_1 CHECK (role IN ('ADMIN','SPECIALIST','RECEPTIONIST','ACCOUNTANT')),
    CONSTRAINT chk_user_2 CHECK (active_status IN (0,1))
);

-- Specialty
CREATE TABLE Specialty (
    specialist_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL UNIQUE,
    description VARCHAR(1000) NOT NULL
);

ALTER TABLE Specialty
RENAME COLUMN specialist_id TO specialty_id;

-- Specialist
CREATE TABLE Specialist (
    user_id INT NOT NULL PRIMARY KEY,
    specialty_id INT NOT NULL,
    professional_details VARCHAR(5000),
    payment_rule VARCHAR(200) NOT NULL,
    CONSTRAINT fk_specialist_user_id FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_specialist_specialty_id FOREIGN KEY (specialty_id) REFERENCES Specialty (specialty_id) ON DELETE RESTRICT ON UPDATE RESTRICT
);

-- RecordLock
CREATE TABLE RecordLock (
    lock_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    locking_user_id INT NOT NULL,
    start DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(10) NOT null DEFAULT 'ACTIVE',
    CONSTRAINT fk_recordlock_patient_id FOREIGN KEY (patient_id) REFERENCES Patient (patient_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_recordlock_locking_user_id FOREIGN KEY (locking_user_id) REFERENCES User (user_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_recordlock_1 CHECK (status IN ('ACTIVE', 'RELEASED', 'EXPIRED')),
    CONSTRAINT chk_recordlock_2 CHECK (expires_at > start)
);

-- Case
CREATE TABLE `Case` (
    case_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    specialist_user_id INT NOT NULL,
    diagnosis VARCHAR(500),
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    start_date DATE NOT NULL,
    end_date DATE,
    CONSTRAINT fk_case_patient_id FOREIGN KEY (patient_id) REFERENCES Patient(patient_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_case_specialist_user_id FOREIGN KEY (specialist_user_id) REFERENCES Specialist(user_id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_case_1 CHECK (status IN ('OPEN', 'CLOSED')),
    CONSTRAINT chk_case_2 CHECK (end_date >= start_date),
    CONSTRAINT chk_case_3 CHECK ((status = 'OPEN' AND end_date IS NULL) OR (status = 'CLOSED' AND end_date IS NOT NULL)) 
);


-- ClinicalRecord
