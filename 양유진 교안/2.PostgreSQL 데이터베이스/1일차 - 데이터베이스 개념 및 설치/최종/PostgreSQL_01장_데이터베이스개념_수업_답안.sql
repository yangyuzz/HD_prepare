-- PostgreSQL 01장 | 데이터베이스 개념 | 수업 | 답안 (12문항)
-- 실행 환경: PostgreSQL / DBeaver, UTF-8
-- 준비: hd에 연결한 뒤 hd_sample_data.sql 적재가 완료되었는지 확인하세요.
-- 예상 결과의 NULL은 값이 비어 있음을 뜻합니다.
-- 교안 43~55쪽과 함께 진행합니다. 03~07번은 기본 조회, 08~12번은 강사 시연입니다.
-- 문항에 해당하는 SQL을 선택하여 실행하고 아래 결과와 비교하세요.

-- -----------------------------------------------------------------------------
-- [수업 01] 데이터베이스와 DBMS
-- hd와 PostgreSQL은 각각 무엇인지 한 문장으로 설명하시오.

-- 모범답안
-- hd는 실습용 데이터베이스이고, PostgreSQL은 데이터베이스를 관리하는 DBMS이다.

-- -----------------------------------------------------------------------------
-- [수업 02] 행·열과 키
-- employees의 한 행과 salary 열의 의미를 설명하시오.
-- employees의 employee_id와 department_id 중 PK와 FK에 해당하는 열을 쓰시오.

-- 모범답안
-- 한 행은 직원 한 명의 정보를, salary 열은 직원별 급여를 나타낸다.
-- employee_id는 직원을 구별하는 PK이다. department_id는 departments의 부서번호를 참조하는 FK이다.

-- -----------------------------------------------------------------------------
-- SELECT는 열, FROM은 테이블, WHERE는 남길 행의 조건을 정합니다.
-- 숫자는 =, <, >= 등으로 비교합니다. AND는 두 조건을 모두 만족할 때 사용합니다.
-- ORDER BY는 순서를 정합니다. ASC는 오름차순, DESC는 내림차순입니다. LIMIT은 최대 행 수입니다.

-- [수업 03] 조회할 열 고르기
-- employees에서 사번(employee_id), 성(last_name), 이름(first_name)을
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | last_name | first_name
-- 100 | 박 | 민수
-- 101 | 임 | 서연
-- 102 | 안 | 지훈

-- 모범답안
SELECT employee_id, last_name, first_name
FROM employees
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [수업 04] WHERE로 부서 고르기
-- employees에서 개발팀(department_id = 40)의 사번, 성, 이름, 급여(salary)를
-- 사번이 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- employee_id | last_name | first_name | salary
-- 104 | 장 | 현우 | 8000000
-- 123 | 임 | 시우 | 5900000
-- 124 | 안 | 민지 | 6800000
-- 125 | 이 | 윤서 | 4800000

-- 모범답안
SELECT employee_id, last_name, first_name, salary
FROM employees
WHERE department_id = 40
ORDER BY employee_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [수업 05] 문자와 날짜로 조건 주기
-- employees에서 재직 상태(employment_status가 재직)인 직원 중
-- 2026년 1월 1일 이후 입사자(당일 포함)의 사번, 입사일(hire_date), 고용상태를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | hire_date | employment_status
-- 111 | 2026-10-06 | 재직
-- 149 | 2026-05-16 | 재직
-- 152 | 2026-05-22 | 재직

-- 모범답안
SELECT employee_id, hire_date, employment_status
FROM employees
WHERE employment_status = '재직'
  AND hire_date >= DATE '2026-01-01'
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [수업 06] 값이 없는 열 찾기
-- employees에서 전화번호(phone_number)가 비어 있는 직원의 사번과 전화번호를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | phone_number
-- 108 | NULL
-- 117 | NULL
-- 126 | NULL

-- 모범답안
SELECT employee_id, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [수업 07] 급여가 높은 순서로 조회
-- employees에서 사번, 이름, 급여를 조회하시오. 급여가 높은 순서로 3행만 조회하며,
-- 급여가 같으면 사번이 작은 직원부터 표시하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 모범답안
SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 3;

