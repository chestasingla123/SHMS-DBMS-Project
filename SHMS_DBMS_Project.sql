-- SMART HOSPITAL MANAGEMENT SYSTEM
-- PHASE 3 COMPLETE SQL CODE

DROP DATABASE IF EXISTS shms_phase3;

CREATE DATABASE shms_phase3;

USE shms_phase3;

-- 1. DEPARTMENT TABLE

CREATE TABLE Department (
    DepartmentID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    DepartmentName VARCHAR(80) NOT NULL UNIQUE,
    Location VARCHAR(100),
    ContactNo VARCHAR(15),
    Status VARCHAR(10) DEFAULT 'Active',
    CHECK (Status IN ('Active','Inactive'))
);

-- 2. PATIENT TABLE

CREATE TABLE Patient (
    PatientID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientName VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender VARCHAR(10) NOT NULL,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100),
    HouseBuilding VARCHAR(100),
    Street VARCHAR(100),
    City VARCHAR(50),
    State VARCHAR(50),
    Pincode CHAR(6),
    BloodGroup VARCHAR(3),
    EmergencyContact VARCHAR(15),
    CHECK (Gender IN ('Male','Female','Other')),
    CHECK (BloodGroup IS NULL OR BloodGroup IN
    ('A+','A-','B+','B-','AB+','AB-','O+','O-'))
);

-- 3. PATIENT ALLERGY TABLE

CREATE TABLE PatientAllergy (
    PatientID INT UNSIGNED NOT NULL,
    Allergy VARCHAR(80) NOT NULL,
    PRIMARY KEY (PatientID, Allergy),
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID)
);

-- 4. DOCTOR TABLE

CREATE TABLE Doctor (
    DoctorID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    DepartmentID INT UNSIGNED NOT NULL,
    DoctorName VARCHAR(100) NOT NULL,
    Specialization VARCHAR(80),
    Qualification VARCHAR(100),
    ExperienceYears SMALLINT DEFAULT 0,
    Phone VARCHAR(15) NOT NULL,
    Email VARCHAR(100) UNIQUE,
    AvailabilityStatus VARCHAR(10) DEFAULT 'Active',
    FOREIGN KEY (DepartmentID) REFERENCES Department(DepartmentID),
    CHECK (ExperienceYears >= 0),
    CHECK (AvailabilityStatus IN ('Active','OnLeave','Inactive'))
);

-- 5. ROOM TABLE

CREATE TABLE Room (
    RoomID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    RoomNumber VARCHAR(10) UNIQUE NOT NULL,
    RoomType VARCHAR(30) NOT NULL,
    Floor SMALLINT,
    DailyRate DECIMAL(10,2) DEFAULT 0,
    Status VARCHAR(15) DEFAULT 'Available',
    CHECK (DailyRate >= 0),
    CHECK (Status IN ('Available','Occupied','Maintenance'))
);

-- 6. BED TABLE

CREATE TABLE Bed (
    RoomID INT UNSIGNED NOT NULL,
    BedNumber SMALLINT UNSIGNED NOT NULL,
    BedStatus VARCHAR(15) DEFAULT 'Available',
    PRIMARY KEY (RoomID, BedNumber),
    FOREIGN KEY (RoomID) REFERENCES Room(RoomID),
    CHECK (BedStatus IN ('Available','Occupied','Maintenance'))
);

-- 7. MEDICATION TABLE

CREATE TABLE Medication (
    MedicationID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    MedicationName VARCHAR(100) NOT NULL,
    MedicineType VARCHAR(30),
    Strength VARCHAR(30),
    Manufacturer VARCHAR(100),
    UnitPrice DECIMAL(10,2) DEFAULT 0,
    Status VARCHAR(10) DEFAULT 'Active',
    CHECK (UnitPrice >= 0),
    CHECK (Status IN ('Active','Inactive'))
);

-- 8. LAB TEST TABLE

CREATE TABLE LabTest (
    TestID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    TestName VARCHAR(100) NOT NULL,
    TestCategory VARCHAR(50),
    SampleType VARCHAR(30),
    TestCost DECIMAL(10,2) DEFAULT 0,
    NormalRange VARCHAR(100),
    Status VARCHAR(10) DEFAULT 'Active',
    CHECK (TestCost >= 0),
    CHECK (Status IN ('Active','Inactive'))
);

