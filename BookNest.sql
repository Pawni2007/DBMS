drop DATABASE BookNest;
CREATE DATABASE BookNest;
USE BookNest;

CREATE TABLE Member (
    Member_ID INT PRIMARY KEY,
    Member_Name VARCHAR(100) NOT NULL,
    Roll_Number VARCHAR(20) UNIQUE,
    Department VARCHAR(80),
    Contact_Number VARCHAR(15),
    Email VARCHAR(120) UNIQUE,
    Member_Type VARCHAR(20) NOT NULL
);

CREATE TABLE Publisher (
    Publisher_ID INT PRIMARY KEY,
    Publisher_Name VARCHAR(120) NOT NULL,
    Contact_Number VARCHAR(15),
    Email VARCHAR(120),
    Address VARCHAR(255)
);

CREATE TABLE Book (
    Book_ID INT PRIMARY KEY,
    Title VARCHAR(200) NOT NULL,
    ISBN VARCHAR(20) UNIQUE NOT NULL,
    Edition VARCHAR(30),
    Publication_Year INT,
    Category VARCHAR(60),
    Publisher_ID INT,
    FOREIGN KEY (Publisher_ID)
        REFERENCES Publisher(Publisher_ID)
);

CREATE TABLE Author (
    Author_ID INT PRIMARY KEY,
    Author_Name VARCHAR(100) NOT NULL,
    Biography TEXT
);

CREATE TABLE Book_Copy (
    Copy_ID INT PRIMARY KEY,
    Book_ID INT,
    Accession_Number VARCHAR(20) UNIQUE,
    Shelf_Location VARCHAR(50),
    Copy_Status VARCHAR(20),
    Purchase_Date DATE,
    FOREIGN KEY (Book_ID)
        REFERENCES Book(Book_ID)
);

CREATE TABLE Book_Author (
    Book_ID INT,
    Author_ID INT,
    Contribution_Role VARCHAR(50),
    PRIMARY KEY (Book_ID, Author_ID),
    FOREIGN KEY (Book_ID)
        REFERENCES Book(Book_ID),
    FOREIGN KEY (Author_ID)
        REFERENCES Author(Author_ID)
);

CREATE TABLE Loan (
    Loan_ID INT PRIMARY KEY,
    Member_ID INT,
    Copy_ID INT,
    Issue_Date DATE,
    Due_Date DATE,
    Return_Date DATE,
    Loan_Status VARCHAR(20),
    FOREIGN KEY (Member_ID)
        REFERENCES Member(Member_ID),
    FOREIGN KEY (Copy_ID)
        REFERENCES Book_Copy(Copy_ID)
);

CREATE TABLE Reservation (
    Reservation_ID INT PRIMARY KEY,
    Member_ID INT,
    Book_ID INT,
    Reservation_Date DATE,
    Reservation_Status VARCHAR(20),
    FOREIGN KEY (Member_ID)
        REFERENCES Member(Member_ID),
    FOREIGN KEY (Book_ID)
        REFERENCES Book(Book_ID)
);

CREATE TABLE Fine (
    Fine_ID INT PRIMARY KEY,
    Loan_ID INT UNIQUE,
    Fine_Amount DECIMAL(10,2),
    Fine_Date DATE,
    Payment_Status VARCHAR(20),
    FOREIGN KEY (Loan_ID)
        REFERENCES Loan(Loan_ID)
);

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Fine_ID INT,
    Payment_Date DATE,
    Amount DECIMAL(10,2),
    Payment_Method VARCHAR(30),
    Transaction_Reference VARCHAR(50) UNIQUE,
    FOREIGN KEY (Fine_ID)
        REFERENCES Fine(Fine_ID)
);

-- Insert members
INSERT INTO Member VALUES
(1, 'Aarav Sharma', 'STU001', 'CSE',
 '9876500001', 'aarav@example.com', 'Student'),

(2, 'Meera Singh', 'STU002', 'AI&ML',
 '9876500002', 'meera@example.com', 'Student');

-- Insert publishers
INSERT INTO Publisher VALUES
(10, 'TechPress', '0114000000',
 'info@techpress.example', 'New Delhi'),

(11, 'LearnHouse', '0224000000',
 'contact@learnhouse.example', 'Mumbai');

-- Insert books
INSERT INTO Book VALUES
(100, 'Database Systems', '9780000000101',
 '4th', 2022, 'Database', 10),

(101, 'Python Fundamentals', '9780000000102',
 '2nd', 2023, 'Programming', 11);

-- Insert authors
INSERT INTO Author VALUES
(20, 'R. Elmasri', 'Database systems author'),

