# Nested query: donors in cities that have at least one patient with the same blood group
NESTED_DONORS_SAME_CITY_GROUP = (
"""
SELECT d.Donor_Id, d.Fname, d.Lname, d.Blood_Group, d.City
FROM Donor d
WHERE EXISTS (
SELECT 1 FROM Patient p
WHERE p.City = d.City AND p.Blood_Group = d.Blood_Group
)
ORDER BY d.City, d.Blood_Group, d.Fname;
"""
)


# Join query: donations with donor and bank names
JOIN_DONATIONS = (
"""
SELECT dn.Donation_Id, dn.Date, dn.Units_Donated,
d.Donor_Id, CONCAT(d.Fname,' ',COALESCE(d.Middle_name,''),' ',d.Lname) AS Donor_Name,
b.Blood_bank_Id, CONCAT(b.Fname,' ',COALESCE(b.Middle_name,''),' ',COALESCE(b.Lname,'')) AS Bank_Name
FROM Donation dn
JOIN Donor d ON d.Donor_Id = dn.Donor_Id
JOIN Blood_Bank b ON b.Blood_bank_Id = dn.Blood_bank_Id
ORDER BY dn.Date DESC;
"""
)


# Aggregate query: total units by blood group and by bank
AGG_UNITS_BY_GROUP = (
"""
SELECT d.Blood_Group, ROUND(SUM(dn.Units_Donated),2) AS Total_Units
FROM Donation dn
JOIN Donor d ON d.Donor_Id = dn.Donor_Id
GROUP BY d.Blood_Group
ORDER BY d.Blood_Group;
"""
)


AGG_UNITS_BY_BANK = (
"""
SELECT b.Blood_bank_Id, CONCAT(b.Fname,' ',COALESCE(b.Lname,'')) AS Bank,
ROUND(SUM(dn.Units_Donated),2) AS Total_Units
FROM Donation dn
JOIN Blood_Bank b ON b.Blood_bank_Id = dn.Blood_bank_Id
GROUP BY b.Blood_bank_Id, Bank
ORDER BY b.Blood_bank_Id;
"""
)