-- 9. APPOINTMENT TABLE

CREATE TABLE Appointment (
    AppointmentID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientID INT UNSIGNED NOT NULL,
    DoctorID INT UNSIGNED NOT NULL,
    AppointmentDate DATE NOT NULL,
    AppointmentTime TIME NOT NULL,
    Reason VARCHAR(255),
    Status VARCHAR(10) DEFAULT 'Scheduled',

    ActiveFlag TINYINT GENERATED ALWAYS AS
    (IF(Status='Scheduled',1,NULL)) STORED,

    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID),

    UNIQUE (AppointmentID, PatientID),

    UNIQUE (DoctorID, AppointmentDate,
    AppointmentTime, ActiveFlag),

    CHECK (Status IN
    ('Scheduled','Completed','Cancelled','NoShow'))
);

-- 10. ADMISSION TABLE

CREATE TABLE Admission (
    AdmissionID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientID INT UNSIGNED NOT NULL,
    AdmissionDateTime DATETIME NOT NULL,
    DischargeDateTime DATETIME,
    AdmissionType VARCHAR(10) NOT NULL,
    DiagnosisAtAdmission VARCHAR(255),
    Status VARCHAR(10) DEFAULT 'Planned',
    RoomID INT UNSIGNED,
    BedNumber SMALLINT UNSIGNED,
    AllotmentDateTime DATETIME,
    ReleaseDateTime DATETIME,

    ActiveBedFlag TINYINT GENERATED ALWAYS AS
    (
        IF(RoomID IS NOT NULL AND ReleaseDateTime IS NULL
        AND Status IN ('Planned','Admitted'),1,NULL)
    ) STORED,

    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),

    FOREIGN KEY (RoomID,BedNumber)
    REFERENCES Bed(RoomID,BedNumber),

    UNIQUE (AdmissionID,PatientID),

    UNIQUE (RoomID,BedNumber,ActiveBedFlag),

    CHECK (AdmissionType IN ('Planned','Emergency')),

    CHECK (Status IN
    ('Planned','Admitted','Discharged','Cancelled')),

    CHECK (
    (RoomID IS NULL AND BedNumber IS NULL)
    OR
    (RoomID IS NOT NULL AND BedNumber IS NOT NULL)
    ),

    CHECK (DischargeDateTime IS NULL
    OR DischargeDateTime >= AdmissionDateTime),

    CHECK (ReleaseDateTime IS NULL
    OR AllotmentDateTime IS NULL
    OR ReleaseDateTime >= AllotmentDateTime)
);

-- 11. PRESCRIPTION TABLE

CREATE TABLE Prescription (
    PrescriptionID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientID INT UNSIGNED NOT NULL,
    DoctorID INT UNSIGNED NOT NULL,
    PrescriptionDate DATE NOT NULL,
    Diagnosis VARCHAR(255),
    Notes TEXT,
    Status VARCHAR(10) DEFAULT 'Active',
    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID),
    CHECK (Status IN ('Active','Completed','Cancelled'))
);

-- 12. PRESCRIPTION MEDICATION TABLE

CREATE TABLE PrescriptionMedication (
    PrescriptionID INT UNSIGNED NOT NULL,
    MedicationID INT UNSIGNED NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Frequency VARCHAR(50) NOT NULL,
    Duration VARCHAR(50),
    Quantity INT UNSIGNED DEFAULT 1,
    Instructions VARCHAR(255),

    PRIMARY KEY (PrescriptionID,MedicationID),

    FOREIGN KEY (PrescriptionID)
    REFERENCES Prescription(PrescriptionID),

    FOREIGN KEY (MedicationID)
    REFERENCES Medication(MedicationID),

    CHECK (Quantity > 0)
);

-- 13. LAB ORDER TABLE

CREATE TABLE LabOrder (
    LabOrderID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientID INT UNSIGNED NOT NULL,
    DoctorID INT UNSIGNED NOT NULL,
    OrderDate DATE NOT NULL,
    Priority VARCHAR(15) DEFAULT 'Routine',
    Status VARCHAR(12) DEFAULT 'Ordered',
    ReportDate DATE,

    FOREIGN KEY (PatientID) REFERENCES Patient(PatientID),
    FOREIGN KEY (DoctorID) REFERENCES Doctor(DoctorID),

    CHECK (Status IN
    ('Ordered','InProgress','Completed','Cancelled')),

    CHECK (ReportDate IS NULL OR ReportDate >= OrderDate)
);

