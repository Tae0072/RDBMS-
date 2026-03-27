# 온라인 서점 DB 설계 및 쿼리 작성

## 테이블 구조

### books
| 컬럼   | 타입         | 제약조건            |
|--------|--------------|---------------------|
| id     | INT          | PK, AUTO_INCREMENT  |
| title  | VARCHAR(100) | NOT NULL            |
| author | VARCHAR(50)  | NOT NULL            |
| price  | INT          | NOT NULL            |
| stock  | INT          | NOT NULL            |

### orders
| 컬럼          | 타입        | 제약조건            |
|---------------|-------------|---------------------|
| id            | INT         | PK, AUTO_INCREMENT  |
| book_id       | INT         | FK → books(id)      |
| customer_name | VARCHAR(50) | NOT NULL            |
| quantity      | INT         | NOT NULL            |
| order_date    | DATE        | NOT NULL            |

## 문제 및 쿼리

### 문제 1 — CREATE TABLE (25점)
`books`, `orders` 테이블을 PK, FK, 적절한 데이터 타입으로 생성

### 문제 2 — INSERT (15점)
- books 5권, orders 6건 더미 데이터 삽입

### 문제 3 — SELECT + WHERE + ORDER BY (20점)
가격이 15,000원 이상인 도서를 가격 내림차순으로 조회

```sql
SELECT id, title, author, price, stock
FROM books
WHERE price >= 15000
ORDER BY price DESC;
```

### 문제 4 — JOIN + GROUP BY (20점)
각 도서별 총 주문 수량 조회

```sql
SELECT b.id, b.title, b.author, SUM(o.quantity) AS total_quantity
FROM books b
JOIN orders o ON b.id = o.book_id
GROUP BY b.id, b.title, b.author;
```

### 문제 5 — LEFT JOIN + IS NULL (20점)
주문이 없는 도서 목록 조회

```sql
SELECT b.id, b.title, b.author, b.price, b.stock
FROM books b
LEFT JOIN orders o ON b.id = o.book_id
WHERE o.id IS NULL;
```

## 파일

- `online_bookstore.sql` — DDL, 데이터 삽입, 쿼리 전체 포함
