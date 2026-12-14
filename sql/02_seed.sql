-- ============================================================
-- Gaming Library Sample Data (Artbooks, Lore, Comics & Game Dev)
-- File: 02_seed.sql
-- ============================================================

USE LibraryDB;
GO

-- 1. Categories
INSERT INTO dbo.Categories (CategoryName, Description) VALUES
(N'Game Artbooks', N'Official concept art, character design, and environment artbooks'),
(N'Video Game Lore & Guides', N'Story backgrounds, worldbuilding, and collector companions'),
(N'Graphic Novels & Comics', N'Canonical comic series and graphic tie-ins'),
(N'Game Design & Dev', N'Game development stories, design craft, and industry books'),
(N'Gaming History', N'Evolution of studios, consoles, and interactive media');
GO

-- 2. Authors / Creators
INSERT INTO dbo.Authors (FullName, Country, BirthYear) VALUES
(N'Naughty Dog', N'United States', 1984),
(N'Rockstar Games', N'United States', 1998),
(N'Neil Druckmann', N'Israel', 1978),
(N'Faith Erin Hicks', N'Canada', 1978),
(N'Jason Schreier', N'United States', 1987),
(N'Santa Monica Studio', N'United States', 1999),
(N'Sucker Punch Productions', N'United States', 1997);
GO

-- 3. Books / Artbooks / Comics
INSERT INTO dbo.Books (Title, ISBN, PublishedYear, CategoryId, TotalCopies, AvailableCopies) VALUES
(N'The Art of The Last of Us', '978-1616551644', 2013, 1, 5, 4),
(N'The Art of The Last of Us Part II', '978-1506713762', 2020, 1, 4, 3),
(N'The Art of Red Dead Redemption 2', '978-1984826527', 2019, 1, 4, 3),
(N'The Last of Us: American Dreams', '978-1595829567', 2013, 3, 3, 3),
(N'Blood, Sweat, and Pixels', '978-0062651235', 2017, 4, 5, 5),
(N'The Art of God of War (2018)', '978-1506705491', 2018, 1, 3, 2),
(N'The Art of Ghost of Tsushima', '978-1506717258', 2020, 1, 3, 3);
GO

-- 4. BookAuthors
INSERT INTO dbo.BookAuthors (BookId, AuthorId) VALUES
(1, 1), -- The Art of The Last of Us -> Naughty Dog
(2, 1), -- The Art of The Last of Us Part II -> Naughty Dog
(2, 3), -- The Art of The Last of Us Part II -> Neil Druckmann
(3, 2), -- The Art of Red Dead Redemption 2 -> Rockstar Games
(4, 3), -- American Dreams -> Neil Druckmann
(4, 4), -- American Dreams -> Faith Erin Hicks
(5, 5), -- Blood, Sweat, and Pixels -> Jason Schreier
(6, 6), -- The Art of God of War -> Santa Monica Studio
(7, 7); -- The Art of Ghost of Tsushima -> Sucker Punch Productions
GO

-- 5. Members
INSERT INTO dbo.Members (FullName, Email, Phone, JoinedDate, IsActive) VALUES
(N'Arman Rahimi', 'arman.rahimi@example.com', '+98-912-111-2233', '2026-01-15', 1),
(N'Dorsa Kiani', 'dorsa.kiani@example.com', '+98-912-444-5566', '2026-02-10', 1),
(N'Kian Moradi', 'kian.moradi@example.com', '+98-935-777-8899', '2026-03-05', 1),
(N'Tara Azizi', 'tara.azizi@example.com', '+98-919-000-1122', '2026-05-20', 0);
GO

-- 6. Loans
INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate, ReturnedDate) VALUES
(1, 1, '2026-12-01', '2026-12-15', NULL),         -- Active loan: The Art of The Last of Us
(2, 2, '2026-11-20', '2026-12-04', NULL),         -- Overdue active loan: Part II Artbook
(3, 3, '2026-12-05', '2026-12-19', NULL),         -- Active loan: RDR2 Artbook
(6, 1, '2026-12-03', '2026-12-17', NULL),         -- Active loan: God of War Artbook
(5, 2, '2026-10-10', '2026-10-24', '2026-10-29'); -- Returned late
GO

-- 7. Fines
INSERT INTO dbo.Fines (LoanId, Amount, IsPaid, IssuedDate, PaidDate) VALUES
(5, 25.00, 1, '2026-10-29', '2026-11-01'),
(2, 50.00, 0, '2026-12-05', NULL);
GO