(21, 'A. Silberschatz', 'Computer science author'),

(22, 'N. Patel', 'Programming educator');

-- Insert physical copies
INSERT INTO Book_Copy VALUES
(1000, 100, 'ACC-1000', 'A-01',
 'Issued', '2025-01-10'),

(1001, 100, 'ACC-1001', 'A-01',
 'Available', '2025-01-10'),

(1002, 101, 'ACC-1002', 'B-03',
 'Available', '2025-02-15');

-- Insert book-author relationships
INSERT INTO Book_Author VALUES
(100, 20, 'Co-author'),
(100, 21, 'Co-author'),
(101, 22, 'Author');

-- Insert loan records
INSERT INTO Loan VALUES
(5000, 1, 1001, '2026-10-01',
 '2026-10-14', '2026-10-18', 'Returned'),

(5001, 2, 1000, '2026-11-01',
 '2026-11-14', NULL, 'Issued');

-- Insert reservations
INSERT INTO Reservation VALUES
(6000, 2, 101, '2026-11-05', 'Active'),

(6001, 1, 100, '2026-11-06', 'Fulfilled');

-- Insert fine
INSERT INTO Fine VALUES
(7000, 5000, 40.00, '2026-10-18', 'Partially Paid');

-- Insert payment
INSERT INTO Payment VALUES
(8000, 7000, '2026-10-19', 20.00,
 'UPI', 'TXN-BOOKNEST-8000');

Display all members
SELECT * FROM Member;

Display all books
SELECT * FROM Book;

Search for a particular book
SELECT * FROM Book
WHERE Title = 'Database Systems';

Display available books
SELECT * FROM Book_Copy
WHERE Copy_Status = 'Available';

Find books published after 2022
SELECT * FROM Book
WHERE Publication_Year > 2022;

Update member information
UPDATE Member
SET Department = 'Computer Science'
WHERE Member_ID = 1;

Delete a reservation
DELETE FROM Reservation
WHERE Reservation_ID = 6001;

Display member borrowing history
SELECT
    Member.Member_Name,
    Book.Title,
    Loan.Issue_Date,
    Loan.Due_Date,
    Loan.Loan_Status

FROM Loan

JOIN Member
ON Loan.Member_ID = Member.Member_ID

JOIN Book_Copy
ON Loan.Copy_ID = Book_Copy.Copy_ID

JOIN Book
ON Book_Copy.Book_ID = Book.Book_ID;

Display fines and payments
SELECT
    Fine.Fine_ID,
    Fine.Fine_Amount,
    Payment.Amount,
    Payment.Payment_Method

FROM Fine

LEFT JOIN Payment
ON Fine.Fine_ID = Payment.Fine_ID;

Display reservations with member names
ELECT
    Member.Member_Name,
    Book.Title,
    Reservation.Reservation_Date,
    Reservation.Reservation_Status

FROM Reservation

JOIN Member
ON Reservation.Member_ID = Member.Member_ID

JOIN Book
ON Reservation.Book_ID = Book.Book_ID;

Check overdue books
SELECT *
FROM Loan
WHERE Due_Date < CURDATE()
AND Return_Date IS NULL;

Stored procedure – Issue a book
DELIMITER //

CREATE PROCEDURE IssueBook(
    IN p_loan_id INT,
    IN p_member_id INT,
    IN p_copy_id INT
)
BEGIN

    INSERT INTO Loan
    VALUES (
        p_loan_id,
        p_member_id,
        p_copy_id,
        CURDATE(),
        DATE_ADD(CURDATE(), INTERVAL 14 DAY),
        NULL,
        'Issued'
    );

    UPDATE Book_Copy
    SET Copy_Status = 'Issued'
    WHERE Copy_ID = p_copy_id;

END //

DELIMITER ;

CALL IssueBook(5010, 1, 1002);

Trigger – Validate payment
DELIMITER //

CREATE TRIGGER CheckPayment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN

    IF NEW.Amount <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid payment amount';

    END IF;

END //

DELIMITER ;

-- Final verification commands
-- Show all tables
SHOW TABLES;

-- Check table structure
DESCRIBE Member;
DESCRIBE Book;
DESCRIBE Loan;

-- Display all records
SELECT * FROM Member;
SELECT * FROM Book;
SELECT * FROM Loan;
SELECT * FROM Fine;
SELECT * FROM Payment;

Count total books
SELECT COUNT(*) AS Total_Books
FROM Book;

Count total members
SELECT COUNT(*) AS Total_Members
FROM Member;

Count available copies
SELECT COUNT(*) AS Available_Copies
FROM Book_Copy
WHERE Copy_Status = 'Available';
