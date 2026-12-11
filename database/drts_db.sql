-- =====================================================================
--  DIGITAL PATIENT REFERRAL AND TRANSFER SYSTEM (DPRTS)
--  Database script for MySQL / MariaDB (XAMPP)
--  Author : Yurub Abdullahi Hillow  (BIT/2024/59384)
--  Import : phpMyAdmin > Import > choose this file > Go
-- =====================================================================

DROP DATABASE IF EXISTS drts_db;
CREATE DATABASE drts_db CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE drts_db;

-- ---------------------------------------------------------------------
-- 1. FACILITIES : health facilities that send and receive referrals
-- ---------------------------------------------------------------------
CREATE TABLE facilities (
  facility_id    INT(11)      NOT NULL AUTO_INCREMENT,
  facility_code  VARCHAR(20)  NOT NULL,
  facility_name  VARCHAR(150) NOT NULL,
  facility_level ENUM('Level 2','Level 3','Level 4','Level 5','Level 6') NOT NULL,
  county         VARCHAR(60)  NOT NULL,
  town           VARCHAR(80)  NOT NULL,
  phone          VARCHAR(20)  NOT NULL,
  email          VARCHAR(120) DEFAULT NULL,
  status         ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (facility_id),
  UNIQUE KEY uq_facility_code (facility_code)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. USERS : system users, each one belongs to a facility
-- ---------------------------------------------------------------------
CREATE TABLE users (
  user_id       INT(11)      NOT NULL AUTO_INCREMENT,
  facility_id   INT(11)      NOT NULL,
  full_name     VARCHAR(120) NOT NULL,
  username      VARCHAR(50)  NOT NULL,
  email         VARCHAR(120) NOT NULL,
  phone         VARCHAR(20)  NOT NULL,
  designation   VARCHAR(80)  NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  role          ENUM('admin','health_worker','receiving_staff') NOT NULL,
  status        ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
  last_login    DATETIME     DEFAULT NULL,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_username (username),
  UNIQUE KEY uq_email (email),
  CONSTRAINT fk_users_facility FOREIGN KEY (facility_id)
      REFERENCES facilities (facility_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. PATIENTS : patients registered at a facility
-- ---------------------------------------------------------------------
CREATE TABLE patients (
  patient_id        INT(11)      NOT NULL AUTO_INCREMENT,
  patient_no        VARCHAR(20)  NOT NULL,
  first_name        VARCHAR(60)  NOT NULL,
  last_name         VARCHAR(60)  NOT NULL,
  gender            ENUM('Male','Female') NOT NULL,
  date_of_birth     DATE         NOT NULL,
  national_id       VARCHAR(20)  DEFAULT NULL,
  phone             VARCHAR(20)  DEFAULT NULL,
  county            VARCHAR(60)  NOT NULL,
  next_of_kin       VARCHAR(120) NOT NULL,
  next_of_kin_phone VARCHAR(20)  NOT NULL,
  facility_id       INT(11)      NOT NULL,
  registered_by     INT(11)      NOT NULL,
  created_at        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (patient_id),
  UNIQUE KEY uq_patient_no (patient_no),
  CONSTRAINT fk_patients_facility FOREIGN KEY (facility_id)
      REFERENCES facilities (facility_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_patients_user FOREIGN KEY (registered_by)
      REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. REFERRALS : one referral of a patient from one facility to another
-- ---------------------------------------------------------------------
CREATE TABLE referrals (
  referral_id      INT(11)      NOT NULL AUTO_INCREMENT,
  referral_no      VARCHAR(20)  NOT NULL,
  patient_id       INT(11)      NOT NULL,
  from_facility_id INT(11)      NOT NULL,
  to_facility_id   INT(11)      NOT NULL,
  referred_by      INT(11)      NOT NULL,
  department       VARCHAR(80)  NOT NULL,
  diagnosis        VARCHAR(255) NOT NULL,
  clinical_summary TEXT         NOT NULL,
  treatment_given  TEXT         NOT NULL,
  reason           TEXT         NOT NULL,
  urgency          ENUM('Routine','Urgent','Emergency') NOT NULL DEFAULT 'Routine',
  transport_mode   ENUM('Ambulance','Private vehicle','Public transport','Other') NOT NULL,
  status           ENUM('Pending','Accepted','Rejected','In Transit','Received') NOT NULL DEFAULT 'Pending',
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (referral_id),
  UNIQUE KEY uq_referral_no (referral_no),
  KEY idx_ref_status (status),
  CONSTRAINT fk_ref_patient FOREIGN KEY (patient_id)
      REFERENCES patients (patient_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_ref_from FOREIGN KEY (from_facility_id)
      REFERENCES facilities (facility_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_ref_to FOREIGN KEY (to_facility_id)
      REFERENCES facilities (facility_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_ref_user FOREIGN KEY (referred_by)
      REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. REFERRAL_TRACKING : every status change of a referral (history)
-- ---------------------------------------------------------------------
CREATE TABLE referral_tracking (
  tracking_id INT(11)  NOT NULL AUTO_INCREMENT,
  referral_id INT(11)  NOT NULL,
  status      ENUM('Pending','Accepted','Rejected','In Transit','Received') NOT NULL,
  comment     TEXT     DEFAULT NULL,
  updated_by  INT(11)  NOT NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (tracking_id),
  CONSTRAINT fk_track_ref FOREIGN KEY (referral_id)
      REFERENCES referrals (referral_id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_track_user FOREIGN KEY (updated_by)
      REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. FEEDBACK : outcome sent back to the referring facility
-- ---------------------------------------------------------------------
CREATE TABLE feedback (
  feedback_id  INT(11)  NOT NULL AUTO_INCREMENT,
  referral_id  INT(11)  NOT NULL,
  given_by     INT(11)  NOT NULL,
  outcome      ENUM('Admitted','Treated and discharged','Referred further','Died') NOT NULL,
  notes        TEXT     NOT NULL,
  follow_up    TEXT     DEFAULT NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (feedback_id),
  UNIQUE KEY uq_feedback_ref (referral_id),
  CONSTRAINT fk_fb_ref FOREIGN KEY (referral_id)
      REFERENCES referrals (referral_id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_fb_user FOREIGN KEY (given_by)
      REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 7. NOTIFICATIONS : alerts shown to the users of a facility
-- ---------------------------------------------------------------------
CREATE TABLE notifications (
  notification_id INT(11)      NOT NULL AUTO_INCREMENT,
  facility_id     INT(11)      NOT NULL,
  referral_id     INT(11)      DEFAULT NULL,
  message         VARCHAR(255) NOT NULL,
  is_read         TINYINT(1)   NOT NULL DEFAULT 0,
  created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (notification_id),
  CONSTRAINT fk_notif_facility FOREIGN KEY (facility_id)
      REFERENCES facilities (facility_id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_notif_ref FOREIGN KEY (referral_id)
      REFERENCES referrals (referral_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 8. AUDIT_LOGS : record of important user actions (accountability)
-- ---------------------------------------------------------------------
CREATE TABLE audit_logs (
  log_id     INT(11)      NOT NULL AUTO_INCREMENT,
  user_id    INT(11)      NOT NULL,
  action     VARCHAR(60)  NOT NULL,
  details    VARCHAR(255) NOT NULL,
  ip_address VARCHAR(45)  NOT NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id),
  CONSTRAINT fk_log_user FOREIGN KEY (user_id)
      REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
--  SAMPLE DATA (for testing only - not real patients)
--  Logins:  admin / Admin@123      all other users / Pass@123
-- =====================================================================

INSERT INTO facilities (facility_code, facility_name, facility_level, county, town, phone, email, created_at) VALUES
('FAC-001','Garissa County Referral Hospital','Level 5','Garissa','Garissa Town','0722 100 201','info@gcrh.example.ke','2026-07-01 08:00:00'),
('FAC-002','Kenyatta National Hospital','Level 6','Nairobi','Upper Hill','0722 100 202','referrals@knh.example.ke','2026-07-01 08:05:00'),
('FAC-003','Masalani Sub-County Hospital','Level 4','Garissa','Masalani','0722 100 203','masalani@health.example.ke','2026-07-01 08:10:00'),
('FAC-004','Dadaab Sub-County Hospital','Level 4','Garissa','Dadaab','0722 100 204','dadaab@health.example.ke','2026-07-01 08:15:00'),
('FAC-005','Mbalambala Health Centre','Level 3','Garissa','Mbalambala','0722 100 205',NULL,'2026-07-01 08:20:00'),
('FAC-006','Wajir County Referral Hospital','Level 5','Wajir','Wajir Town','0722 100 206','info@wcrh.example.ke','2026-07-01 08:25:00'),
('FAC-007','Modogashe Health Centre','Level 3','Garissa','Modogashe','0722 100 207',NULL,'2026-07-01 08:30:00');

INSERT INTO users (facility_id, full_name, username, email, phone, designation, password_hash, role, last_login, created_at) VALUES
(1,'System Administrator','admin','admin@dprts.example.ke','0700 000 001','ICT Officer','$2y$10$Rhwp/dI0aH10n7373jpTr.jyxlSeMcvlAwyw2a6NxtUjuwPr.b16q','admin',NULL,'2026-07-01 09:00:00'),
(4,'Fatuma Ali Hassan','fatuma','fatuma.ali@dprts.example.ke','0711 234 501','Clinical Officer','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','health_worker',NULL,'2026-07-02 09:00:00'),
(3,'John Otieno Ouma','otieno','john.otieno@dprts.example.ke','0711 234 502','Nursing Officer','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','health_worker',NULL,'2026-07-02 09:10:00'),
(1,'Mercy Wanjiku Kamau','mercy','mercy.wanjiku@dprts.example.ke','0711 234 503','Referral Desk Nurse','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','receiving_staff',NULL,'2026-07-02 09:20:00'),
(2,'Abdi Noor Mohamed','abdi','abdi.noor@dprts.example.ke','0711 234 504','Medical Officer','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','receiving_staff',NULL,'2026-07-02 09:30:00'),
(5,'Halima Yussuf Abdi','halima','halima.yussuf@dprts.example.ke','0711 234 505','Clinical Officer','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','health_worker',NULL,'2026-07-03 09:00:00'),
(1,'Peter Kiprono Langat','kiprono','peter.kiprono@dprts.example.ke','0711 234 506','Health Records Officer','$2y$10$gKdN/13IigTBc/kfPJjwOOpX227VKg6I5wz0siAwSs7jzviizqw26','health_worker',NULL,'2026-07-03 09:10:00');

INSERT INTO patients (patient_no, first_name, last_name, gender, date_of_birth, national_id, phone, county, next_of_kin, next_of_kin_phone, facility_id, registered_by, created_at) VALUES
('PT-2026-0001','Ahmed','Mohamed Farah','Male','1984-03-12','24567811','0722 410 001','Garissa','Khadija Farah (Wife)','0722 410 101',4,2,'2026-08-04 10:12:00'),
('PT-2026-0002','Amina','Hussein Ali','Female','1997-11-02','33451290','0722 410 002','Garissa','Hussein Ali (Father)','0722 410 102',4,2,'2026-08-11 09:40:00'),
('PT-2026-0003','Mary','Achieng Odhiambo','Female','1990-06-25','29876543','0722 410 003','Garissa','Tom Odhiambo (Husband)','0722 410 103',3,3,'2026-08-19 14:05:00'),
('PT-2026-0004','Hassan','Abdullahi Omar','Male','2019-01-14',NULL,NULL,'Garissa','Sahra Omar (Mother)','0722 410 104',5,6,'2026-09-02 11:20:00'),
('PT-2026-0005','Grace','Muthoni Njoroge','Female','1978-09-30','21345678','0722 410 005','Garissa','James Njoroge (Husband)','0722 410 105',3,3,'2026-09-15 08:55:00'),
('PT-2026-0006','Ibrahim','Aden Gedi','Male','1962-04-18','10987654','0722 410 006','Garissa','Fartun Gedi (Daughter)','0722 410 106',4,2,'2026-10-06 16:30:00'),
('PT-2026-0007','Sadia','Mohamud Issack','Female','2001-12-08','38765432','0722 410 007','Garissa','Mohamud Issack (Father)','0722 410 107',5,6,'2026-10-21 07:45:00'),
('PT-2026-0008','Kevin','Kiplagat Rotich','Male','1995-02-20','31234567','0722 410 008','Garissa','Ruth Rotich (Mother)','0722 410 108',1,7,'2026-11-03 13:15:00'),
('PT-2026-0009','Nasra','Abdirahman Hirsi','Female','1988-07-07','27654321','0722 410 009','Garissa','Abdirahman Hirsi (Husband)','0722 410 109',4,2,'2026-11-16 10:05:00');

INSERT INTO referrals (referral_no, patient_id, from_facility_id, to_facility_id, referred_by, department, diagnosis, clinical_summary, treatment_given, reason, urgency, transport_mode, status, created_at, updated_at) VALUES
('REF-2026-0001',1,4,1,2,'Surgery','Acute appendicitis','Right lower abdominal pain for 2 days, fever 38.6C, vomiting. Tenderness at McBurney point.','IV fluids (Normal Saline 1L), IV Ceftriaxone 1g, Paracetamol 1g.','Needs emergency appendectomy. No theatre services at Dadaab Sub-County Hospital.','Emergency','Ambulance','Received','2026-08-04 10:30:00','2026-08-04 16:10:00'),
('REF-2026-0002',2,4,1,2,'Maternity','Prolonged labour (primigravida, 39 weeks)','In labour for 18 hours, cervix at 6cm for the last 6 hours. Foetal heart rate 150 bpm.','IV fluids started, maternal and foetal monitoring.','Needs specialist obstetric review and possible caesarean section.','Emergency','Ambulance','Received','2026-08-11 10:00:00','2026-08-11 14:25:00'),
('REF-2026-0003',3,3,1,3,'Internal Medicine','Uncontrolled type 2 diabetes','Random blood sugar 24 mmol/L, weight loss, frequent urination. Poor control on oral drugs.','Metformin 500mg BD, health education on diet.','Needs specialist review and start of insulin therapy.','Routine','Public transport','Received','2026-08-19 14:30:00','2026-08-22 11:00:00'),
('REF-2026-0004',4,5,1,6,'Paediatrics','Severe pneumonia (child, 7 years)','Fast breathing, chest indrawing, oxygen saturation 88% on room air.','Oxygen by nasal prongs, first dose of IV Benzylpenicillin and Gentamicin.','Needs admission to paediatric ward with continuous oxygen.','Emergency','Ambulance','Received','2026-09-02 11:35:00','2026-09-02 15:50:00'),
('REF-2026-0005',5,3,2,3,'Oncology','Suspected cervical cancer','Post-coital bleeding for 4 months. VIA positive, suspicious lesion seen.','Pain management, counselling.','Needs biopsy, staging and specialised cancer care not available in the county.','Urgent','Public transport','Rejected','2026-09-15 09:10:00','2026-09-16 10:20:00'),
('REF-2026-0006',5,3,1,3,'Gynaecology','Suspected cervical cancer','Post-coital bleeding for 4 months. VIA positive, suspicious lesion seen.','Pain management, counselling.','Biopsy and specialist gynaecology review at county level first.','Urgent','Public transport','Received','2026-09-16 11:00:00','2026-09-18 09:30:00'),
('REF-2026-0007',6,4,1,2,'Internal Medicine','Hypertensive emergency','Blood pressure 210/120 mmHg, severe headache and blurred vision.','Oral Nifedipine 20mg, bed rest.','Needs close monitoring, IV antihypertensives and specialist review.','Emergency','Ambulance','In Transit','2026-10-06 16:45:00','2026-10-06 17:30:00'),
('REF-2026-0008',7,5,1,6,'Maternity','Pre-eclampsia (32 weeks)','BP 160/110 mmHg, protein in urine ++, swelling of legs.','Magnesium sulphate loading dose, Methyldopa 500mg.','Needs specialist obstetric care and neonatal unit services.','Emergency','Ambulance','Accepted','2026-10-21 08:00:00','2026-10-21 08:40:00'),
('REF-2026-0009',8,1,2,7,'Neurosurgery','Head injury with suspected subdural haematoma','Road traffic accident. GCS 11/15, left-sided weakness.','Airway support, IV fluids, CT scan done (shows bleeding).','Needs neurosurgical care not available at county level.','Emergency','Ambulance','Accepted','2026-11-03 13:30:00','2026-11-03 14:15:00'),
('REF-2026-0010',9,4,1,2,'Surgery','Obstructed inguinal hernia','Painful groin swelling for 12 hours, not reducible, vomiting.','IV fluids, analgesics, nil by mouth.','Needs surgical review and operation.','Urgent','Ambulance','Pending','2026-11-22 09:15:00','2026-11-22 09:15:00'),
('REF-2026-0011',1,4,1,2,'Surgery','Post-operative review (appendectomy)','Wound healing well, patient requests specialist follow-up.','Wound dressing done.','Specialist surgical follow-up clinic.','Routine','Public transport','Pending','2026-11-23 07:30:00','2026-11-23 07:30:00');

INSERT INTO referral_tracking (referral_id, status, comment, updated_by, created_at) VALUES
(1,'Pending','Referral created and sent.',2,'2026-08-04 10:30:00'),
(1,'Accepted','Theatre team informed. Bed available in surgical ward.',4,'2026-08-04 10:48:00'),
(1,'In Transit','Patient left in ambulance KBZ 123A with a nurse.',2,'2026-08-04 11:05:00'),
(1,'Received','Patient arrived and taken to theatre.',4,'2026-08-04 16:10:00'),
(2,'Pending','Referral created and sent.',2,'2026-08-11 10:00:00'),
(2,'Accepted','Maternity ward ready to receive.',4,'2026-08-11 10:12:00'),
(2,'In Transit','Mother on the way with ambulance.',2,'2026-08-11 10:25:00'),
(2,'Received','Mother received at maternity.',4,'2026-08-11 14:25:00'),
(3,'Pending','Referral created and sent.',3,'2026-08-19 14:30:00'),
(3,'Accepted','Booked for diabetes clinic on Friday.',4,'2026-08-20 08:30:00'),
(3,'In Transit','Patient will travel by matatu.',3,'2026-08-22 06:00:00'),
(3,'Received','Patient seen at diabetes clinic.',4,'2026-08-22 11:00:00'),
(4,'Pending','Referral created and sent.',6,'2026-09-02 11:35:00'),
(4,'Accepted','Paediatric ward has oxygen bed.',4,'2026-09-02 11:50:00'),
(4,'In Transit','Child on oxygen in ambulance.',6,'2026-09-02 12:05:00'),
(4,'Received','Child admitted to paediatric ward.',4,'2026-09-02 15:50:00'),
(5,'Pending','Referral created and sent.',3,'2026-09-15 09:10:00'),
(5,'Rejected','Please first refer to county referral hospital for biopsy. Send histology results with the patient.',5,'2026-09-16 10:20:00'),
(6,'Pending','Re-referred to county hospital after KNH advice.',3,'2026-09-16 11:00:00'),
(6,'Accepted','Booked for gynaecology clinic.',4,'2026-09-16 15:00:00'),
(6,'In Transit','Patient travelling.',3,'2026-09-18 06:30:00'),
(6,'Received','Patient seen, biopsy taken.',4,'2026-09-18 09:30:00'),
(7,'Pending','Referral created and sent.',2,'2026-10-06 16:45:00'),
(7,'Accepted','HDU bed reserved.',4,'2026-10-06 17:05:00'),
(7,'In Transit','Patient left in ambulance.',2,'2026-10-06 17:30:00'),
(8,'Pending','Referral created and sent.',6,'2026-10-21 08:00:00'),
(8,'Accepted','Maternity and newborn unit informed.',4,'2026-10-21 08:40:00'),
(9,'Pending','Referral created and sent.',7,'2026-11-03 13:30:00'),
(9,'Accepted','Neurosurgery team ready. Bring CT scan films.',5,'2026-11-03 14:15:00'),
(10,'Pending','Referral created and sent.',2,'2026-11-22 09:15:00'),
(11,'Pending','Referral created and sent.',2,'2026-11-23 07:30:00');

INSERT INTO feedback (referral_id, given_by, outcome, notes, follow_up, created_at) VALUES
(1,4,'Treated and discharged','Appendectomy done successfully. Patient recovered well and was discharged on day 3.','Wound dressing every 2 days at Dadaab Sub-County Hospital. Remove stitches after 10 days.','2026-08-07 12:00:00'),
(2,4,'Treated and discharged','Emergency caesarean section done. Mother and baby boy (3.2kg) are doing well.','Postnatal clinic after 2 weeks. Baby immunisation as per schedule.','2026-08-14 10:30:00'),
(3,4,'Treated and discharged','Started on insulin. Patient and relative trained on how to inject.','Monthly blood sugar checks at Masalani. Review at diabetes clinic in 3 months.','2026-08-22 15:00:00'),
(4,4,'Admitted','Child admitted to paediatric ward and is improving on oxygen and antibiotics.',NULL,'2026-09-03 09:00:00'),
(6,4,'Referred further','Biopsy confirmed cervical cancer stage IIB. Referred to KNH cancer centre with histology report.','Palliative support at the local facility while waiting.','2026-09-25 11:45:00');

INSERT INTO notifications (facility_id, referral_id, message, is_read, created_at) VALUES
(1,10,'New Urgent referral REF-2026-0010 from Dadaab Sub-County Hospital.',0,'2026-11-22 09:15:00'),
(1,11,'New Routine referral REF-2026-0011 from Dadaab Sub-County Hospital.',0,'2026-11-23 07:30:00'),
(4,7,'Referral REF-2026-0007 was accepted by Garissa County Referral Hospital.',1,'2026-10-06 17:05:00'),
(5,8,'Referral REF-2026-0008 was accepted by Garissa County Referral Hospital.',0,'2026-10-21 08:40:00'),
(1,9,'Referral REF-2026-0009 was accepted by Kenyatta National Hospital.',0,'2026-11-03 14:15:00'),
(3,5,'Referral REF-2026-0005 was rejected by Kenyatta National Hospital.',1,'2026-09-16 10:20:00'),
(4,1,'Feedback received for referral REF-2026-0001.',1,'2026-08-07 12:00:00');

INSERT INTO audit_logs (user_id, action, details, ip_address, created_at) VALUES
(1,'LOGIN','User logged in','127.0.0.1','2026-11-22 08:00:00'),
(2,'CREATE_REFERRAL','Created referral REF-2026-0010','127.0.0.1','2026-11-22 09:15:00'),
(2,'CREATE_REFERRAL','Created referral REF-2026-0011','127.0.0.1','2026-11-23 07:30:00');
