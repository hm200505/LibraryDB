-- ============================================================
-- Gaming Library Sample Queries
-- File: 04_queries.sql
-- ============================================================

USE LibraryDB;
GO

-- 1. View full gaming catalog with creators & categories
SELECT * FROM dbo.vw_BookCatalog
ORDER BY Title;
GO

-- 2. View franchise breakdown (The Last of Us, Red Dead Redemption, etc.)
SELECT * FROM dbo.vw_FranchiseSummary
ORDER BY TotalCopies DESC, FranchiseName ASC;
GO

-- 3. View all active and overdue loans
SELECT * FROM dbo.vw_ActiveLoans
ORDER BY OverdueDays DESC, DueDate ASC;
GO

-- 4. Search titles by game or creator keyword (e.g., Last of Us, Red Dead, Naughty Dog)
SELECT * FROM dbo.vw_BookCatalog
WHERE Title LIKE N'%Last of Us%'
   OR Title LIKE N'%Red Dead%'
   OR Creators LIKE N'%Naughty Dog%';
GO

-- 5. Unpaid fines report
SELECT
    f.FineId,
    m.FullName AS MemberName,
    b.Title AS BookTitle,
    f.Amount,
    f.IssuedDate
FROM dbo.Fines f
INNER JOIN dbo.Loans l ON f.LoanId = l.LoanId
INNER JOIN dbo.Members m ON l.MemberId = m.MemberId
INNER JOIN dbo.Books b ON l.BookId = b.BookId
WHERE f.IsPaid = 0;
GO

-- 6. Example: Borrow a book and return a book using Stored Procedures
-- EXEC dbo.usp_BorrowBook @BookId = 4, @MemberId = 1, @LoanDays = 14;
-- EXEC dbo.usp_ReturnBook @LoanId = 1;
