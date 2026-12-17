DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management;
USE library_management;

-- 1. MEMBER
CREATE TABLE MEMBER (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone_number VARCHAR(20),
    date_of_birth DATE,
    membership_date DATE NOT NULL,
    membership_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_member_email UNIQUE (email),
    CONSTRAINT uq_member_phone UNIQUE (phone_number),
    CONSTRAINT chk_member_email CHECK (email LIKE '%_@_%'),
    CONSTRAINT chk_member_status CHECK (membership_status IN ('Active','Suspended','Expired'))
);

-- 2. AUTHOR
CREATE TABLE AUTHOR (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    author_name VARCHAR(120) NOT NULL,
    email VARCHAR(150),
    biography TEXT
);

-- 3. PUBLISHER
CREATE TABLE PUBLISHER (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(150) NOT NULL,
    contact_number VARCHAR(20),
    email VARCHAR(150),
    address VARCHAR(255)
);

-- 4. CATEGORY
CREATE TABLE CATEGORY (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT,
    CONSTRAINT uq_category_name UNIQUE (category_name)
);

-- 5. LIBRARIAN
CREATE TABLE LIBRARIAN (
    librarian_id INT AUTO_INCREMENT PRIMARY KEY,
    librarian_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone_number VARCHAR(20),
    joining_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    CONSTRAINT uq_librarian_email UNIQUE (email),
    CONSTRAINT chk_librarian_status CHECK (status IN ('Active','Inactive'))
);

-- 6. BOOK
CREATE TABLE BOOK (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) NOT NULL,
    edition VARCHAR(30),
    publication_year YEAR,
    language VARCHAR(40),
    description TEXT,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    CONSTRAINT uq_book_isbn UNIQUE (isbn),
    CONSTRAINT fk_book_publisher FOREIGN KEY (publisher_id) REFERENCES PUBLISHER(publisher_id),
    CONSTRAINT fk_book_category FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id)
);

-- 7. BOOK_AUTHORS: resolves the many-to-many BOOK-AUTHOR relationship
CREATE TABLE BOOK_AUTHORS (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    author_order INT,
    PRIMARY KEY (book_id, author_id),
    CONSTRAINT fk_ba_book FOREIGN KEY (book_id) REFERENCES BOOK(book_id),
    CONSTRAINT fk_ba_author FOREIGN KEY (author_id) REFERENCES AUTHOR(author_id),
    CONSTRAINT chk_ba_order CHECK (author_order IS NULL OR author_order >= 1)
);

-- 8. BOOK_COPY
CREATE TABLE BOOK_COPY (
    copy_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    shelf_number VARCHAR(30) NOT NULL,
    acquisition_date DATE NOT NULL,
    copy_status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT fk_copy_book FOREIGN KEY (book_id) REFERENCES BOOK(book_id),
    CONSTRAINT chk_copy_status CHECK (copy_status IN ('Available','Issued','Reserved','Lost','Damaged'))
);

-- 9. LOAN
CREATE TABLE LOAN (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    copy_id INT NOT NULL,
    librarian_id INT NOT NULL,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    -- A copy can have only one unreturned loan at a time.
    active_copy_id INT GENERATED ALWAYS AS
        (CASE WHEN return_date IS NULL THEN copy_id END) STORED,
    CONSTRAINT uq_loan_id_member UNIQUE (loan_id, member_id),
    CONSTRAINT uq_loan_one_active_per_copy UNIQUE (active_copy_id),
    CONSTRAINT fk_loan_member FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    CONSTRAINT fk_loan_copy FOREIGN KEY (copy_id) REFERENCES BOOK_COPY(copy_id),
    CONSTRAINT fk_loan_librarian FOREIGN KEY (librarian_id) REFERENCES LIBRARIAN(librarian_id),
    CONSTRAINT chk_loan_status CHECK (loan_status IN ('Active','Returned','Overdue')),
    CONSTRAINT chk_loan_due CHECK (due_date >= issue_date),
    CONSTRAINT chk_loan_return CHECK (return_date IS NULL OR return_date >= issue_date),
    CONSTRAINT chk_loan_status_return CHECK (
        (loan_status = 'Returned' AND return_date IS NOT NULL) OR
        (loan_status <> 'Returned' AND return_date IS NULL)
    )
);

-- 10. RESERVATION
CREATE TABLE RESERVATION (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    reservation_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    expiry_date DATE,
    CONSTRAINT fk_res_member FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    CONSTRAINT fk_res_book FOREIGN KEY (book_id) REFERENCES BOOK(book_id),
    CONSTRAINT chk_res_status CHECK (reservation_status IN ('Pending','Fulfilled','Cancelled','Expired')),
    CONSTRAINT chk_res_expiry CHECK (expiry_date IS NULL OR expiry_date >= reservation_date)
);

