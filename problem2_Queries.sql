USE library;

-- ============================================================================
-- F2.1 Above the average (scalar subquery)
-- The books that cost more than the average price of the library, most expensive first.
-- Show the title, the price and the average price of the library in each row.
-- Bonus: uses the view book_details created in problem2_DDL.sql.
-- ============================================================================
-- F2.1
SELECT 
    b.title,
    b.price,
    (SELECT ROUND(AVG(price), 2) FROM book) AS avg_library_price
FROM book_details b
WHERE b.price > (SELECT AVG(price) FROM book)
ORDER BY b.price DESC;


-- ============================================================================
-- F2.2 Never borrowed (NOT EXISTS)
-- (a) The books that were never borrowed, with NOT EXISTS.
-- (b) The members who never borrowed a book, also with NOT EXISTS.
-- Check that you get the same rows as with LEFT JOIN in Lab 4.
-- ============================================================================
-- F2.2
-- (a) The books that were never borrowed (NOT EXISTS)
SELECT 
    b.book_id,
    b.title,
    b.price,
    b.publish_year
FROM book b
WHERE NOT EXISTS (
    SELECT 1 
    FROM loan l 
    WHERE l.book_id = b.book_id
)
ORDER BY b.book_id ASC;

-- F2.2
-- (b) The members who never borrowed a book (NOT EXISTS)
SELECT 
    m.member_id,
    m.name,
    m.email,
    m.join_date
FROM member m
WHERE NOT EXISTS (
    SELECT 1 
    FROM loan l 
    WHERE l.member_id = m.member_id
)
ORDER BY m.member_id ASC;


-- ============================================================================
-- F2.3 Best of the category (correlated subquery)
-- (a) For each category, its most expensive book (category name, title and price).
-- (b) The books that cost more than the average price of their own category.
-- Bonus: uses the view book_details created in problem2_DDL.sql.
-- ============================================================================
-- F2.3
-- (a) Most expensive book for each category (correlated subquery)
SELECT 
    b1.category_name,
    b1.title,
    b1.price
FROM book_details b1
WHERE b1.price = (
    SELECT MAX(b2.price)
    FROM book b2
    WHERE b2.category_id = b1.category_id
)
ORDER BY b1.category_name ASC;

-- F2.3
-- (b) Books that cost more than the average price of their own category (correlated subquery)
SELECT 
    b1.book_id,
    b1.title,
    b1.category_name,
    b1.price,
    (SELECT ROUND(AVG(b2.price), 2) FROM book b2 WHERE b2.category_id = b1.category_id) AS category_avg_price
FROM book_details b1
WHERE b1.price > (
    SELECT AVG(b2.price)
    FROM book b2
    WHERE b2.category_id = b1.category_id
)
ORDER BY b1.category_name ASC, b1.price DESC;


-- ============================================================================
-- F2.4 Active members (derived table, EXISTS)
-- (a) The average number of loans per member (the members with 0 loans count too)
--     and the members who have more loans than this average.
-- (b) The authors who have at least one book that was borrowed.
-- ============================================================================
-- F2.4
-- (a) Average number of loans per member & members with more loans than average (derived table)
SELECT 
    ml.member_id,
    ml.name,
    ml.loan_count,
    ROUND(avg_t.avg_loans, 2) AS avg_loans_per_member
FROM (
    SELECT m.member_id, m.name, COUNT(l.loan_id) AS loan_count
    FROM member m
    LEFT JOIN loan l ON m.member_id = l.member_id
    GROUP BY m.member_id, m.name
) AS ml
CROSS JOIN (
    SELECT AVG(loan_count) AS avg_loans
    FROM (
        SELECT COUNT(l.loan_id) AS loan_count
        FROM member m
        LEFT JOIN loan l ON m.member_id = l.member_id
        GROUP BY m.member_id
    ) AS t
) AS avg_t
WHERE ml.loan_count > avg_t.avg_loans
ORDER BY ml.loan_count DESC, ml.member_id ASC;

-- F2.4
-- (b) Authors who have at least one book that was borrowed (EXISTS)
SELECT 
    a.author_id,
    a.name,
    a.country
FROM author a
WHERE EXISTS (
    SELECT 1 
    FROM book b
    JOIN loan l ON b.book_id = l.book_id
    WHERE b.author_id = a.author_id
)
ORDER BY a.author_id ASC;


-- ============================================================================
-- F2.5 Reviews (LEFT JOIN, CASE, COALESCE, HAVING)
-- (a) Every book with its number of reviews and its average rating (0 if it has
--     no review), and a label: 'Excellent' if the average is 4.5 or more,
--     'Good' if it is 3.5 or more, 'Fair' otherwise, and 'No review' if the book
--     has no review.
-- (b) The books whose average rating is higher than the average of all the ratings.
-- ============================================================================
-- F2.5
-- (a) Books with reviews count, average rating (COALESCE to 0), and status label (CASE, LEFT JOIN)
SELECT 
    b.book_id,
    b.title,
    COUNT(r.review_id) AS review_count,
    COALESCE(ROUND(AVG(r.rating), 2), 0) AS avg_rating,
    CASE 
        WHEN COUNT(r.review_id) = 0 THEN 'No review'
        WHEN AVG(r.rating) >= 4.5 THEN 'Excellent'
        WHEN AVG(r.rating) >= 3.5 THEN 'Good'
        ELSE 'Fair'
    END AS rating_label
FROM book b
LEFT JOIN review r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title
ORDER BY b.book_id ASC;

-- F2.5
-- (b) Books whose average rating is higher than the average of all ratings (HAVING)
SELECT 
    b.book_id,
    b.title,
    ROUND(AVG(r.rating), 2) AS book_avg_rating,
    (SELECT ROUND(AVG(rating), 2) FROM review) AS overall_avg_rating
FROM book b
JOIN review r ON b.book_id = r.book_id
GROUP BY b.book_id, b.title
HAVING AVG(r.rating) > (SELECT AVG(rating) FROM review)
ORDER BY book_avg_rating DESC, b.book_id ASC;


-- ============================================================================
-- F2.6 Countries and people (UNION, INTERSECT, EXCEPT)
-- (a) The countries of the authors and of the publishers, each country once.
-- (b) The countries that have both an author and a publisher.
-- (c) The countries that have an author but no publisher.
-- (d) One list with the names of the authors and of the members, with a column
--     type ('Author' or 'Member'), sorted by name.
-- ============================================================================
-- F2.6
-- (a) The countries of authors and publishers, each country once (UNION)
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country ASC;

-- F2.6
-- (b) The countries that have both an author and a publisher (INTERSECT)
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country ASC;

-- F2.6
-- (c) The countries that have an author but no publisher (EXCEPT)
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country ASC;

-- F2.6
-- (d) Combined list of authors and members with column person_type, sorted by name (UNION ALL)
SELECT name, 'Author' AS person_type FROM author
UNION ALL
SELECT name, 'Member' AS person_type FROM member
ORDER BY name ASC;
