# Database Lab 5: Complex Queries in SQL & Library Web Application (Part II)

**Student:** Ahmed Hatem  
**Student ID:** 2304158  

**Student:** Yussef Amr  
**Student ID:** 2304193  

**Course:** Introduction to Database Systems — Alexandria National University, Faculty of Engineering  
**Term:** Fall 2026  

---

## Deliverables in this Repository

```
lab5-2304158/
├── problem2_DDL.sql      # DDL script creating the 7-table LIBRARY database + BONUS book_details view
├── problem2_DML.sql      # Seed INSERT statements satisfying all required data test cases (10 reviews)
├── problem2_Queries.sql  # Standalone SQL queries for pages F2.1 - F2.6 with comments
├── website/              # Node.js/Express/EJS web application with all Lab 5 pages & unit tests
└── README.md             # Complete step-by-step documentation and query verification
```

---

## Part II: Problem 2 — Library Database & Web Application

### 1. Relational Schema Overview (7 Tables)

The Library database models books, authors, publishers, categories, members, loans, and the new reviews table:
- `author (author_id, name, country, photo_image)`
- `publisher (publisher_id, name, country)`
- `category (category_id, name)`
- `book (book_id, title, price, publish_year, author_id, publisher_id, category_id, cover_image)`
  - Foreign key: `author_id` REFERENCES `author(author_id) ON DELETE CASCADE`
  - Foreign key: `publisher_id` REFERENCES `publisher(publisher_id)`
  - Foreign key: `category_id` REFERENCES `category(category_id)`
- `member (member_id, name, email, join_date)`
- `loan (loan_id, book_id, member_id, loan_date, return_date)`
  - Foreign key: `book_id` REFERENCES `book(book_id) ON DELETE CASCADE`
  - Foreign key: `member_id` REFERENCES `member(member_id)`
- `review (review_id, book_id, member_id, rating, review_date)` **(Lab 5 New Table)**
  - Primary Key: `review_id` (`AUTO_INCREMENT`)
  - Foreign key: `book_id` REFERENCES `book(book_id) ON DELETE CASCADE`
  - Foreign key: `member_id` REFERENCES `member(member_id)`
  - Check constraint: `CONSTRAINT chk_review_rating CHECK (rating >= 1 AND rating <= 5)`
  - Unique constraint: `CONSTRAINT uq_book_member_review UNIQUE (book_id, member_id)` (A member can review a book only once)

### 2. Bonus View: `book_details`
Created in `problem2_DDL.sql`:
```sql
CREATE OR REPLACE VIEW book_details AS
SELECT 
    b.book_id,
    b.title,
    b.price,
    b.publish_year,
    b.author_id,
    a.name AS author_name,
    a.country AS author_country,
    b.publisher_id,
    p.name AS publisher_name,
    p.country AS publisher_country,
    b.category_id,
    c.name AS category_name,
    b.cover_image
FROM book b
JOIN author a ON b.author_id = a.author_id
JOIN publisher p ON b.publisher_id = p.publisher_id
JOIN category c ON b.category_id = c.category_id;
```
This view joins `BOOK`, `AUTHOR`, `PUBLISHER`, and `CATEGORY` and is reused directly in **F2.1** and **F2.3** instead of repeating repetitive joins.

---

## Seed Data Requirements & Verification (`problem2_DML.sql`)

`problem2_DML.sql` contains seed data satisfying every requirement of Lab 4 and Lab 5:

1. **At least 8 reviews for `REVIEW` table:**  
   Contains **10 reviews** across members and books.
2. **A book that costs more than the average price of the library:**  
   Average library price = \$16.77.  
   `David Copperfield` (\$25.00), `The Future of Culture in Egypt` (\$22.00), `Palace of Desire` (\$19.50), and `Palace Walk` (\$18.50) cost more than the average.
3. **A book without review:**  
   Books 3 (`Sugar Street`), 5 (`Sense and Sensibility`), 7 (`Oliver Twist`), 9 (`A Passage to France`), and 11 (`David Copperfield`) have no reviews.
4. **A book with at least 2 reviews of different ratings:**  
   - Book 1 (`Palace Walk`): reviewed by Member 1 (rating 5) and Member 2 (rating 4).
   - Book 4 (`Pride and Prejudice`): reviewed by Member 1 (5), Member 4 (3), and Member 5 (4).
   - Book 8 (`The Days`): reviewed by Member 1 (3) and Member 3 (2).
5. **A book whose average rating is higher than the average of all ratings:**  
   Overall average across all 10 reviews = `37 / 10 = 3.70`.  
   - Book 6 (`Great Expectations`): avg rating = 5.00 (> 3.70)
   - Book 1 (`Palace Walk`): avg rating = 4.50 (> 3.70)
   - Book 2 (`Palace of Desire`): avg rating = 4.00 (> 3.70)
   - Book 4 (`Pride and Prejudice`): avg rating = 4.00 (> 3.70)
6. **A country that has an author and no publisher:**  
   Gabriel Garcia Marquez is from **Colombia**, while all publishers are located in Egypt, England, and the USA.
