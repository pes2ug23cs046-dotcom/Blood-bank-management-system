USE BloodBankSystem;

-- 1) NESTED QUERY
SELECT d.Donor_Id, d.Fname, d.Lname, d.Blood_Group, d.City
FROM Donor d
WHERE EXISTS (
    SELECT 1 FROM Patient p
    WHERE p.City = d.City
      AND p.Blood_Group = d.Blood_Group
)
ORDER BY d.City, d.Fname;

-- 2) JOIN QUERY
SELECT dn.Donation_Id,
       dn.Units_Donated,
       dn.Date,
       d.Fname AS Donor_FirstName,
       d.Lname AS Donor_LastName,
       b.Fname AS Bank_Name,
       b.City AS Bank_City
FROM Donation dn
JOIN Donor d ON d.Donor_Id = dn.Donor_Id
JOIN Blood_Bank b ON b.Blood_bank_Id = dn.Blood_bank_Id
ORDER BY dn.Date DESC;

-- 3) AGGREGATE QUERY 1
SELECT d.Blood_Group,
       ROUND(SUM(dn.Units_Donated),2) AS Total_Units
FROM Donation dn
JOIN Donor d ON d.Donor_Id = dn.Donor_Id
GROUP BY d.Blood_Group
ORDER BY d.Blood_Group;

-- 4) AGGREGATE QUERY 2
SELECT b.Fname AS Bank_Name,
       ROUND(SUM(dn.Units_Donated),2) AS Total_Units
FROM Donation dn
JOIN Blood_Bank b ON b.Blood_bank_Id = dn.Blood_bank_Id
GROUP BY b.Fname
ORDER BY Total_Units DESC;

-- 5) FUNCTION TEST: NextDonationDate
SELECT Donor_Id, Fname, Last_donation_date,
       NextDonationDate(Last_donation_date) AS Next_Eligible_Date
FROM Donor;

-- 6) FUNCTION TEST: IsCompatible
SELECT 'O+' AS Donor, 'A+' AS Patient,
       IsCompatible('O+','A+') AS Compatible;

-- 7) PROCEDURE TEST: RequestBlood
CALL RequestBlood(301);

-- 8) PROCEDURE TEST: GetDonorDetails
CALL GetDonorDetails(101);

-- 9) TRIGGER TEST 1: Prevent Frequent Donation
INSERT INTO Donation (Donation_Id, Units_Donated, Date, Donor_Id, Blood_bank_Id)
VALUES (999, 450, '2025-09-15', 101, 201);

-- 10) TRIGGER TEST 2
INSERT INTO Donation (Donation_Id, Units_Donated, Date, Donor_Id, Blood_bank_Id)
VALUES (1000, 450, '2026-02-01', 101, 201);

SELECT * FROM Stored_in WHERE Donation_Id = 1000;
SELECT Last_donation_date FROM Donor WHERE Donor_Id = 101;