-- 11. FINE
CREATE TABLE FINE (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    member_id INT NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    reason VARCHAR(200) NOT NULL,
    fine_date DATE NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Unpaid',
    paid_date DATE,
    CONSTRAINT uq_fine_loan UNIQUE (loan_id),
    CONSTRAINT fk_fine_member FOREIGN KEY (member_id) REFERENCES MEMBER(member_id),
    CONSTRAINT fk_fine_loan_member FOREIGN KEY (loan_id, member_id) REFERENCES LOAN(loan_id, member_id),
    CONSTRAINT chk_fine_amount CHECK (amount >= 0),
    CONSTRAINT chk_fine_status CHECK (payment_status IN ('Unpaid','Paid')),
    CONSTRAINT chk_fine_paid CHECK (
        (payment_status = 'Paid' AND paid_date IS NOT NULL) OR
        (payment_status <> 'Paid' AND paid_date IS NULL)
    )
);

-- SAMPLE DATA
INSERT INTO CATEGORY (category_id, category_name, description) VALUES
(1, 'Computer Science', 'Computing, databases and software engineering'),
(2, 'Fiction', 'Novels and imaginative literature'),
(3, 'Science', 'Popular science and physics');

INSERT INTO PUBLISHER (publisher_id, publisher_name, contact_number, email, address) VALUES
(1, 'McGraw Hill Education', '011-23456701', 'contact@mcgrawhill.example.com', 'Sector 62, Noida, Uttar Pradesh'),
(2, 'Pearson Education', '011-23456702', 'contact@pearson.example.com', 'Connaught Place, New Delhi'),
(3, 'Penguin Random House', '011-23456703', 'contact@penguin.example.com', 'Gurugram, Haryana');

INSERT INTO AUTHOR (author_id, author_name, email, biography) VALUES
(1, 'Abraham Silberschatz', NULL, 'Computer scientist and database textbook author'),
(2, 'Henry F. Korth', NULL, 'Computer scientist and database textbook author'),
(3, 'S. Sudarshan', NULL, 'Professor of computer science, database systems'),
(4, 'Ramez Elmasri', NULL, 'Professor and database textbook author'),
(5, 'Shamkant B. Navathe', NULL, 'Professor and database textbook author'),
(6, 'George Orwell', NULL, 'English novelist and essayist'),
(7, 'Stephen Hawking', NULL, 'Theoretical physicist and science writer');

INSERT INTO BOOK (book_id, title, isbn, edition, publication_year, language, description, publisher_id, category_id) VALUES
(1, 'Database System Concepts', '978-0078022159', '7th', 2019, 'English', 'Introduction to database systems', 1, 1),
(2, 'Fundamentals of Database Systems', '978-0133970777', '7th', 2015, 'English', 'Database design, models and SQL', 2, 1),
(3, 'Nineteen Eighty-Four', '978-0451524935', NULL, 1961, 'English', 'Dystopian novel', 3, 2),
(4, 'A Brief History of Time', '978-0553380163', NULL, 1998, 'English', 'Cosmology for general readers', 3, 3);

INSERT INTO BOOK_AUTHORS (book_id, author_id, author_order) VALUES
(1, 1, 1), (1, 2, 2), (1, 3, 3),
(2, 4, 1), (2, 5, 2),
(3, 6, 1),
(4, 7, 1);

INSERT INTO BOOK_COPY (copy_id, book_id, shelf_number, acquisition_date, copy_status) VALUES
(1, 1, 'CS-A-01', '2024-07-10', 'Issued'),
(2, 1, 'CS-A-02', '2024-07-10', 'Available'),
(3, 2, 'CS-A-05', '2024-08-01', 'Available'),
(4, 2, 'CS-A-06', '2024-08-01', 'Available'),
(5, 3, 'FI-C-11', '2023-01-15', 'Issued'),
(6, 4, 'SC-B-03', '2022-11-20', 'Issued');

INSERT INTO MEMBER (member_id, member_name, email, phone_number, date_of_birth, membership_date, membership_status) VALUES
(1, 'Rahul Sharma', 'rahul.sharma@example.com', '9810000001', '2005-03-14', '2025-08-01', 'Active'),
(2, 'Priya Singh', 'priya.singh@example.com', '9810000002', '2004-11-02', '2025-08-03', 'Active'),
(3, 'Amandeep Kaur', 'amandeep.kaur@example.com', '9810000003', '2005-06-21', '2025-08-05', 'Active'),
(4, 'Karan Mehta', 'karan.mehta@example.com', NULL, '2004-01-30', '2026-01-10', 'Active');

