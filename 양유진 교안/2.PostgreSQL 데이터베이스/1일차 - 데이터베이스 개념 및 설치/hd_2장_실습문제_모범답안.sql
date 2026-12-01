-- PostgreSQL 2장 | 실습문제 모범답안 (12문항)
-- 환경: PostgreSQL / DBeaver / UTF-8
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결합니다.
-- 실습 10~12는 순서대로 실행합니다. 다시 시작할 때는 10번부터 실행합니다.
-- 실습 12의 BEGIN부터 ROLLBACK까지는 같은 연결에서 이어서 실행합니다.

-- [실습 01] 전체 직원 수 확인
-- COUNT(*)는 NULL 값이 있는 행까지 포함하여 전체 행 수를 셉니다.
SELECT COUNT(*) AS employee_count
FROM employees;

-- [실습 02] 직원 기본 정보 조회
-- 사번으로 먼저 정렬하고, 결과의 앞에서 10행을 가져옵니다.
SELECT employee_id, last_name, first_name, department_id, salary
FROM employees
ORDER BY employee_id ASC
LIMIT 10;

-- [실습 03] 급여 조건 검색
-- 두 조건을 모두 만족해야 하므로 AND를 사용합니다.
SELECT employee_id, last_name, first_name, salary
FROM employees
WHERE employment_status = '재직'
  AND salary >= 6000000
ORDER BY salary DESC, employee_id;

-- [실습 04] 입사일 필터
-- 범위의 시작일은 포함하고 종료일은 제외합니다.
SELECT employee_id, hire_date
FROM employees
WHERE hire_date >= DATE '2024-01-01'
  AND hire_date < DATE '2026-01-01'
ORDER BY hire_date, employee_id;

-- [실습 05] NULL 검색
-- 전화번호가 NULL인 행을 찾을 때 IS NULL을 씁니다.
SELECT employee_id, last_name, first_name, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;

-- [실습 06] 개발팀 직원 검색
-- 개발팀 소속과 DEV 직무를 각각 확인합니다.
SELECT last_name, first_name, salary
FROM employees
WHERE department_id = 40
  AND job_id = 'DEV'
ORDER BY employee_id;

-- [실습 07] 중복 없이 상태 조회
-- DISTINCT는 중복된 상태값을 하나로 합쳐 출력합니다.
SELECT DISTINCT employment_status
FROM employees
ORDER BY employment_status;

-- [실습 08] 부서명 함께 조회
-- LEFT JOIN은 부서가 없는 직원도 유지하고 부서명은 NULL로 표시합니다.
-- 부서 미배정 직원이 사번순 첫 15명 밖에 있으면 이 결과에는 나타나지 않습니다.
SELECT e.employee_id, e.last_name, e.first_name, d.department_name
FROM employees AS e
LEFT JOIN departments AS d
    ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 15;

-- [실습 09] 부서별 인원 계산
-- 부서가 기준이므로 직원이 0명인 부서도 결과에 남습니다.
-- COUNT(e.employee_id)는 연결된 직원이 없는 행의 NULL을 세지 않습니다.
SELECT d.department_id, d.department_name,
       COUNT(e.employee_id) AS employee_count
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- [실습 10] 연습 테이블 만들기
-- 초기화 대상은 employees_practice입니다. 실행하면 이 연습 테이블의 기존 데이터가 삭제됩니다.
-- IDENTITY로 사번을 만들고 PK로 유일성을 보장합니다.
BEGIN;

DROP TABLE IF EXISTS employees_practice;

CREATE TABLE employees_practice (
    employee_id   INTEGER GENERATED ALWAYS AS IDENTITY,
    first_name    VARCHAR(30) NOT NULL,
    last_name     VARCHAR(20) NOT NULL,
    department_id INTEGER REFERENCES departments(department_id),
    salary        INTEGER NOT NULL,
    hire_date     DATE NOT NULL,
    CONSTRAINT pk_emp_practice PRIMARY KEY (employee_id),
    CONSTRAINT ck_emp_practice_salary CHECK (salary >= 0)
);

COMMIT;

-- [실습 11] 직원 2명 INSERT
-- 사번은 자동 생성됩니다. 10번을 실행한 뒤 한 번 삽입하면 사번은 순서대로 1번과 2번입니다.
INSERT INTO employees_practice
    (first_name, last_name, department_id, salary, hire_date)
VALUES
    ('민준', '김', 40, 4500000, DATE '2026-11-01'),
    ('서진', '이', 50, 4200000, DATE '2026-11-02');

SELECT employee_id, last_name, first_name, department_id, salary, hire_date
FROM employees_practice
ORDER BY employee_id;

-- [실습 12] UPDATE·DELETE·ROLLBACK
-- 11번 조회 결과에서 사번 1은 김민준, 사번 2는 이서진인지 확인하고 실행합니다.
BEGIN;

UPDATE employees_practice
SET salary = 4700000
WHERE employee_id = 1;

DELETE FROM employees_practice
WHERE employee_id = 2;

-- 변경 직후에는 김민준(470만 원)만 남습니다.
SELECT employee_id, last_name, first_name, salary
FROM employees_practice
ORDER BY employee_id;

ROLLBACK;

-- 취소 후 김민준은 450만 원으로 돌아가고 이서진(420만 원)도 복구됩니다.
SELECT employee_id, last_name, first_name, salary
FROM employees_practice
ORDER BY employee_id;
