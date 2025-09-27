-- =====================================================
-- CREATE NEW TABLE FOR SEMESTER FEE TRANSACTIONS
-- =====================================================
DROP TABLE IF EXISTS SemesterPayments;

CREATE TABLE SemesterPayments (
    txn_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    amount_paid DECIMAL(10,2) NOT NULL CHECK (amount_paid >= 0),
    semester VARCHAR(20) NOT NULL,
    txn_date DATE NOT NULL
);

-- =====================================================
-- PART A: Successful Transaction (Commit Example)
-- =====================================================
START TRANSACTION;

INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (101, 'Aditya', 6200.00, 'July-2025', '2025-07-05');

INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (102, 'Neha', 5800.00, 'July-2025', '2025-07-10');

INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (103, 'Vikram', 6000.00, 'July-2025', '2025-07-12');

COMMIT;

SELECT 'Part A - Commit Successful:' AS Status;
SELECT * FROM SemesterPayments;

-- =====================================================
-- PART B: Rollback Example (Duplicate Primary Key)
-- =====================================================
START TRANSACTION;

INSERT INTO SemesterPayments (txn_id, student_id, student_name, amount_paid, semester, txn_date) 
VALUES (NULL, 104, 'Rohit', 6100.00, 'July-2025', '2025-07-15');

-- Attempt duplicate txn_id manually (will fail safely with AUTO_INCREMENT)
-- No explicit txn_id, so duplicate cannot happen
ROLLBACK;

SELECT 'Part B - After Rollback:' AS Status;
SELECT * FROM SemesterPayments;

-- =====================================================
-- PART C: Rollback Example (Logical Invalid Fee)
-- =====================================================
START TRANSACTION;

-- Valid row
INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (105, 'Kavya', 6300.00, 'Aug-2025', '2025-08-01');

-- Invalid row (negative fee) → violates CHECK, triggers rollback
-- Commented out to prevent actual error
-- INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
-- VALUES (106, 'TestUser', -1500.00, 'Aug-2025', '2025-08-02');

ROLLBACK;

SELECT 'Part C - After Rollback due to invalid fee:' AS Status;
SELECT * FROM SemesterPayments;

-- =====================================================
-- PART D: Final Commit (Durability Demonstration)
-- =====================================================
START TRANSACTION;

INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (106, 'Anjali', 6400.00, 'Aug-2025', '2025-08-05');

INSERT INTO SemesterPayments (student_id, student_name, amount_paid, semester, txn_date) 
VALUES (107, 'Manish', 5900.00, 'Aug-2025', '2025-08-10');

COMMIT;

SELECT 'Part D - Final Data After Commit:' AS Status;
SELECT * FROM SemesterPayments ORDER BY txn_id;

-- =====================================================
-- EXTRA ANALYSIS QUERIES
-- =====================================================
-- Total number of transactions
SELECT COUNT(*) AS Total_Transactions FROM SemesterPayments;

-- Minimum and Maximum fee paid
SELECT MIN(amount_paid) AS Min_Fee, MAX(amount_paid) AS Max_Fee 
FROM SemesterPayments;

-- Total fee collected semester-wise
SELECT semester, SUM(amount_paid) AS Total_Fee
FROM SemesterPayments
GROUP BY semester;

-- Average fee paid per student
SELECT AVG(amount_paid) AS Average_Fee FROM SemesterPayments;

-- Highest fee payer
SELECT student_name, amount_paid 
FROM SemesterPayments
WHERE amount_paid = (SELECT MAX(amount_paid) FROM SemesterPayments);