-- 14. LAB ORDER TEST TABLE

CREATE TABLE LabOrderTest (
    LabOrderID INT UNSIGNED NOT NULL,
    TestID INT UNSIGNED NOT NULL,
    ResultValue VARCHAR(100),
    ResultUnit VARCHAR(30),
    ResultStatus VARCHAR(30),
    Remarks VARCHAR(255),
    ResultDate DATE,

    PRIMARY KEY (LabOrderID,TestID),

    FOREIGN KEY (LabOrderID)
    REFERENCES LabOrder(LabOrderID),

    FOREIGN KEY (TestID)
    REFERENCES LabTest(TestID)
);

-- 15. BILL TABLE

CREATE TABLE Bill (
    BillID INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    PatientID INT UNSIGNED NOT NULL,
    AppointmentID INT UNSIGNED,
    AdmissionID INT UNSIGNED,
    BillDate DATE NOT NULL,
    BillType VARCHAR(30) NOT NULL,
    Subtotal DECIMAL(10,2) DEFAULT 0,
    Discount DECIMAL(10,2) DEFAULT 0,
    Tax DECIMAL(10,2) DEFAULT 0,

    NetAmount DECIMAL(10,2)
    GENERATED ALWAYS AS
    (Subtotal-Discount+Tax) STORED,

    PaidAmount DECIMAL(10,2) DEFAULT 0,
    PaymentMode VARCHAR(20),
    PaymentStatus VARCHAR(15) DEFAULT 'Pending',

    UNIQUE (AppointmentID),

    FOREIGN KEY (PatientID)
    REFERENCES Patient(PatientID),

    FOREIGN KEY (AppointmentID,PatientID)
    REFERENCES Appointment(AppointmentID,PatientID),

    FOREIGN KEY (AdmissionID,PatientID)
    REFERENCES Admission(AdmissionID,PatientID),

    CHECK (Subtotal >= 0 AND Discount >= 0
    AND Tax >= 0 AND PaidAmount >= 0),

    CHECK (Discount <= Subtotal),

    CHECK (PaidAmount <= Subtotal-Discount+Tax),

    CHECK (PaymentStatus IN
    ('Pending','PartiallyPaid','Paid')),

    CHECK (AppointmentID IS NULL OR AdmissionID IS NULL)
);

-- PATIENT AGE VIEW

CREATE VIEW vw_patient_age AS
SELECT PatientID,PatientName,DOB,
TIMESTAMPDIFF(YEAR,DOB,CURDATE()) AS Age
FROM Patient;


-- =====================================
-- SAMPLE DATA INSERTION
-- =====================================

-- DEPARTMENT

INSERT INTO Department VALUES
(1,'Cardiology','Block A Floor 2','0120-4001101','Active'),
(2,'Orthopaedics','Block B Floor 1','0120-4001102','Active'),
(3,'General Medicine','Block A Ground Floor','0120-4001103','Active'),
(4,'Pathology','Block C Floor 1','0120-4001104','Active');

-- PATIENT

INSERT INTO Patient VALUES
(1,'Aarav Sharma','1994-03-12','Male','9876500001','aarav.sharma@mail.example','H-12','Sector 21','Noida','Uttar Pradesh','201301','B+','9876500101'),
(2,'Meera Nair','1988-07-25','Female','9876500002','meera.nair@mail.example','Flat 4B','MG Road','Kochi','Kerala','682016','O+','9876500102'),
(3,'Rohan Gupta','2001-11-02','Male','9876500003',NULL,'221','Karol Bagh','New Delhi','Delhi','110005','A+','9876500103'),
(4,'Priya Singh','1975-01-30','Female','9876500004','priya.singh@mail.example','B-7','Gomti Nagar','Lucknow','Uttar Pradesh','226010','AB+','9876500104'),
(5,'Kabir Malhotra','1960-09-09','Male','9876500005','kabir.m@mail.example','H-40','Sector 50','Noida','Uttar Pradesh','201301','O-','9876500105'),
(6,'Ananya Das','2010-05-18','Female','9876500006',NULL,'Flat 12','Salt Lake','Kolkata','West Bengal','700091','A-','9876500106');

