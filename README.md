# Gaming Library Database (`LibraryDB`)

A normalized relational database project built with **SQL Server 2025 (T-SQL)** for managing a video game-themed library of official artbooks, lore companions, graphic novels, and game development books (including franchises like *The Last of Us*, *Red Dead Redemption*, *God of War*, and *Ghost of Tsushima*).

## Features

- **Normalized Schema (3NF):** 7 core tables (`Authors`, `Categories`, `Books`, `BookAuthors`, `Members`, `Loans`, `Fines`) with primary keys, foreign keys, unique constraints, and `CHECK` validations.
- **Many-to-Many Creator Support:** Supports works with multiple creators or studios via `BookAuthors`.
- **Views:**
  - `dbo.vw_BookCatalog` — Lists titles with aggregated creators, categories, and copy availability.
  - `dbo.vw_ActiveLoans` — Tracks currently borrowed items and calculates overdue days.
  - `dbo.vw_FranchiseSummary` — Groups titles and copy counts by gaming franchise.
- **Stored Procedures (with Transaction Handling):**
  - `dbo.usp_BorrowBook` — Validates member status and stock, records the loan, and decrements `AvailableCopies`.
  - `dbo.usp_ReturnBook` — Marks a loan as returned, increments `AvailableCopies`, and automatically issues a fine if overdue.
- **Performance Indexes:** Filtered and non-clustered indexes on foreign keys, titles, and active loans.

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

## How to Run

1. Open **SQL Server Management Studio (SSMS)** and connect to your SQL Server instance (`localhost`).
2. Execute the scripts in `sql/` in numerical order:
   1. `sql/01_schema.sql`
   2. `sql/02_seed.sql`
   3. `sql/03_views_and_procedures.sql`
   4. `sql/04_queries.sql`

## Tech Stack

- **Database Engine:** Microsoft SQL Server 2025
- **Management Tool:** SQL Server Management Studio (SSMS)
- **Language:** T-SQL
