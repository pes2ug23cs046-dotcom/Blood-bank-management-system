CREATE DATABASE IF NOT EXISTS BloodBankSystem;
USE BloodBankSystem;

CREATE TABLE IF NOT EXISTS Donor (
    Donor_Id INT PRIMARY KEY,
    Disease VARCHAR(100),
    Fname VARCHAR(50) NOT NULL,
    Middle_name VARCHAR(50),
    Lname VARCHAR(50) NOT NULL,
    Blood_Group VARCHAR(5) NOT NULL,
    Last_donation_date DATE,
    Street VARCHAR(100),
    City VARCHAR(50),
    Zipcode VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS Blood_Bank (
    Blood_bank_Id INT PRIMARY KEY,
    Fname VARCHAR(50) NOT NULL,
    Middle_name VARCHAR(50),
    Lname VARCHAR(50),
    Street VARCHAR(100),
    City VARCHAR(50) NOT NULL,
    Zipcode VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS Patient (
    Patient_Id INT PRIMARY KEY,
    Disease VARCHAR(100),
    Blood_Group VARCHAR(5) NOT NULL,
    Fname VARCHAR(50) NOT NULL,
    Middle_name VARCHAR(50),
    Lname VARCHAR(50) NOT NULL,
    Street VARCHAR(100),
    City VARCHAR(50),
    Zipcode VARCHAR(10),
    request_id INT UNIQUE
);

CREATE TABLE IF NOT EXISTS Donation (
    Donation_Id INT PRIMARY KEY,
    Units_Donated DECIMAL(5,2) NOT NULL,
    Date DATE NOT NULL,
    Donor_Id INT NOT NULL,
    Blood_bank_Id INT NOT NULL,
    FOREIGN KEY (Donor_Id) REFERENCES Donor(Donor_Id),
    FOREIGN KEY (Blood_bank_Id) REFERENCES Blood_Bank(Blood_bank_Id)
);

CREATE TABLE IF NOT EXISTS Stored_in (
    Donation_Id INT,
    Blood_bank_Id INT,
    PRIMARY KEY (Donation_Id, Blood_bank_Id),
    FOREIGN KEY (Donation_Id) REFERENCES Donation(Donation_Id),
    FOREIGN KEY (Blood_bank_Id) REFERENCES Blood_Bank(Blood_bank_Id)
);

CREATE TABLE IF NOT EXISTS Donor_contact (
    Donor_Id INT,
    Contact_number VARCHAR(15),
    PRIMARY KEY (Donor_Id, Contact_number),
    FOREIGN KEY (Donor_Id) REFERENCES Donor(Donor_Id)
);

CREATE TABLE IF NOT EXISTS Patient_contact (
    Patient_Id INT,
    Contact VARCHAR(15),
    PRIMARY KEY (Patient_Id, Contact),
    FOREIGN KEY (Patient_Id) REFERENCES Patient(Patient_Id)
);

CREATE TABLE IF NOT EXISTS Blood_Bank_contact (
    Blood_bank_Id INT,
    Contact VARCHAR(15),
    PRIMARY KEY (Blood_bank_Id, Contact),
    FOREIGN KEY (Blood_bank_Id) REFERENCES Blood_Bank(Blood_bank_Id)
);

CREATE TABLE IF NOT EXISTS gives_to (
    Donation_Id INT,
    Donor_Id INT,
    PRIMARY KEY (Donation_Id, Donor_Id),
    FOREIGN KEY (Donation_Id) REFERENCES Donation(Donation_Id),
    FOREIGN KEY (Donor_Id) REFERENCES Donor(Donor_Id)
);

DELIMITER //

CREATE FUNCTION NextDonationDate(last_donation DATE)
RETURNS DATE
DETERMINISTIC
BEGIN
    RETURN DATE_ADD(last_donation, INTERVAL 90 DAY);
END //

CREATE FUNCTION IsCompatible(donor_group VARCHAR(5), patient_group VARCHAR(5))
RETURNS BOOLEAN
DETERMINISTIC
BEGIN
    DECLARE compatible BOOLEAN DEFAULT FALSE;

    IF patient_group = 'O-' THEN SET compatible = (donor_group = 'O-');
    ELSEIF patient_group = 'O+' THEN SET compatible = (donor_group IN ('O+','O-'));
    ELSEIF patient_group = 'A-' THEN SET compatible = (donor_group IN ('A-','O-'));
    ELSEIF patient_group = 'A+' THEN SET compatible = (donor_group IN ('A+','A-','O+','O-'));
    ELSEIF patient_group = 'B-' THEN SET compatible = (donor_group IN ('B-','O-'));
    ELSEIF patient_group = 'B+' THEN SET compatible = (donor_group IN ('B+','B-','O+','O-'));
    ELSEIF patient_group = 'AB-' THEN SET compatible = (donor_group IN ('AB-','A-','B-','O-'));
    ELSEIF patient_group = 'AB+' THEN SET compatible = TRUE;
    END IF;

    RETURN compatible;
END //

CREATE TRIGGER UpdateLastDonationDate
AFTER INSERT ON Donation
FOR EACH ROW
BEGIN
    UPDATE Donor
    SET Last_donation_date = NEW.Date
    WHERE Donor_Id = NEW.Donor_Id;
END //

CREATE TRIGGER PreventFrequentDonation
BEFORE INSERT ON Donation
FOR EACH ROW
BEGIN
    DECLARE lastDate DATE;

    SELECT Last_donation_date INTO lastDate
    FROM Donor WHERE Donor_Id = NEW.Donor_Id;

    IF lastDate IS NOT NULL AND DATEDIFF(NEW.Date, lastDate) < 90 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Donation rejected: 90 days have not passed.';
    END IF;
END //

CREATE TRIGGER AutoStoreDonation
AFTER INSERT ON Donation
FOR EACH ROW
BEGIN
    INSERT INTO Stored_in (Donation_Id, Blood_bank_Id)
    VALUES (NEW.Donation_Id, NEW.Blood_bank_Id);
END //

CREATE PROCEDURE RequestBlood(IN patientId INT)
BEGIN
    DECLARE pGroup VARCHAR(5);

    SELECT Blood_Group INTO pGroup
    FROM Patient WHERE Patient_Id = patientId;

    SELECT d.Donor_Id, d.Fname, d.Lname, d.Blood_Group,
           dn.Date AS Last_Donation
    FROM Donor d
    JOIN Donation dn ON dn.Donor_Id = d.Donor_Id
    WHERE IsCompatible(d.Blood_Group, pGroup)
    ORDER BY dn.Date DESC;
END //

CREATE PROCEDURE AddNewDonor(
    IN donorId INT,
    IN fname VARCHAR(50),
    IN lname VARCHAR(50),
    IN bloodGroup VARCHAR(5),
    IN city VARCHAR(50),
    IN contact1 VARCHAR(15),
    IN contact2 VARCHAR(15)
)
BEGIN
    INSERT INTO Donor (Donor_Id, Fname, Lname, Blood_Group, City)
    VALUES (donorId, fname, lname, bloodGroup, city);

    INSERT INTO Donor_contact VALUES (donorId, contact1);

    IF contact2 IS NOT NULL THEN
        INSERT INTO Donor_contact VALUES (donorId, contact2);
    END IF;
END //

CREATE PROCEDURE GetDonorDetails(IN donorId INT)
BEGIN
    SELECT d.Donor_Id, d.Fname, d.Lname, d.Blood_Group,
           d.Last_donation_date, c.Contact_number
    FROM Donor d
    LEFT JOIN Donor_contact c ON c.Donor_Id = d.Donor_Id
    WHERE d.Donor_Id = donorId;
END //

DELIMITER ;

INSERT INTO Blood_Bank VALUES
(201,'Apollo','Central','Branch','100 Main St','Bengaluru','560001'),
(202,'Red','Cross','Hub','25 Elm Rd','Mumbai','400002');

INSERT INTO Donor VALUES
(101,NULL,'Alice',NULL,'Smith','O+','2025-01-01','45 Maple Ave','Bengaluru','560001'),
(102,'Tattoo','Bob','K.','Johnson','A-','2025-02-01','10 Oak St','Mumbai','400002'),
(103,NULL,'Charlie',NULL,'Brown','AB+','2024-12-20','7 River Rd','Bengaluru','560003'),
(104,'Flu','David',NULL,'Lee','B-','2025-03-01','Chennai Road','Chennai','600001');

INSERT INTO Patient VALUES
(301,'Anemia','O+','Diana',NULL,'Prince','12 Pine Ln','Bengaluru','560001',5001),
(302,'Thalassemia','A-','Ethan','T.','Hunt','30 Peak St','Mumbai','400002',5002),
(303,'Surgery','O+','Fiona',NULL,'Gale','5 North St','Chennai','600001',5003);

INSERT INTO Donation VALUES
(401,450.00,'2025-01-01',101,201),
(402,350.50,'2025-02-01',102,202),
(403,400.00,'2024-12-20',103,201),
(404,450.00,'2025-03-01',104,202);

INSERT INTO Stored_in VALUES
(401,201),(402,202),(403,201),(404,202);

INSERT INTO Donor_contact VALUES
(101,'9876543210'),(101,'9988776655'),
(102,'9000011111');

INSERT INTO Patient_contact VALUES
(301,'9123456789'),(302,'9234567890');

INSERT INTO Blood_Bank_contact VALUES
(201,'080-123456'),(202,'022-987654');

COMMIT;