-- PATIENT ALLERGY

INSERT INTO PatientAllergy VALUES
(1,'Penicillin'),
(1,'Dust'),
(2,'Peanuts'),
(4,'Sulfa drugs'),
(5,'Aspirin');

-- DOCTOR

INSERT INTO Doctor VALUES
(1,1,'Dr. Rakesh Verma','Cardiologist','MD, DM Cardiology',14,'9876543101','rakesh.verma@shms.example','Active'),
(2,2,'Dr. Neha Kapoor','Orthopaedic Surgeon','MS Orthopaedics',9,'9876543102','neha.kapoor@shms.example','Active'),
(3,3,'Dr. Arvind Menon','Physician','MD Medicine',11,'9876543103','arvind.menon@shms.example','Active'),
(4,3,'Dr. Sunita Rao','Physician','MBBS, DNB',6,'9876543104','sunita.rao@shms.example','OnLeave'),
(5,4,'Dr. Imran Sheikh','Pathologist','MD Pathology',8,'9876543105','imran.sheikh@shms.example','Active');

-- ROOM

INSERT INTO Room VALUES
(1,'101','General Ward',1,1500,'Available'),
(2,'102','Semi-Private',1,3000,'Occupied'),
(3,'201','Private',2,5500,'Available'),
(4,'301','ICU',3,12000,'Occupied');

-- BED

INSERT INTO Bed VALUES
(1,1,'Available'),
(1,2,'Available'),
(2,1,'Occupied'),
(2,2,'Available'),
(3,1,'Available'),
(4,1,'Occupied'),
(4,2,'Available');

-- MEDICATION

INSERT INTO Medication VALUES
(1,'Paracetamol','Tablet','500 mg','Sunrise Pharma',2.50,'Active'),
(2,'Amlodipine','Tablet','5 mg','Medico Labs',6,'Active'),
(3,'Cetirizine','Tablet','10 mg','Medico Labs',3,'Active'),
(4,'Cholecalciferol','Capsule','60000 IU','Healwell',45,'Active'),
(5,'Diclofenac','Tablet','50 mg','Sunrise Pharma',4.50,'Active'),
(6,'Atorvastatin','Tablet','10 mg','Healwell',8,'Active');

-- LAB TEST

INSERT INTO LabTest VALUES
(1,'Complete Blood Count','Haematology','Blood',350,'Hb 12-16 g/dL','Active'),
(2,'Lipid Profile','Biochemistry','Blood',600,'LDL below 100 mg/dL','Active'),
(3,'Blood Glucose Fasting','Biochemistry','Blood',120,'70-100 mg/dL','Active'),
(4,'Vitamin D (25-OH)','Biochemistry','Blood',1100,'30-100 ng/mL','Active'),
(5,'X-Ray Wrist','Radiology','None',500,NULL,'Active');

-- APPOINTMENT

INSERT INTO Appointment
(AppointmentID,PatientID,DoctorID,AppointmentDate,
AppointmentTime,Reason,Status)
VALUES
(1,1,1,'2026-10-06','10:00:00','Chest discomfort','Completed'),
(2,3,3,'2026-10-07','11:30:00','Fever and cough','Completed'),
(3,2,3,'2026-10-12','09:30:00','Routine check-up','Completed'),
(4,4,2,'2026-10-14','16:00:00','Knee pain','Completed'),
(5,6,3,'2026-10-21','10:30:00','Skin rash','Cancelled'),
(6,3,3,'2026-10-21','10:30:00','Follow-up for fever','Scheduled'),
(7,5,1,'2026-10-28','12:00:00','Follow-up after discharge','Scheduled'),
(8,1,2,'2026-10-27','15:30:00','Wrist fracture review','Scheduled');

-- ADMISSION

INSERT INTO Admission
(AdmissionID,PatientID,AdmissionDateTime,
DischargeDateTime,AdmissionType,DiagnosisAtAdmission,
Status,RoomID,BedNumber,AllotmentDateTime,ReleaseDateTime)
VALUES
(1,5,'2026-10-05 10:15:00','2026-10-09 11:00:00',
'Emergency','Chest pain, suspected angina',
'Discharged',4,1,'2026-10-05 10:40:00',
'2026-10-09 11:00:00'),

