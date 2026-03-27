-- =============================================
-- 과제: 온라인 서점 DB 설계 및 쿼리 작성
-- =============================================

-- 1. 테이블 생성 (DDL) [25점]

CREATE TABLE books (
    id     INT         PRIMARY KEY AUTO_INCREMENT,
    title  VARCHAR(100) NOT NULL,
    author VARCHAR(50)  NOT NULL,
    price  INT          NOT NULL,
    stock  INT          NOT NULL
);

CREATE TABLE orders (
    id            INT         PRIMARY KEY AUTO_INCREMENT,
    book_id       INT         NOT NULL,
    customer_name VARCHAR(50) NOT NULL,
    quantity      INT         NOT NULL,
    order_date    DATE        NOT NULL,
    FOREIGN KEY (book_id) REFERENCES books(id)
);

-- =============================================
-- 2. 데이터 삽입 [15점]

INSERT INTO books (title, author, price, stock) VALUES
    ('클린 코드',          '로버트 마틴',   22000, 30),
    ('자바의 정석',        '남궁성',        18000, 50),
    ('SQL 첫걸음',         '아사이 아츠시', 16000, 40),
    ('운영체제',           '공룡책 저자',   12000, 20),
    ('HTTP 완벽 가이드',   '데이비드 고울리',9000,  15);

INSERT INTO orders (book_id, customer_name, quantity, order_date) VALUES
    (1, '김철수', 2, '2024-01-05'),
    (2, '이영희', 1, '2024-01-10'),
    (3, '박민준', 3, '2024-01-15'),
    (1, '최수진', 1, '2024-02-01'),
    (2, '정다은', 2, '2024-02-10'),
    (3, '한지훈', 1, '2024-02-20');

-- =============================================
-- 3. 쿼리 작성

-- [문제 3 - 20점]
-- 가격이 15000원 이상인 도서를 가격 내림차순으로 조회
SELECT id, title, author, price, stock
FROM books
WHERE price >= 15000
ORDER BY price DESC;

-- [문제 4 - 20점]
-- 각 도서별 총 주문 수량 조회 (JOIN + GROUP BY)
SELECT b.id, b.title, b.author, SUM(o.quantity) AS total_quantity
FROM books b
JOIN orders o ON b.id = o.book_id
GROUP BY b.id, b.title, b.author;

-- [문제 5 - 20점]
-- 주문이 없는 도서 목록 조회 (LEFT JOIN + IS NULL)
SELECT b.id, b.title, b.author, b.price, b.stock
FROM books b
LEFT JOIN orders o ON b.id = o.book_id
WHERE o.id IS NULL;
