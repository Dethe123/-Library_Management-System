
create database library_Management;
use library_Management;

create table Books(
 book_id INT Primary key,         
 title VARCHAR(100) Not null,
 author VARCHAR(60) Not null,
 category VARCHAR(40) Not null,
 price DECIMAL(8,2),
 total_copies INT Not null, 
 available_copies INT Not null);

 create table Members(
  member_id INT Primary key, 
  full_name VARCHAR(60) Not null,
  email VARCHAR(80) Unique not null,
  phone VARCHAR(15) Not null,
  join_date DATE ,         
  status VARCHAR(10)
  );

  create table Issued_Books(
  issue_id INT Primary key identity(1,1),    
  member_id INT ,
  book_id INT ,
  issue_date DATE Not null,
  due_date DATE  Not null,                       
  return_date  DATE ,
  FOREIGN KEY (member_id) REFERENCES Members(member_id),
  FOREIGN KEY (book_id) REFERENCES Books(book_id));



  create table Fines(
    fine_id INT Primary key, 
    issue_id INt ,
    fine_amount DECIMAL(8,2),
    paid VARCHAR(3) ,
    Foreign key (issue_id) REFERENCES Issued_Books(issue_id)
    );

 INSERT INTO Books 
(book_id, title, author, category, price, total_copies, available_copies)
VALUES
(1, 'Atomic Habits', 'James Clear', 'Self Help', 450.00, 10, 8),
(2, 'The Power of Habit', 'Charles Duhigg', 'Self Help', 399.00, 8, 5),
(3, 'Rich Dad Poor Dad', 'Robert Kiyosaki', 'Finance', 350.00, 12, 9),
(4, 'Think and Grow Rich', 'Napoleon Hill', 'Motivation', 299.00, 10, 7),
(5, 'The Alchemist', 'Paulo Coelho', 'Fiction', 250.00, 15, 12),
(6, 'Wings of Fire', 'A.P.J. Abdul Kalam', 'Biography', 320.00, 10, 6),
(7, 'Ikigai', 'Hector Garcia', 'Self Help', 280.00, 8, 4),
(8, 'The Psychology of Money', 'Morgan Housel', 'Finance', 499.00, 12, 10);


INSERT INTO Members
(member_id, full_name, email, phone, status)
VALUES
(1, 'Rahul Sharma', 'rahul@gmail.com', '9876543210', 'Active'),
(2, 'Priya Patil', 'priya@gmail.com', '9876543211', 'Active'),
(3, 'Amit Kumar', 'amit@gmail.com', '9876543212', 'Active'),
(4, 'Sneha Deshmukh', 'sneha@gmail.com', '9876543213', 'Inactive'),
(5, 'Rohit Verma', 'rohit@gmail.com', '9876543214', 'Active'),
(6, 'Neha Joshi', 'neha@gmail.com', '9876543215', 'Active');

INSERT INTO Issued_Books
(issue_id, member_id, book_id, issue_date, due_date, return_date)
VALUES
(1, 1, 1, '2026-10-01', '2026-10-15', '2026-10-12'),
(2, 2, 3, '2026-10-02', '2026-10-16', NULL),
(3, 3, 5, '2026-10-03', '2026-10-17', '2026-10-14'),
(4, 4, 2, '2026-10-04', '2026-10-18', NULL),
(5, 5, 4, '2026-10-05', '2026-10-19', '2026-10-15'),
(6, 6, 6, '2026-10-06', '2026-10-20', NULL);

INSERT INTO Fines
(fine_id, issue_id, fine_amount, paid)
VALUES
(1, 1, 0.00, 'No'),
(2, 2, 50.00, 'No'),
(3, 3, 0.00, 'No');

select * from Books ;
select * from Members ;
select * from Issued_Books ;
select * from  Fines;

--store procedure--

create procedure Issuebooks
 @member_id INT,
 @book_id INT
 as
 begin
     IF NOT EXISTS (
     SELECT 1
     FROM Members
     WHERE member_id = @member_id
      AND status = 'Active'
    ) 
        SELECT 'Member not found or inactive' AS Message;

  Else if NOT EXISTS (
        SELECT 1
        FROM Books
        WHERE book_id = @book_id
        AND available_copies > 0
    ) 
        SELECT 'Book not available' AS Message;

   ELSE

        INSERT INTO Issued_Books
        (member_id, book_id, issue_date, due_date, return_date)
        VALUES
        (@member_id,  @book_id, GETDATE(),
 DATEADD(DAY, 14, GETDATE()), NULL);

          UPDATE Books
        SET available_copies = available_copies - 1
        WHERE book_id =@book_id;

        SELECT 'Book issued successfully' AS Message;
         end;


       EXEC IssueBooks
    @member_id = 1,
    @book_id  = 5;


--trigger

CREATE TRIGGER trg_after_issue
ON Issued_Books
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Books
    SET available_copies = available_copies - 1
    WHERE book_id IN (
        SELECT book_id
        FROM INSERTED
    );
END;




CREATE TRIGGER trg_after_return
ON Issued_Books
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Books
    SET available_copies = available_copies + 1
    WHERE book_id IN (
        SELECT I.book_id
        FROM INSERTED I
        INNER JOIN DELETED D
            ON I.issue_id = D.issue_id
        WHERE D.return_date IS NULL
          AND I.return_date IS NOT NULL
    );
END;


--view--

CREATE VIEW Overdue_Books_View
AS
SELECT
    m.full_name AS member_name,
    m.phone,
    b.title AS book_title,
    ib.issue_date,
    ib.due_date,
    DATEDIFF(DAY, ib.due_date, CAST(GETDATE() AS DATE)) AS days_overdue
FROM Members m
INNER JOIN Issued_Books ib
    ON m.member_id = ib.member_id
INNER JOIN Books b
    ON ib.book_id = b.book_id
WHERE
    ib.return_date IS NULL
    AND ib.due_date < CAST(GETDATE() AS DATE);

    SELECT *
FROM Overdue_Books_View
ORDER BY days_overdue DESC;

SELECT *
FROM Overdue_Books_View
WHERE days_overdue > 7
ORDER BY days_overdue DESC;


--user define function--

CREATE FUNCTION CalculateFine
(
    @p_due_date DATE,
    @p_return_date DATE
)
RETURNS DECIMAL(8,2)
AS
BEGIN
    DECLARE @days_late INT;
    DECLARE @fine DECIMAL(8,2);

    SET @days_late = DATEDIFF(DAY, @p_due_date, @p_return_date);

    IF @days_late <= 0
        SET @fine = 0;

    ELSE IF @days_late <= 7
        SET @fine = @days_late * 5;

    ELSE
        SET @fine = (7 * 5) + ((@days_late - 7) * 10);

    RETURN @fine;
END;

SELECT dbo.CalculateFine('2026-01-10', '2026-01-08') AS Fine;

SELECT dbo.CalculateFine('2026-01-10', '2026-01-14') AS Fine;

SELECT dbo.CalculateFine('2026-01-10', '2026-01-22') AS Fine;