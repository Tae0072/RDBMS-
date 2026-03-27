# 1. 정규화(1NF~3NF)의 각 단계를 정의하고, 비정규화된 테이블 예시를 정규화하는 과정을 단계별로 서술하시오.

## 비정규화 테이블 (원본)

| order_id | customer_name | customer_phone | book_title             | author              | price        | quantity |
| -------- | ------------- | -------------- | ---------------------- | ------------------- | ------------ | -------- |
| 1        | 이영희        | 010-1111-2222  | 클린 코드, 자바의 정석 | 로버트 마틴, 남궁성 | 22000, 28000 | 2, 1     |
| 2        | 박민준        | 010-3333-4444  | SQL 첫걸음             | 아사이 아츠시       | 18000        | 3        |

---

## 1NF (제1정규형) — 원자값, 반복 제거

**정의:** 모든 컬럼의 값이 원자값(Atomic Value)이어야 하며, 반복 그룹이 없어야 한다.

**문제점:** `book_title`, `author`, `price`, `quantity` 컬럼에 복수 값이 존재한다.

**변환 후:**

| order_id | customer_name | customer_phone | book_title  | author        | price | quantity |
| -------- | ------------- | -------------- | ----------- | ------------- | ----- | -------- |
| 1        | 이영희        | 010-1111-2222  | 클린 코드   | 로버트 마틴   | 22000 | 2        |
| 1        | 이영희        | 010-1111-2222  | 자바의 정석 | 남궁성        | 28000 | 1        |
| 2        | 박민준        | 010-3333-4444  | SQL 첫걸음  | 아사이 아츠시 | 18000 | 3        |

---

## 2NF (제2정규형) — 부분 함수 종속 제거

**정의:** 1NF를 만족하고, 기본키의 일부에만 종속되는 부분 함수 종속이 없어야 한다.

**문제점:** 복합키 `(order_id, book_title)` 에서 `customer_name`, `customer_phone`은 `order_id`에만 종속되고, `author`, `price`는 `book_title`에만 종속된다.

**변환 후 — 테이블 분리:**

`customers` 테이블

| order_id | customer_name | customer_phone |
| -------- | ------------- | -------------- |
| 1        | 이영희        | 010-1111-2222  |
| 2        | 박민준        | 010-3333-4444  |

`books` 테이블

| book_title  | author        | price |
| ----------- | ------------- | ----- |
| 클린 코드   | 로버트 마틴   | 22000 |
| 자바의 정석 | 남궁성        | 28000 |
| SQL 첫걸음  | 아사이 아츠시 | 18000 |

`order_items` 테이블

| order_id | book_title  | quantity |
| -------- | ----------- | -------- |
| 1        | 클린 코드   | 2        |
| 1        | 자바의 정석 | 1        |
| 2        | SQL 첫걸음  | 3        |

---

## 3NF (제3정규형) — 이행 함수 종속 제거

**정의:** 2NF를 만족하고, 기본키가 아닌 컬럼이 다른 비키 컬럼에 종속되는 이행 종속이 없어야 한다.

**문제점:** `books` 테이블에서 `book_title → author`이고 `author → price`라면 `price`가 `book_title`에 이행 종속될 수 있다. 또한 `customers`에서 `order_id → customer_name → customer_phone` 이행 종속이 존재한다.

**변환 후 — 최종 테이블:**

```sql
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20)
);

CREATE TABLE books (
    book_id   INT PRIMARY KEY AUTO_INCREMENT,
    book_title VARCHAR(200) NOT NULL,
    author     VARCHAR(100) NOT NULL,
    price      INT NOT NULL
);

CREATE TABLE orders (
    order_id    INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date  DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_id  INT NOT NULL,
    book_id   INT NOT NULL,
    quantity  INT NOT NULL,
    PRIMARY KEY (order_id, book_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (book_id)  REFERENCES books(book_id)
);
```

---

# 2. SQL JOIN의 종류(INNER, LEFT, RIGHT, FULL OUTER, CROSS)를 설명하고, 각각의 실무 활용 사례와 쿼리 예시를 작성하시오.

