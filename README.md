# Gaming Library Database (`LibraryDB`)

![SQL Server](https://img.shields.io/badge/SQL%20Server-2025-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)
![T-SQL](https://img.shields.io/badge/Language-T--SQL-0078D4?style=for-the-badge)
![SSMS](https://img.shields.io/badge/Tool-SSMS-FFB900?style=for-the-badge&logo=windows&logoColor=black)
![3NF](https://img.shields.io/badge/Design-3NF%20Normalized-2EA44F?style=for-the-badge)

A normalized relational database project built with **SQL Server 2025 (T-SQL)** for managing a video game-themed library of official artbooks, lore companions, graphic novels, and game development books (including franchises like *The Last of Us*, *Red Dead Redemption*, *God of War*, and *Ghost of Tsushima*).

---

## Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    Categories ||--o{ Books : "classifies"
    Authors ||--o{ BookAuthors : "writes"
    Books ||--o{ BookAuthors : "has"
    Books ||--o{ Loans : "borrowed_in"
    Members ||--o{ Loans : "makes"
    Loans ||--o| Fines : "may_incur"

    Categories {
        int CategoryId PK
        nvarchar CategoryName
        nvarchar Description
    }
    Authors {
        int AuthorId PK
        nvarchar FullName
        nvarchar Country
        int BirthYear
    }
    Books {
        int BookId PK
        nvarchar Title
        varchar ISBN
        int PublishedYear
        int CategoryId FK
        int TotalCopies
        int AvailableCopies
    }
    BookAuthors {
        int BookId PK,FK
        int AuthorId PK,FK
    }
    Members {
        int MemberId PK
        nvarchar FullName
        nvarchar Email
        varchar Phone
        date JoinedDate
        bit IsActive
    }
    Loans {
        int LoanId PK
        int BookId FK
        int MemberId FK
        date LoanDate
        date DueDate
        date ReturnedDate
    }
    Fines {
        int FineId PK
        int LoanId FK
        decimal Amount
        bit IsPaid
        date IssuedDate
        date PaidDate
    }
```

---

## Key Features

| Component | Objects | Description |
| :--- | :--- | :--- |
| **Core Tables (3NF)** | `Authors`, `Categories`, `Books`, `BookAuthors`, `Members`, `Loans`, `Fines` | Normalized schema with primary/foreign keys, unique constraints, and `CHECK` validations. |
| **Views** | `dbo.vw_BookCatalog`, `dbo.vw_ActiveLoans`, `dbo.vw_FranchiseSummary` | Aggregated catalog listings, overdue tracking, and franchise-level breakdowns. |
| **Stored Procedures** | `dbo.usp_BorrowBook`, `dbo.usp_ReturnBook` | Transactional (`TRY/CATCH`) borrow and return workflows with automatic late fine calculation. |
| **Performance Indexes** | `IX_Books_*`, `IX_Loans_*` | Non-clustered and filtered indexes for fast searches and active loan lookups. |

---

## Project Structure

```text
LibraryDB/
├── sql/
│   ├── 01_schema.sql                # Database, tables, constraints, and indexes
│   ├── 02_seed.sql                  # Gaming artbooks, lore, comics & sample data
│   ├── 03_views_and_procedures.sql  # Views and transactional stored procedures
│   └── 04_queries.sql               # Reporting and franchise search queries
├── .gitignore
└── README.md
```

---

## How to Run

1. Open **SQL Server Management Studio (SSMS)** and connect to your SQL Server instance (`localhost`).
2. Execute the scripts inside `sql/` in numerical order:
   1. `sql/01_schema.sql`
   2. `sql/02_seed.sql`
   3. `sql/03_views_and_procedures.sql`
   4. `sql/04_queries.sql`
