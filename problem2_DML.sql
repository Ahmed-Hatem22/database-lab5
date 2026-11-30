USE library;

-- ============================================================================
-- 1. Insert Authors (5 authors)
-- - Naguib Mahfouz & Taha Hussein from Egypt
-- - Jane Austen & Charles Dickens from England
-- - Gabriel Garcia Marquez from Colombia (Country with author and NO publisher)
-- ============================================================================
INSERT INTO author (author_id, name, country) VALUES
(1, 'Naguib Mahfouz', 'Egypt'),
(2, 'Jane Austen', 'England'),
(3, 'Charles Dickens', 'England'),
(4, 'Taha Hussein', 'Egypt'),
(5, 'Gabriel Garcia Marquez', 'Colombia');

-- ============================================================================
-- 2. Insert Publishers (4 publishers)
-- - Egypt: Dar El Shorouk
-- - England: Penguin Books, Oxford University Press
-- - USA: HarperCollins
-- ============================================================================
INSERT INTO publisher (publisher_id, name, country) VALUES
(1, 'Dar El Shorouk', 'Egypt'),
(2, 'Penguin Books', 'England'),
(3, 'HarperCollins', 'USA'),
(4, 'Oxford University Press', 'England');

-- ============================================================================
-- 3. Insert Categories (4 categories)
-- ============================================================================
INSERT INTO category (category_id, name) VALUES
(1, 'Fiction'),
(2, 'Classic Literature'),
(3, 'History'),
(4, 'Philosophy');

-- ============================================================================
-- 4. Insert Books (11 books)
-- - Categories with different prices: Category 1 ($12.00 to $25.00), Category 2 ($17.00 to $19.50)
-- - Library average price = $16.77
-- - Books costing more than average: Book 11 ($25.00), Book 10 ($22.00), Book 2 ($19.50), Book 1 ($18.50), Book 3 ($17.00)
-- ============================================================================
INSERT INTO book (book_id, title, price, publish_year, author_id, publisher_id, category_id) VALUES
(1, 'Palace Walk', 18.50, 1956, 1, 1, 2),
(2, 'Palace of Desire', 19.50, 1957, 1, 1, 2),
(3, 'Sugar Street', 17.00, 1957, 1, 1, 2),
(4, 'Pride and Prejudice', 14.50, 1813, 2, 2, 1),
(5, 'Sense and Sensibility', 12.00, 1811, 2, 2, 1),
(6, 'Great Expectations', 16.00, 1861, 3, 2, 1),
(7, 'Oliver Twist', 15.50, 1838, 3, 4, 1),
(8, 'The Days', 13.00, 1929, 4, 1, 3),
(9, 'A Passage to France', 11.50, 1945, 4, 1, 3),
(10, 'The Future of Culture in Egypt', 22.00, 1938, 4, 1, 4),
(11, 'David Copperfield', 25.00, 1850, 3, 3, 1);

-- ============================================================================
-- 5. Insert Members (6 members)
-- - Member 6 (Nour Mahmoud) never borrowed a book (0 loans)
-- - Average loans per member = 13 / 6 = 2.17
-- - Members with more loans than average: Member 1 (5 loans), Member 2 (3 loans), Member 3 (3 loans)
-- ============================================================================
INSERT INTO member (member_id, name, email, join_date) VALUES
(1, 'Ahmed Hatem', 'ahmed@example.com', '2023-09-01'),
(2, 'Omar Farouk', 'omar@example.com', '2023-09-15'),
(3, 'Mariam Ali', 'mariam@example.com', '2023-10-01'),
(4, 'Sara Ibrahim', 'sara@example.com', '2023-10-10'),
(5, 'Karim Mostafa', 'karim@example.com', '2023-10-20'),
(6, 'Nour Mahmoud', 'nour@example.com', '2023-11-01');

-- ============================================================================
-- 6. Insert Loans (13 loans)
-- - Active loans (return_date IS NULL): loans 3, 5, 9, 12
-- - Books never borrowed: Books 3, 5, 10, 11
-- ============================================================================
INSERT INTO loan (loan_id, book_id, member_id, loan_date, return_date) VALUES
(1, 1, 1, '2024-01-10', '2024-01-24'),
(2, 1, 2, '2024-02-01', '2024-02-15'),
(3, 1, 3, '2024-03-01', NULL),
(4, 2, 1, '2024-01-15', '2024-01-29'),
(5, 2, 4, '2024-02-10', NULL),
(6, 4, 1, '2024-01-20', '2024-02-05'),
(7, 4, 2, '2024-02-12', '2024-02-26'),
(8, 4, 3, '2024-03-05', '2024-03-20'),
(9, 4, 5, '2024-04-01', NULL),
(10, 6, 1, '2024-02-18', '2024-03-02'),
(11, 7, 2, '2024-03-01', '2024-03-15'),
(12, 8, 1, '2024-03-10', NULL),
(13, 9, 3, '2024-03-12', '2024-03-26');

-- ============================================================================
-- 7. Insert Reviews (10 reviews >= 8 required)
-- Satisfies all conditions:
-- - Books without review: Books 3, 5, 7, 9, 11
-- - Books with at least 2 reviews of different ratings:
--     * Book 1 has rating 5 and rating 4 (avg = 4.5)
--     * Book 4 has rating 5, 3, 4 (avg = 4.0)
--     * Book 8 has rating 3 and rating 2 (avg = 2.5)
-- - Overall rating average across all 10 reviews = 37 / 10 = 3.70
-- - Books whose average rating is higher than average (3.70):
--     * Book 6 (avg 5.0)
--     * Book 1 (avg 4.5)
--     * Book 2 (avg 4.0)
--     * Book 4 (avg 4.0)
-- ============================================================================
INSERT INTO review (review_id, book_id, member_id, rating, review_date) VALUES
(1, 1, 1, 5, '2024-02-01'),
(2, 1, 2, 4, '2024-02-20'),
(3, 2, 3, 4, '2024-02-15'),
(4, 4, 1, 5, '2024-02-10'),
(5, 4, 4, 3, '2024-02-25'),
(6, 4, 5, 4, '2024-04-05'),
(7, 6, 2, 5, '2024-03-05'),
(8, 8, 1, 3, '2024-03-15'),
(9, 8, 3, 2, '2024-03-25'),
(10, 10, 4, 2, '2024-03-20');