## 예시 테이블

```sql
-- 직원 테이블
CREATE TABLE employees (
    emp_id   INT PRIMARY KEY,
    emp_name VARCHAR(50),
    dept_id  INT
);

-- 부서 테이블
CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(50)
);

INSERT INTO employees VALUES (1, '김철수', 10), (2, '이영희', 20), (3, '박민준', NULL);
INSERT INTO departments VALUES (10, '개발팀'), (20, '기획팀'), (30, '마케팅팀');
```

---

## INNER JOIN — 양쪽 모두 일치하는 행만 반환

**설명:** 두 테이블에서 JOIN 조건을 만족하는 행만 결과에 포함한다. 교집합 개념이다.

**실무 사례:** 주문과 고객 정보를 함께 조회할 때 (주문이 있는 고객만 대상)

```sql
SELECT e.emp_name, d.dept_name
FROM   employees   e
INNER JOIN departments d ON e.dept_id = d.dept_id;

-- 결과: 김철수/개발팀, 이영희/기획팀 (박민준은 dept_id가 NULL이므로 제외)
```

---

## LEFT JOIN — 왼쪽 테이블 전체 + 오른쪽 일치 행

**설명:** 왼쪽 테이블의 모든 행을 반환하고, 오른쪽 테이블에 일치하는 행이 없으면 NULL로 채운다.

**실무 사례:** 부서 미배정 직원을 포함한 전체 직원 목록 조회

```sql
SELECT e.emp_name, d.dept_name
FROM   employees   e
LEFT JOIN departments d ON e.dept_id = d.dept_id;

-- 결과: 김철수/개발팀, 이영희/기획팀, 박민준/NULL
```

---

## RIGHT JOIN — 오른쪽 테이블 전체 + 왼쪽 일치 행

**설명:** 오른쪽 테이블의 모든 행을 반환하고, 왼쪽 테이블에 일치하는 행이 없으면 NULL로 채운다.

**실무 사례:** 직원이 없는 부서를 포함한 전체 부서 목록 조회

```sql
SELECT e.emp_name, d.dept_name
FROM   employees   e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- 결과: 김철수/개발팀, 이영희/기획팀, NULL/마케팅팀
```

---

## FULL OUTER JOIN — 양쪽 테이블 전체 반환

**설명:** 양쪽 테이블의 모든 행을 반환하며, 일치하지 않는 쪽은 NULL로 채운다. MySQL은 지원하지 않으므로 `LEFT JOIN UNION RIGHT JOIN`으로 구현한다.

**실무 사례:** 직원과 부서 전체를 누락 없이 비교할 때

```sql
-- MySQL에서의 FULL OUTER JOIN 구현
SELECT e.emp_name, d.dept_name
FROM   employees e
LEFT  JOIN departments d ON e.dept_id = d.dept_id
UNION
SELECT e.emp_name, d.dept_name
FROM   employees e
RIGHT JOIN departments d ON e.dept_id = d.dept_id;

-- 결과: 김철수/개발팀, 이영희/기획팀, 박민준/NULL, NULL/마케팅팀
```

---

## CROSS JOIN — 카테시안 곱 (모든 조합)

**설명:** 두 테이블의 모든 행을 조합한다. 조건 없이 N × M 개의 행이 생성된다.

**실무 사례:** 상품과 색상 옵션의 모든 조합 생성, 테스트 데이터 생성

```sql
SELECT e.emp_name, d.dept_name
FROM   employees   e
CROSS JOIN departments d;

-- 결과: 3명 × 3개 부서 = 9개 행 모두 조합
```

---

## JOIN 종류 비교 요약

| JOIN 종류  | 반환 범위               | 주요 용도                     |
| ---------- | ----------------------- | ----------------------------- |
| INNER      | 양쪽 일치하는 행만      | 연관 데이터 조회              |
| LEFT       | 왼쪽 전체 + 오른쪽 일치 | 누락 포함 전체 조회           |
| RIGHT      | 오른쪽 전체 + 왼쪽 일치 | 기준 테이블 전체 조회         |
| FULL OUTER | 양쪽 전체               | 양쪽 누락 없이 전체 비교      |
| CROSS      | 모든 조합 (N × M)       | 경우의 수 생성, 테스트 데이터 |