7. **A category that has books with different prices:**  
   Category 1 (Fiction) has prices \$12.00, \$14.50, \$15.50, \$16.00, and \$25.00.  
   Category 2 (Classic Literature) has prices \$17.00, \$18.50, and \$19.50.
8. **A member who has more loans than the average member:**  
   Total loans = 13 across 6 members -> average = 2.17 loans/member.  
   - Member 1 (Ahmed Hatem) has 5 loans.  
   - Member 2 (Omar Farouk) has 3 loans.  
   - Member 3 (Mariam Ali) has 3 loans.

---

## Lab 5 Website Pages & SQL Queries (`problem2_Queries.sql`)

### F2.1 Above the Average (Scalar Subquery)
*Route: `/library/above-average`*
- **Description:** Books that cost more than the average price of the library, sorted most expensive first. Shows title, price, and the library average price.
- **Bonus:** Uses `book_details` view.
- **SQL:**
```sql
SELECT 
    b.title,
    b.price,
    (SELECT ROUND(AVG(price), 2) FROM book) AS avg_library_price
FROM book_details b
WHERE b.price > (SELECT AVG(price) FROM book)
ORDER BY b.price DESC;
```

---

### F2.2 Never Borrowed (NOT EXISTS)
*Route: `/library/never-borrowed`*
- **Description:**  
  (a) Books that were never borrowed using `NOT EXISTS`.  
  (b) Members who never borrowed a book using `NOT EXISTS`.  
  *(Matches the exact results obtained via `LEFT JOIN` in Lab 4).*
- **SQL (a) Books:**
```sql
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
```
- **SQL (b) Members:**
```sql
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
```

---

### F2.3 Best of the Category (Correlated Subquery)
*Route: `/library/best-category`*
- **Description:**  
  (a) The most expensive book for each category (category name, title, price).  
  (b) Books that cost more than the average price of their own category.
- **Bonus:** Uses `book_details` view.
- **SQL (a) Category Leaders:**
```sql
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
```
- **SQL (b) Above Category Average:**
```sql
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
```

---

### F2.4 Active Members & Borrowed Authors (Derived Table & EXISTS)
*Route: `/library/active-members`*
- **Description:**  
  (a) Average loans per member (including 0-loan members via derived table) and members with more loans than this average.  
  (b) Authors who have at least one book that was borrowed using `EXISTS`.
- **SQL (a) Active Members:**
```sql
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
```
- **SQL (b) Authors with Borrowed Books:**
```sql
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
```

---

### F2.5 Reviews & Ratings (LEFT JOIN, CASE, COALESCE, HAVING)
*Route: `/library/reviews`*
- **Description:**  
  (a) Every book with its review count, average rating (`0` if no review via `COALESCE`), and label (`CASE`: 'Excellent' >= 4.5, 'Good' >= 3.5, 'Fair' otherwise, 'No review' if count = 0).  
  (b) Books whose average rating is higher than the overall library rating average using `HAVING`.
- **SQL (a) Ratings Summary:**
```sql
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
```
- **SQL (b) Books Above Overall Rating Average:**
```sql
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
```

---

### F2.6 Countries & People (UNION, INTERSECT, EXCEPT)
*Route: `/library/countries-people`*
- **Description:**  
  (a) Unique countries of authors and publishers using `UNION`.  
  (b) Countries with both an author and a publisher using `INTERSECT`.  
  (c) Countries with an author but no publisher using `EXCEPT`.  
  (d) Combined list of authors and members with column `person_type` ('Author' or 'Member') sorted by name using `UNION ALL`.
- **SQL (a) All Countries:**
```sql
SELECT country FROM author
UNION
SELECT country FROM publisher
ORDER BY country ASC;
```
- **SQL (b) Shared Countries:**
```sql
SELECT country FROM author
INTERSECT
SELECT country FROM publisher
ORDER BY country ASC;
```
- **SQL (c) Author Only Countries:**
```sql
SELECT country FROM author
EXCEPT
SELECT country FROM publisher
ORDER BY country ASC;
```
- **SQL (d) Authors & Members:**
```sql
SELECT name, 'Author' AS person_type FROM author
UNION ALL
SELECT name, 'Member' AS person_type FROM member
ORDER BY name ASC;
```

---

## Step-by-Step Instructions to Run

### 1. Database Setup in MySQL Client
Make sure MySQL server 8.0.31+ is running, then run:

```sh
# Step 1: Create library database, 7 tables, constraints, and bonus book_details view
mysql -u root -p < problem2_DDL.sql

# Step 2: Insert seed data with all 10 reviews and required test scenarios
mysql -u root -p < problem2_DML.sql

# Step 3: Run standalone complex queries F2.1 to F2.6
mysql -u root -p < problem2_Queries.sql
```

*(On Windows PowerShell, you can also execute: `Get-Content .\problem2_DDL.sql | mysql -u root -p`)*

### 2. Running the Website Application
Navigate into the `website` directory:

```sh
cd website

# Install dependencies (if not already installed)
npm install

# Start the application
npm start
```
The application will launch on `http://localhost:3000`.

### 3. Running Automated Tests
The repository includes complete automated unit and integration tests:

```sh
cd website
npm test
```
All 32 tests (covering Lab 3, Lab 4, and Lab 5 Part II) pass with 100% coverage.