(2,4,'2026-10-18 09:00:00',NULL,
'Planned','Knee replacement surgery',
'Admitted',2,1,'2026-10-18 09:30:00',NULL),

(3,1,'2026-10-20 18:20:00',NULL,
'Emergency','Fracture of left wrist',
'Admitted',4,2,'2026-10-20 18:45:00',NULL),

(4,2,'2026-10-25 08:30:00',NULL,
'Planned','Observation for fever',
'Planned',NULL,NULL,NULL,NULL);

-- PRESCRIPTION

INSERT INTO Prescription VALUES
(1,1,1,'2026-10-06','Mild hypertension','Reduce salt intake','Completed'),
(2,3,3,'2026-10-07','Viral fever','Plenty of fluids','Completed'),
(3,2,3,'2026-10-12','Vitamin D deficiency',NULL,'Active'),
(4,4,2,'2026-10-14','Osteoarthritis of knee','Physiotherapy advised','Active'),
(5,5,1,'2026-10-09','Stable angina','Continue medicines','Active');

-- PRESCRIPTION MEDICATION

INSERT INTO PrescriptionMedication VALUES
(1,2,'5 mg','Once daily','14 days',14,'Take in morning'),
(2,1,'500 mg','Thrice daily','5 days',15,'After food'),
(2,3,'10 mg','Once daily','5 days',5,'At bedtime'),
(3,4,'60000 IU','Once weekly','8 weeks',8,'After meal'),
(4,5,'50 mg','Twice daily','7 days',14,'After food'),
(4,1,'500 mg','As needed','7 days',10,'If pain occurs'),
(5,2,'5 mg','Once daily','30 days',30,NULL),
(5,6,'10 mg','Once daily','30 days',30,'After dinner');

-- LAB ORDER

INSERT INTO LabOrder VALUES
(1,1,1,'2026-10-06','Routine','Completed','2026-10-07'),
(2,2,3,'2026-10-12','Routine','Completed','2026-10-13'),
(3,5,1,'2026-10-05','Urgent','Completed','2026-10-05'),
(4,1,2,'2026-10-20','Urgent','InProgress',NULL);

-- LAB ORDER TEST

INSERT INTO LabOrderTest VALUES
(1,2,'182','mg/dL','High','Diet control advised','2026-10-07'),
(1,3,'96','mg/dL','Normal',NULL,'2026-10-07'),
(2,4,'14','ng/mL','Low','Supplement started','2026-10-13'),
(2,1,'13.1','g/dL','Normal',NULL,'2026-10-13'),
(3,2,'140','mg/dL','High',NULL,'2026-10-05'),
(4,5,NULL,NULL,NULL,NULL,NULL);

-- BILL

INSERT INTO Bill
(BillID,PatientID,AppointmentID,AdmissionID,BillDate,
BillType,Subtotal,Discount,Tax,PaidAmount,PaymentMode,PaymentStatus)
VALUES
(1,1,1,NULL,'2026-10-06','Consultation',800,0,40,840,'UPI','Paid'),
(2,3,2,NULL,'2026-10-07','Consultation',500,0,25,525,'Cash','Paid'),
(3,2,3,NULL,'2026-10-12','Consultation',500,50,22.50,0,NULL,'Pending'),
(4,4,4,NULL,'2026-10-14','Consultation',800,0,40,400,'Card','PartiallyPaid'),
(5,5,NULL,1,'2026-10-09','Inpatient Final',52000,2000,2500,52500,'Card','Paid'),
(6,5,NULL,1,'2026-10-07','Inpatient Interim',20000,0,0,20000,'Cash','Paid'),
(7,4,NULL,2,'2026-10-19','Inpatient Interim',15000,0,750,0,NULL,'Pending');

-- FINAL CHECKS

SHOW TABLES;

SELECT * FROM Patient;

SELECT * FROM Doctor;

SELECT * FROM Department;

SELECT * FROM Appointment;

SELECT * FROM Admission;

SELECT * FROM Bill;

SELECT * FROM vw_patient_age;