---

# 3. 트랜잭션의 ACID 속성을 설명하고, MySQL에서 트랜잭션 격리 수준 4가지의 차이점과 발생 가능한 문제(Dirty Read 등)를 서술하시오.

## ACID 속성

| 속성   | 영문        | 설명                                                                         |
| ------ | ----------- | ---------------------------------------------------------------------------- |
| 원자성 | Atomicity   | 트랜잭션 내 모든 연산은 전부 성공하거나 전부 실패해야 한다. (All or Nothing) |
| 일관성 | Consistency | 트랜잭션 전후로 데이터베이스는 항상 일관된 상태를 유지해야 한다.             |
| 격리성 | Isolation   | 동시에 실행되는 트랜잭션은 서로 간섭하지 않아야 한다.                        |
| 지속성 | Durability  | 커밋된 트랜잭션의 결과는 장애가 발생해도 영구적으로 보존되어야 한다.         |

```sql
-- 원자성 예시: 계좌 이체 — 둘 다 성공하거나 둘 다 실패해야 함
START TRANSACTION;
    UPDATE accounts SET balance = balance - 10000 WHERE id = 1; -- 출금
    UPDATE accounts SET balance = balance + 10000 WHERE id = 2; -- 입금
COMMIT; -- 둘 다 성공 시 확정
-- ROLLBACK; -- 하나라도 실패 시 전체 취소
```

---

## 트랜잭션 격리 수준 4단계

격리 수준이 높을수록 동시성은 낮아지지만 데이터 정합성은 높아진다.

| 격리 수준        | Dirty Read | Non-Repeatable Read |     Phantom Read     |
| ---------------- | :--------: | :-----------------: | :------------------: |
| READ UNCOMMITTED |    발생    |        발생         |         발생         |
| READ COMMITTED   |    방지    |        발생         |         발생         |
| REPEATABLE READ  |    방지    |        방지         | 발생 (※MySQL은 방지) |
| SERIALIZABLE     |    방지    |        방지         |         방지         |

---

## 발생 가능한 문제

**① Dirty Read** — 커밋되지 않은 데이터를 읽는 문제

```sql
-- T1: 아직 커밋하지 않은 상태
UPDATE books SET price = 99999 WHERE id = 1;

-- T2: READ UNCOMMITTED에서 커밋 전 데이터를 읽어버림
SELECT price FROM books WHERE id = 1; -- 99999 (잘못된 값)

-- T1이 ROLLBACK하면 T2는 존재하지 않는 데이터를 읽은 것이 됨
ROLLBACK;
```

**② Non-Repeatable Read** — 같은 쿼리를 두 번 실행했을 때 결과가 달라지는 문제

```sql
-- T1: 같은 SELECT를 두 번 실행
SELECT price FROM books WHERE id = 1; -- 22000

-- T2: 중간에 UPDATE 후 COMMIT
UPDATE books SET price = 25000 WHERE id = 1;
COMMIT;

-- T1: 두 번째 SELECT
SELECT price FROM books WHERE id = 1; -- 25000 (결과가 달라짐)
```

**③ Phantom Read** — 같은 조건으로 조회했을 때 없던 행이 생기거나 사라지는 문제

```sql
-- T1: 조건 조회
SELECT * FROM books WHERE price > 20000; -- 2건

-- T2: 새 행 INSERT 후 COMMIT
INSERT INTO books (title, author, price, stock) VALUES ('신간', '저자', 30000, 5);
COMMIT;

-- T1: 같은 조건으로 다시 조회
SELECT * FROM books WHERE price > 20000; -- 3건 (없던 행이 나타남)
```

---

## MySQL 격리 수준 설정

```sql
-- 현재 격리 수준 확인
SELECT @@transaction_isolation;

-- 세션 격리 수준 변경
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;  -- MySQL 기본값
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;
```
