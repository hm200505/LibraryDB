-- ============================================================
-- Gaming Library Management System Database Schema (SQL Server 2025)
-- File: 01_schema.sql
-- ============================================================

IF DB_ID(N'LibraryDB') IS NULL
BEGIN
    CREATE DATABASE LibraryDB;
END
GO

USE LibraryDB;
GO

-- Drop tables in dependency order if re-running script
DROP TABLE IF EXISTS dbo.Fines;
DROP TABLE IF EXISTS dbo.Loans;
DROP TABLE IF EXISTS dbo.BookAuthors;
DROP TABLE IF EXISTS dbo.Books;
DROP TABLE IF EXISTS dbo.Categories;
DROP TABLE IF EXISTS dbo.Authors;
DROP TABLE IF EXISTS dbo.Members;
GO

-- 1. Authors / Creators
CREATE TABLE dbo.Authors (
    AuthorId    INT IDENTITY(1,1) NOT NULL,
    FullName    NVARCHAR(150)     NOT NULL,
    Country     NVARCHAR(80)      NULL,
    BirthYear   INT               NULL,
    CONSTRAINT PK_Authors PRIMARY KEY CLUSTERED (AuthorId),
    CONSTRAINT CK_Authors_BirthYear CHECK (BirthYear IS NULL OR (BirthYear BETWEEN 1000 AND 2026))
);
GO

-- 2. Categories (Artbooks, Lore, Graphic Novels, Game Design, etc.)
CREATE TABLE dbo.Categories (
    CategoryId   INT IDENTITY(1,1) NOT NULL,
    CategoryName NVARCHAR(100)     NOT NULL,
    Description  NVARCHAR(300)     NULL,
    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (CategoryId),
    CONSTRAINT UQ_Categories_Name UNIQUE (CategoryName)
);
GO

-- 3. Books / Artbooks / Guides
CREATE TABLE dbo.Books (
    BookId          INT IDENTITY(1,1) NOT NULL,
    Title           NVARCHAR(200)     NOT NULL,
    ISBN            VARCHAR(20)       NOT NULL,
    PublishedYear   INT               NULL,
    CategoryId      INT               NOT NULL,
    TotalCopies     INT               NOT NULL CONSTRAINT DF_Books_TotalCopies DEFAULT (1),
    AvailableCopies INT               NOT NULL CONSTRAINT DF_Books_AvailableCopies DEFAULT (1),
    CreatedAt       DATETIME2(0)      NOT NULL CONSTRAINT DF_Books_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Books PRIMARY KEY CLUSTERED (BookId),
    CONSTRAINT UQ_Books_ISBN UNIQUE (ISBN),
    CONSTRAINT FK_Books_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(CategoryId),
    CONSTRAINT CK_Books_Copies CHECK (TotalCopies >= 0 AND AvailableCopies >= 0 AND AvailableCopies <= TotalCopies),
    CONSTRAINT CK_Books_PublishedYear CHECK (PublishedYear IS NULL OR (PublishedYear BETWEEN 1450 AND 2026))
);
GO

-- 4. BookAuthors (Many-to-Many relationship between Books and Authors/Creators)
CREATE TABLE dbo.BookAuthors (
    BookId   INT NOT NULL,
    AuthorId INT NOT NULL,
    CONSTRAINT PK_BookAuthors PRIMARY KEY CLUSTERED (BookId, AuthorId),
    CONSTRAINT FK_BookAuthors_Books FOREIGN KEY (BookId) REFERENCES dbo.Books(BookId) ON DELETE CASCADE,
    CONSTRAINT FK_BookAuthors_Authors FOREIGN KEY (AuthorId) REFERENCES dbo.Authors(AuthorId) ON DELETE CASCADE
);
GO

-- 5. Members
CREATE TABLE dbo.Members (
    MemberId    INT IDENTITY(1,1) NOT NULL,
    FullName    NVARCHAR(150)     NOT NULL,
    Email       NVARCHAR(150)     NOT NULL,
    Phone       VARCHAR(25)       NULL,
    JoinedDate  DATE              NOT NULL CONSTRAINT DF_Members_JoinedDate DEFAULT (CAST(GETDATE() AS DATE)),
    IsActive    BIT               NOT NULL CONSTRAINT DF_Members_IsActive DEFAULT (1),
    CONSTRAINT PK_Members PRIMARY KEY CLUSTERED (MemberId),
    CONSTRAINT UQ_Members_Email UNIQUE (Email)
);
GO

-- 6. Loans
CREATE TABLE dbo.Loans (
    LoanId       INT IDENTITY(1,1) NOT NULL,
    BookId       INT               NOT NULL,
    MemberId     INT               NOT NULL,
    LoanDate     DATE              NOT NULL CONSTRAINT DF_Loans_LoanDate DEFAULT (CAST(GETDATE() AS DATE)),
    DueDate      DATE              NOT NULL,
    ReturnedDate DATE              NULL,
    CONSTRAINT PK_Loans PRIMARY KEY CLUSTERED (LoanId),
    CONSTRAINT FK_Loans_Books FOREIGN KEY (BookId) REFERENCES dbo.Books(BookId),
    CONSTRAINT FK_Loans_Members FOREIGN KEY (MemberId) REFERENCES dbo.Members(MemberId),
    CONSTRAINT CK_Loans_Dates CHECK (DueDate >= LoanDate AND (ReturnedDate IS NULL OR ReturnedDate >= LoanDate))
);
GO

-- 7. Fines
CREATE TABLE dbo.Fines (
    FineId     INT IDENTITY(1,1) NOT NULL,
    LoanId     INT               NOT NULL,
    Amount     DECIMAL(10,2)     NOT NULL,
    IsPaid     BIT               NOT NULL CONSTRAINT DF_Fines_IsPaid DEFAULT (0),
    IssuedDate DATE              NOT NULL CONSTRAINT DF_Fines_IssuedDate DEFAULT (CAST(GETDATE() AS DATE)),
    PaidDate   DATE              NULL,
    CONSTRAINT PK_Fines PRIMARY KEY CLUSTERED (FineId),
    CONSTRAINT UQ_Fines_LoanId UNIQUE (LoanId),
    CONSTRAINT FK_Fines_Loans FOREIGN KEY (LoanId) REFERENCES dbo.Loans(LoanId) ON DELETE CASCADE,
    CONSTRAINT CK_Fines_Amount CHECK (Amount > 0)
);
GO

-- Helpful Indexes for Performance
CREATE NONCLUSTERED INDEX IX_Books_CategoryId ON dbo.Books(CategoryId);
CREATE NONCLUSTERED INDEX IX_Books_Title ON dbo.Books(Title);
CREATE NONCLUSTERED INDEX IX_Loans_MemberId ON dbo.Loans(MemberId);
CREATE NONCLUSTERED INDEX IX_Loans_BookId ON dbo.Loans(BookId);
CREATE NONCLUSTERED INDEX IX_Loans_ReturnedDate ON dbo.Loans(ReturnedDate) WHERE ReturnedDate IS NULL;
GO