INSERT INTO LIBRARIAN (librarian_id, librarian_name, email, phone_number, joining_date, status) VALUES
(1, 'Sunita Verma', 'sunita.verma@library.example.com', '9820000001', '2020-04-01', 'Active'),
(2, 'Manoj Gupta', 'manoj.gupta@library.example.com', '9820000002', '2022-09-15', 'Active');

INSERT INTO LOAN (loan_id, member_id, copy_id, librarian_id, issue_date, due_date, return_date, loan_status) VALUES
(1, 1, 1, 1, '2026-10-01', '2026-10-15', '2026-10-14', 'Returned'),
(2, 2, 3, 1, '2026-10-05', '2026-10-19', '2026-10-28', 'Returned'),
(3, 3, 5, 2, '2026-11-01', '2026-11-15', NULL, 'Overdue'),
(4, 1, 6, 2, '2026-11-10', '2026-11-24', NULL, 'Active'),
(5, 4, 1, 1, '2026-11-12', '2026-11-26', NULL, 'Active');

INSERT INTO RESERVATION (reservation_id, member_id, book_id, reservation_date, reservation_status, expiry_date) VALUES
(1, 2, 3, '2026-11-05', 'Pending', '2026-11-20'),
(2, 4, 1, '2026-11-08', 'Fulfilled', '2026-11-18'),
(3, 3, 4, '2026-11-02', 'Cancelled', '2026-11-12');

INSERT INTO FINE (fine_id, loan_id, member_id, amount, reason, fine_date, payment_status, paid_date) VALUES
(1, 2, 2, 45.00, 'Returned 9 days late (Rs. 5 per day)', '2026-10-28', 'Paid', '2026-10-29'),
(2, 3, 3, 15.00, 'Overdue by 3 days as of 18 Nov (Rs. 5 per day)', '2026-11-18', 'Unpaid', NULL);

-- QUICK VERIFICATION
SHOW TABLES;

SELECT 'MEMBER' AS table_name, COUNT(*) AS total_records FROM MEMBER
UNION ALL SELECT 'BOOK', COUNT(*) FROM BOOK
UNION ALL SELECT 'AUTHOR', COUNT(*) FROM AUTHOR
UNION ALL SELECT 'PUBLISHER', COUNT(*) FROM PUBLISHER
UNION ALL SELECT 'CATEGORY', COUNT(*) FROM CATEGORY
UNION ALL SELECT 'BOOK_COPY', COUNT(*) FROM BOOK_COPY
UNION ALL SELECT 'LIBRARIAN', COUNT(*) FROM LIBRARIAN
UNION ALL SELECT 'LOAN', COUNT(*) FROM LOAN
UNION ALL SELECT 'RESERVATION', COUNT(*) FROM RESERVATION
UNION ALL SELECT 'FINE', COUNT(*) FROM FINE
UNION ALL SELECT 'BOOK_AUTHORS', COUNT(*) FROM BOOK_AUTHORS;

-- Example JOIN: loans with member, book and librarian details
SELECT l.loan_id, m.member_name, b.title, bc.copy_id,
       lib.librarian_name, l.issue_date, l.due_date, l.return_date, l.loan_status
FROM LOAN l
JOIN MEMBER m ON l.member_id = m.member_id
JOIN BOOK_COPY bc ON l.copy_id = bc.copy_id
JOIN BOOK b ON bc.book_id = b.book_id
JOIN LIBRARIAN lib ON l.librarian_id = lib.librarian_id
ORDER BY l.loan_id;

-- Example JOIN: books and their authors
SELECT b.title, a.author_name, ba.author_order
FROM BOOK b
JOIN BOOK_AUTHORS ba ON b.book_id = ba.book_id
JOIN AUTHOR a ON ba.author_id = a.author_id
ORDER BY b.book_id, ba.author_order;

-- Fines with member details
SELECT f.fine_id, m.member_name, f.amount, f.reason, f.payment_status, f.paid_date
FROM FINE f
JOIN MEMBER m ON f.member_id = m.member_id
ORDER BY f.fine_id;

-- Reservations with member and book details
SELECT r.reservation_id, m.member_name, b.title, r.reservation_date,
       r.reservation_status, r.expiry_date
FROM RESERVATION r
JOIN MEMBER m ON r.member_id = m.member_id
JOIN BOOK b ON r.book_id = b.book_id
ORDER BY r.reservation_id;
