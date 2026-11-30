DROP DATABASE IF EXISTS library;
CREATE DATABASE library;
USE library;

-- 1. AUTHOR Table
CREATE TABLE author (
    author_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(80) NOT NULL,
    photo_image VARCHAR(80),
    PRIMARY KEY (author_id)
);

-- 2. PUBLISHER Table
CREATE TABLE publisher (
    publisher_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(80) NOT NULL,
    PRIMARY KEY (publisher_id)
);

-- 3. CATEGORY Table
CREATE TABLE category (
    category_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    PRIMARY KEY (category_id)
);

-- 4. BOOK Table
CREATE TABLE book (
    book_id INT NOT NULL AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    publish_year INT DEFAULT 2024,
    author_id INT NOT NULL,
    publisher_id INT NOT NULL DEFAULT 1,
    category_id INT NOT NULL DEFAULT 1,
    cover_image VARCHAR(80),
    PRIMARY KEY (book_id),
    FOREIGN KEY (author_id) REFERENCES author(author_id)
        ON DELETE CASCADE,
    FOREIGN KEY (publisher_id) REFERENCES publisher(publisher_id),
    FOREIGN KEY (category_id) REFERENCES category(category_id)
);

-- 5. MEMBER Table
CREATE TABLE member (
    member_id INT NOT NULL AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL,
    PRIMARY KEY (member_id)
);

-- 6. LOAN Table
CREATE TABLE loan (
    loan_id INT NOT NULL AUTO_INCREMENT,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    return_date DATE,
    PRIMARY KEY (loan_id),
    FOREIGN KEY (book_id) REFERENCES book(book_id)
        ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member(member_id)
);

-- 7. REVIEW Table (Lab 5 New Table)
-- A member gives a book a rating from 1 to 5.
-- Foreign keys: book_id references book(book_id) ON DELETE CASCADE, member_id references member(member_id).
-- Constraints: rating must be between 1 and 5 (CHECK), and a member can review a book only once (UNIQUE (book_id, member_id)).
CREATE TABLE review (
    review_id INT NOT NULL AUTO_INCREMENT,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    rating INT NOT NULL,
    review_date DATE NOT NULL,
    PRIMARY KEY (review_id),
    FOREIGN KEY (book_id) REFERENCES book(book_id)
        ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES member(member_id),
    CONSTRAINT chk_review_rating CHECK (rating >= 1 AND rating <= 5),
    CONSTRAINT uq_book_member_review UNIQUE (book_id, member_id)
);

-- BONUS VIEW: book_details
-- The join of BOOK, AUTHOR, PUBLISHER and CATEGORY from the catalogue page of Lab 4.
-- Used in F2.1 and F2.3 instead of repeating the joins.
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
