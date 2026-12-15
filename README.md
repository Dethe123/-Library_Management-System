
# 📚 Library Management System (SQL Server)

## 📌 Project Overview

The Library Management System is a database project developed using Microsoft SQL Server. It is designed to manage books, library members, issued books, returns, and fines efficiently.

This project demonstrates SQL concepts such as database creation, table relationships, primary keys, foreign keys, stored procedures, triggers, views, and user-defined functions.

## 🎯 Project Objectives

- Manage library book records.
- Store and manage member information.
- Issue books to active members.
- Track book availability.
- Calculate overdue fines.
- Identify overdue books.
- Manage book returns.

## 🛠️ Tools & Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL
- Stored Procedures
- Triggers
- Views
- User-Defined Functions

## 🗄️ Database Name

```sql
CREATE DATABASE Library_Management;
USE Library_Management;
```

## 📊 Database Tables

The project contains four main tables:

### 1. Books
Stores information about library books.

| Column | Description |
|---|---|
| book_id | Primary Key |
| title | Book title |
| author | Author name |
| category | Book category |
| price | Book price |
| total_copies | Total available stock |
| available_copies | Currently available copies |

### 2. Members
Stores library member details.

| Column | Description |
|---|---|
| member_id | Primary Key |
| full_name | Member name |
| email | Unique email address |
| phone | Contact number |
| join_date | Membership date |
| status | Active or Inactive |

### 3. Issued_Books
Stores book issue and return details.

| Column | Description |
|---|---|
| issue_id | Primary Key |
| member_id | Foreign Key |
| book_id | Foreign Key |
| issue_date | Book issue date |
| due_date | Expected return date |
| return_date | Actual return date |

### 4. Fines
Stores fine payment information.

| Column | Description |
|---|---|
| fine_id | Primary Key |
| issue_id | Foreign Key |
| fine_amount | Fine amount |
| paid | Payment status |

## 🔑 SQL Concepts Implemented

### 1. Database Creation
Created the Library_Management database using SQL Server.

### 2. Table Creation
Created four relational tables using CREATE TABLE statements.

### 3. Primary Key & Foreign Key
Implemented primary keys and foreign keys to establish relationships between tables.

### 4. Stored Procedure – IssueBooks

Created a stored procedure to issue books.

Features:
- Checks whether the member exists.
- Verifies that the member is active.
- Checks book availability.
- Inserts a new book issue record.
- Updates available book copies.
- Sets the due date to 14 days after the issue date.

**Example:**

```sql
EXEC IssueBooks
    @member_id = 1,
    @book_id = 5;
```

### 5. Triggers

Created two triggers:

**trg_after_issue**
- Automatically decreases available book copies when a book is issued.

**trg_after_return**
- Automatically increases available book copies when a book is returned.

### 6. View – Overdue_Books_View

Created a view to display overdue books.

It provides:
- Member name
- Phone number
- Book title
- Issue date
- Due date
- Number of overdue days

**Example:**

```sql
SELECT *
FROM Overdue_Books_View
ORDER BY days_overdue DESC;
```

### 7. User-Defined Function – CalculateFine

Created a scalar function to calculate library fines based on delayed return days.

**Fine Calculation Rules:**

| Days Late | Fine |
|---|---|
| 0 or less | ₹0 |
| 1–7 days | ₹5 per day |
| More than 7 days | ₹5 per day for first 7 days and ₹10 per additional day |

**Example:**

```sql
SELECT dbo.CalculateFine(
    '2026-01-10',
    '2026-01-22'
) AS Fine;
```

## 📂 Project Structure

```text
Library_Management_System/
│
├── README.md
│
└── Library_Management.sql
```

## 🚀 How to Run the Project

1. Install Microsoft SQL Server.
2. Open SQL Server Management Studio (SSMS).
3. Connect to your SQL Server instance.
4. Open a new query window.
5. Copy the SQL project code.
6. Execute the database and table creation statements.
7. Insert the sample records.
8. Create the stored procedure, triggers, view, and function.
9. Execute SELECT queries to verify the results.

## 💡 Key Learning Outcomes

- Understanding relational database concepts.
- Writing SQL queries.
- Managing data using INSERT, UPDATE, and SELECT.
- Implementing primary and foreign key relationships.
- Creating stored procedures and triggers.
- Creating views for data reporting.
- Developing user-defined functions.
- Applying business logic using SQL Server.

## 👨‍💻 Author

**Sagar Dethe**

**Project Name:** Library Management System  
**Database:** Microsoft SQL Server  
**Technology:** SQL

---

⭐ If you find this project useful, feel free to explore the SQL queries and database structure.
