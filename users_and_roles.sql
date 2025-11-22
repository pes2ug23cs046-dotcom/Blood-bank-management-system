USE BloodBankSystem;

-- DEFAULT USERS FOR THE PROJECT

-- Admin user (full access)
CREATE USER IF NOT EXISTS 'bb_admin'@'localhost'
IDENTIFIED BY 'Admin@123';

GRANT ALL PRIVILEGES ON BloodBankSystem.* 
TO 'bb_admin'@'localhost';

-- Staff user (CRUD + execute procedures)
CREATE USER IF NOT EXISTS 'bb_staff'@'localhost'
IDENTIFIED BY 'Staff@123';

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE 
ON BloodBankSystem.* TO 'bb_staff'@'localhost';

-- Viewer user (only SELECT)
CREATE USER IF NOT EXISTS 'bb_viewer'@'localhost'
IDENTIFIED BY 'Viewer@123';

GRANT SELECT ON BloodBankSystem.* 
TO 'bb_viewer'@'localhost';

-- OPTIONAL: RESTRICT USERS FROM CREATING DBs
REVOKE CREATE, DROP ON *.* FROM 'bb_staff'@'localhost';
REVOKE CREATE, DROP ON *.* FROM 'bb_viewer'@'localhost';

FLUSH PRIVILEGES;
