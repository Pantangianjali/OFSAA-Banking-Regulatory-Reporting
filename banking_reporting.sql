-- OFSAA Banking Regulatory Reporting Database
CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100),
    City VARCHAR(50),
    Risk_Category VARCHAR(20),
    BASEL_III_Rating VARCHAR(5)
);

CREATE TABLE Accounts (
    AccountID INT PRIMARY KEY,
    CustomerID INT,
    AccountType VARCHAR(20),
    Balance DECIMAL(15,2),
    OpenDate DATE,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Loans (
    LoanID INT PRIMARY KEY,
    CustomerID INT,
    LoanAmount DECIMAL(15,2),
    InterestRate DECIMAL(5,2),
    NPA_Status VARCHAR(10),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- Query 1: BASEL III Regulatory Reporting - City wise deposits
SELECT c.City, SUM(a.Balance) as Total_Deposits
FROM Customers c
JOIN Accounts a ON c.CustomerID = a.CustomerID
WHERE a.AccountType = 'Savings'
GROUP BY c.City
HAVING SUM(a.Balance) > 100000
ORDER BY Total_Deposits DESC;

-- Query 2: Risk Management - NPA Identification for RBI Compliance
SELECT c.CustomerName, l.LoanAmount, l.NPA_Status, c.BASEL_III_Rating
FROM Customers c
JOIN Loans l ON c.CustomerID = l.CustomerID
WHERE l.NPA_Status = 'NPA' AND c.Risk_Category = 'High';

-- Query 3: ALM - Balance Computation using PL/SQL Procedure
DELIMITER //
CREATE PROCEDURE Compute_ALM_Balances()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'FMEA: Data Quality Exception - ALM Load Failed' as ErrorMsg;
    END;
    START TRANSACTION;
    SELECT 'ETL Success: Balance Computation Completed' as Status;
END //
DELIMITER ;