-- -----------------------------------------------------------------------------
-- 08~12번은 교안 47~54쪽의 DDL·DML·TCL을 임시 테이블로 시연합니다.
-- DBeaver에서 자동 커밋을 켜고, 같은 SQL 편집기에서 08번부터 순서대로 실행하세요.
-- 12번은 BEGIN부터 마지막 확인 SELECT까지 선택하여 스크립트로 실행하세요.

-- [수업 08] DDL 시연 | 임시 테이블 생성
-- employees_practice라는 임시 테이블을 생성하는 SQL을 작성하시오.
-- 사번(employee_id)은 정수 PK, 성(last_name)과 이름(first_name)은 문자열,
-- 급여(salary)는 0 이상인 정수로 정의하시오. 생성한 테이블을 SELECT로 확인하시오.

-- 예상 결과 | 0행
-- employee_id | last_name | first_name | salary
-- (표시할 데이터 없음)

-- 모범답안
DROP TABLE IF EXISTS pg_temp.employees_practice;
CREATE TEMP TABLE employees_practice (
    employee_id INTEGER PRIMARY KEY,
    last_name VARCHAR(20) NOT NULL,
    first_name VARCHAR(30) NOT NULL,
    salary INTEGER NOT NULL CHECK (salary >= 0)
);

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

-- -----------------------------------------------------------------------------
-- [수업 09] DML 시연 | INSERT
-- 임시 테이블에 아래 두 직원을 추가하고 사번순으로 확인하는 SQL을 작성하시오.
-- 1번 김민준 4500000원, 2번 이서진 4200000원.

-- 예상 결과 | 2행
-- employee_id | last_name | first_name | salary
-- 1 | 김 | 민준 | 4500000
-- 2 | 이 | 서진 | 4200000

-- 모범답안
INSERT INTO pg_temp.employees_practice (employee_id, last_name, first_name, salary)
VALUES (1, '김', '민준', 4500000),
       (2, '이', '서진', 4200000);

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

-- -----------------------------------------------------------------------------
-- [수업 10] DML 시연 | UPDATE
-- 임시 테이블에서 사번 1번 직원의 급여를 4700000원으로 바꾸고
-- 사번순으로 확인하는 SQL을 작성하시오.

-- 예상 결과 | 2행
-- employee_id | last_name | first_name | salary
-- 1 | 김 | 민준 | 4700000
-- 2 | 이 | 서진 | 4200000

-- 모범답안
UPDATE pg_temp.employees_practice
SET salary = 4700000
WHERE employee_id = 1;

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

-- -----------------------------------------------------------------------------
-- [수업 11] DML 시연 | DELETE
-- 임시 테이블에서 사번 2번 직원을 삭제하고
-- 남아 있는 행을 사번순으로 확인하는 SQL을 작성하시오.

-- 예상 결과 | 1행
-- employee_id | last_name | first_name | salary
-- 1 | 김 | 민준 | 4700000

-- 모범답안
DELETE FROM pg_temp.employees_practice
WHERE employee_id = 2;

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

-- -----------------------------------------------------------------------------
-- [수업 12] TCL 시연 | ROLLBACK
-- BEGIN으로 트랜잭션을 시작한 뒤 임시 테이블의 1번 직원 급여를
-- 5000000원으로 변경해 조회하시오. ROLLBACK한 뒤 한 번 더 조회하는 SQL을 작성하시오.

-- 예상 결과 (변경 직후) | 1행
-- employee_id | last_name | first_name | salary
-- 1 | 김 | 민준 | 5000000

-- 예상 결과 (ROLLBACK 직후) | 1행
-- employee_id | last_name | first_name | salary
-- 1 | 김 | 민준 | 4700000

-- 모범답안
BEGIN;

UPDATE pg_temp.employees_practice
SET salary = 5000000
WHERE employee_id = 1;

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

ROLLBACK;

SELECT employee_id, last_name, first_name, salary
FROM pg_temp.employees_practice
ORDER BY employee_id;

-- 문서 끝
