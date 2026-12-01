-- PostgreSQL 2장 | 복습문제 모범답안 (12문항)
-- 환경: PostgreSQL / DBeaver / UTF-8
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결합니다.
-- 개념형 답안은 주석으로 읽고, SQL은 문항별로 실행해 확인할 수 있습니다.
-- 복습 10의 BEGIN부터 ROLLBACK까지는 같은 연결에서 이어서 실행합니다.

-- [복습 01] 데이터베이스와 DBMS
-- 데이터베이스는 관련 데이터를 체계적으로 저장한 집합입니다.
-- DBMS는 데이터베이스를 만들고 데이터를 조회·수정하며 접근을 관리하는 소프트웨어입니다.
-- hd는 데이터베이스이고 PostgreSQL은 hd를 관리하는 DBMS입니다.

-- [복습 02] 관계형 구조
-- employees의 한 행은 직원 한 명의 정보를 나타냅니다.
-- salary 열은 각 직원의 급여를 저장하는 항목입니다.

-- [복습 03] 기본키와 외래키
-- employees.employee_id는 직원 행을 유일하게 식별하는 기본키(PK)입니다.
-- employees.department_id는 departments.department_id를 참조하는 외래키(FK)입니다.
-- 같은 부서에 소속된 여러 직원은 같은 부서번호를 가질 수 있습니다.

-- [복습 04] CRUD와 SQL
-- 생성(Create)은 INSERT, 조회(Read)는 SELECT, 수정(Update)은 UPDATE,
-- 삭제(Delete)는 DELETE입니다. CRUD의 생성은 새 데이터 행을 추가하는 작업입니다.

-- [복습 05] SQL 명령어 분류
-- CREATE TABLE은 DDL(데이터 정의), SELECT는 DML(데이터 조작),
-- GRANT는 DCL(권한 제어), ROLLBACK은 TCL(트랜잭션 제어)입니다.
-- 이 교안의 네 가지 분류 기준입니다. SELECT를 DQL(데이터 질의)로 분류하는 자료도 있습니다.

-- [복습 06] SELECT와 WHERE
SELECT employee_id, salary
FROM employees
WHERE employment_status = '재직'
ORDER BY employee_id;

-- [복습 07] NULL과 비교
-- 부서번호가 비어 있는 행은 IS NULL로 찾습니다.
SELECT employee_id, last_name, first_name, department_id
FROM employees
WHERE department_id IS NULL
ORDER BY employee_id;

-- [복습 08] 무결성 제약조건
-- employees.salary에는 CHECK (salary >= 0)가 설정되어 있습니다.
-- -1000은 0 이상 조건을 위반하므로 PostgreSQL이 입력을 거부합니다.

-- [복습 09] 참조 무결성
-- departments에 9999번 부서가 없다면 외래키 제약조건을 위반하므로 직원 행 삽입이 실패합니다.
-- 외래키에 값을 입력할 때는 참조 대상 부서가 먼저 존재해야 합니다.

-- [복습 10] WHERE의 중요성
-- WHERE가 없으면 테이블의 모든 직원 급여가 10만 원씩 올라갑니다.
-- 사번이 123인 행만 변경하고, 변경 결과를 조회한 뒤 실행을 취소합니다.
BEGIN;

UPDATE employees
SET salary = salary + 100000
WHERE employee_id = 123;

SELECT employee_id, salary
FROM employees
WHERE employee_id = 123;

ROLLBACK;

SELECT employee_id, salary
FROM employees
WHERE employee_id = 123;

-- [복습 11] 트랜잭션과 ACID
-- BEGIN은 트랜잭션을 시작합니다.
-- COMMIT은 트랜잭션에서 수행한 변경을 확정합니다.
-- ROLLBACK은 아직 확정하지 않은 트랜잭션의 변경을 취소합니다.
-- 원자성이란 한 트랜잭션의 작업이 모두 반영되거나 모두 취소되는 성질입니다.

-- [복습 12] SQL 문장 오류 찾기
-- phone_number = NULL의 결과는 참/거짓을 알 수 없는 UNKNOWN입니다.
-- WHERE는 참인 행만 남깁니다. NULL 여부는 IS NULL로 검사합니다.
SELECT employee_id, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;
