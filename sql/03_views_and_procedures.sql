-- ============================================================
-- Gaming Library Views & Stored Procedures
-- File: 03_views_and_procedures.sql
-- ============================================================

USE LibraryDB;
GO

-- View 1: Full Gaming Book Catalog with Creators & Category
CREATE OR ALTER VIEW dbo.vw_BookCatalog
AS
SELECT
    b.BookId,
    b.Title,
    b.ISBN,
    b.PublishedYear,
    c.CategoryName,
    STRING_AGG(CAST(a.FullName AS NVARCHAR(MAX)), N', ') AS Creators,
    b.TotalCopies,
    b.AvailableCopies
FROM dbo.Books b
INNER JOIN dbo.Categories c ON b.CategoryId = c.CategoryId
LEFT JOIN dbo.BookAuthors ba ON b.BookId = ba.BookId
LEFT JOIN dbo.Authors a ON ba.AuthorId = a.AuthorId
GROUP BY
    b.BookId,
    b.Title,
    b.ISBN,
    b.PublishedYear,
    c.CategoryName,
    b.TotalCopies,
    b.AvailableCopies;
GO

-- View 2: Active & Overdue Loans
CREATE OR ALTER VIEW dbo.vw_ActiveLoans
AS
SELECT
    l.LoanId,
    m.FullName AS MemberName,
    m.Email AS MemberEmail,
    b.Title AS BookTitle,
    l.LoanDate,
    l.DueDate,
    CASE
        WHEN l.DueDate < CAST(GETDATE() AS DATE) THEN DATEDIFF(DAY, l.DueDate, CAST(GETDATE() AS DATE))
        ELSE 0
    END AS OverdueDays
FROM dbo.Loans l
INNER JOIN dbo.Members m ON l.MemberId = m.MemberId
INNER JOIN dbo.Books b ON l.BookId = b.BookId
WHERE l.ReturnedDate IS NULL;
GO

-- View 3: Franchise & Game Series Summary (e.g., Last of Us, Red Dead, God of War)
CREATE OR ALTER VIEW dbo.vw_FranchiseSummary
AS
SELECT
    CASE
        WHEN b.Title LIKE N'%Last of Us%' THEN N'The Last of Us'
        WHEN b.Title LIKE N'%Red Dead%' THEN N'Red Dead Redemption'
        WHEN b.Title LIKE N'%God of War%' THEN N'God of War'
        WHEN b.Title LIKE N'%Ghost of Tsushima%' THEN N'Ghost of Tsushima'
        ELSE N'General Gaming / Industry'
    END AS FranchiseName,
    COUNT(b.BookId) AS TotalTitles,
    SUM(b.TotalCopies) AS TotalCopies,
    SUM(b.AvailableCopies) AS AvailableCopies
FROM dbo.Books b
GROUP BY
    CASE
        WHEN b.Title LIKE N'%Last of Us%' THEN N'The Last of Us'
        WHEN b.Title LIKE N'%Red Dead%' THEN N'Red Dead Redemption'
        WHEN b.Title LIKE N'%God of War%' THEN N'God of War'
        WHEN b.Title LIKE N'%Ghost of Tsushima%' THEN N'Ghost of Tsushima'
        ELSE N'General Gaming / Industry'
    END;
GO

-- Stored Procedure 1: Borrow a Book (with Transaction & Validation)
CREATE OR ALTER PROCEDURE dbo.usp_BorrowBook
    @BookId INT,
    @MemberId INT,
    @LoanDays INT = 14
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Members WHERE MemberId = @MemberId AND IsActive = 1)
        BEGIN
            ;THROW 50001, 'Member does not exist or is inactive.', 1;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Books WHERE BookId = @BookId AND AvailableCopies > 0)
        BEGIN
            ;THROW 50002, 'No available copies for this book.', 1;
        END

        INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate)
        VALUES (@BookId, @MemberId, CAST(GETDATE() AS DATE), DATEADD(DAY, @LoanDays, CAST(GETDATE() AS DATE)));

        UPDATE dbo.Books
        SET AvailableCopies = AvailableCopies - 1
        WHERE BookId = @BookId;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END
        ;THROW;
    END CATCH
END;
GO

-- Stored Procedure 2: Return a Book & Auto-Calculate Late Fine
CREATE OR ALTER PROCEDURE dbo.usp_ReturnBook
    @LoanId INT,
    @DailyFineRate DECIMAL(10,2) = 5.00
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BookId INT;
    DECLARE @DueDate DATE;
    DECLARE @ReturnedDate DATE;
    DECLARE @Today DATE = CAST(GETDATE() AS DATE);
    DECLARE @LateDays INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT
            @BookId = BookId,
            @DueDate = DueDate,
            @ReturnedDate = ReturnedDate
        FROM dbo.Loans
        WHERE LoanId = @LoanId;

        IF @BookId IS NULL
        BEGIN
            ;THROW 50003, 'Loan record not found.', 1;
        END

        IF @ReturnedDate IS NOT NULL
        BEGIN
            ;THROW 50004, 'This book has already been returned.', 1;
        END

        UPDATE dbo.Loans
        SET ReturnedDate = @Today
        WHERE LoanId = @LoanId;

        UPDATE dbo.Books
        SET AvailableCopies = AvailableCopies + 1
        WHERE BookId = @BookId;

        IF @Today > @DueDate
        BEGIN
            SET @LateDays = DATEDIFF(DAY, @DueDate, @Today);
            INSERT INTO dbo.Fines (LoanId, Amount, IsPaid, IssuedDate)
            VALUES (@LoanId, @LateDays * @DailyFineRate, 0, @Today);
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END
        ;THROW;
    END CATCH
END;
GO
