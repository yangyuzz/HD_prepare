-- PostgreSQL 12장 · DML · 실습 자가점검
-- DBeaver에서 hd에 연결하고, 같은 SQL 편집기와 연결을 유지하세요.
-- 이미 직접 풀었다면 준비 SQL을 다시 실행하기 전에 자신의 결과를 확인하세요.
-- 모범 SQL을 재현하려면 준비 SQL부터 실행한 뒤 위에서 아래 순서로 진행하세요.
-- 준비 SQL은 현재 연결의 임시 테이블만 초기화합니다.

-- 수업 교안의 실습 예제를 기준으로 비교합니다.
-- BEGIN부터 ROLLBACK까지 같은 연결에서 실행하세요.

-- 준비 SQL
CREATE TEMP TABLE IF NOT EXISTS employee_demo (
    employee_id INTEGER PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    salary INTEGER NOT NULL DEFAULT 0
);

TRUNCATE TABLE pg_temp.employee_demo;

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
SELECT employee_id, first_name, salary
FROM public.employees
WHERE employee_id IN (100, 101, 102);

SELECT employee_id, first_name, salary
FROM pg_temp.employee_demo
ORDER BY employee_id;

-- 준비 결과 · employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- [실습 예제 01] 한 행 추가 · 교안 9쪽
-- 확인할 점 · VALUES의 값과 INSERT에 적은 열의 순서가 같아야 합니다.
INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (999, '다솔', 4200000)
RETURNING employee_id, first_name, salary;
-- 예상 결과 · 999 | 다솔 | 4200000


-- [실습 예제 02] 여러 행 추가 · 교안 10쪽
-- 확인할 점 · 한 INSERT에 VALUES 묶음을 두 개 씁니다.
INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (997, '가람', 3500000),
       (998, '나현', 3600000)
RETURNING employee_id, first_name, salary;
-- 예상 결과 · 997 | 가람 | 3500000, 998 | 나현 | 3600000


-- [실습 예제 03] DEFAULT와 INSERT … SELECT · 교안 12쪽
INSERT INTO pg_temp.employee_demo (employee_id, first_name)
VALUES (996, '윤아')
RETURNING employee_id, first_name, salary;
-- 예상 결과 · 996 | 윤아 | 0

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
SELECT 995, first_name, salary
FROM public.employees
WHERE employee_id = 103
RETURNING employee_id, first_name, salary;
-- 예상 결과 · 995 | 수빈 | 7800000
-- 확인할 점 · 103번의 이름과 급여를 임시 테이블의 995번에 복사합니다.


-- [실습 예제 04] 조건에 맞는 직원의 급여 변경 · 교안 13, 15쪽
BEGIN;

SELECT employee_id, salary
FROM pg_temp.employee_demo
WHERE employee_id = 101;
-- 변경 전 · 101 | 8200000

UPDATE pg_temp.employee_demo
SET salary = salary + 100000
WHERE employee_id = 101
RETURNING employee_id, first_name, salary;
-- 변경 후 · 101 | 서연 | 8300000

-- 15쪽의 다중 행 UPDATE도 같은 초기값에서 비교합니다.
ROLLBACK;

BEGIN;

SELECT employee_id, salary
FROM pg_temp.employee_demo
WHERE employee_id IN (101, 102)
ORDER BY employee_id;

UPDATE pg_temp.employee_demo
SET salary = salary + 100000
WHERE employee_id IN (101, 102)
RETURNING employee_id, first_name, salary;
-- 두 행 변경 확인 · 101 | 서연 | 8300000, 102 | 지훈 | 8100000

ROLLBACK;


-- [실습 예제 05] 한 행 삭제 · 교안 16쪽
SELECT employee_id, first_name, salary
FROM pg_temp.employee_demo
WHERE employee_id = 999;

DELETE FROM pg_temp.employee_demo
WHERE employee_id = 999
RETURNING employee_id, first_name, salary;
-- 삭제된 행 · 999 | 다솔 | 4200000

SELECT employee_id FROM pg_temp.employee_demo WHERE employee_id = 999;
-- 예상 결과 · 0행


-- [실습 예제 06] 변경을 취소한 뒤 다시 조회 · 교안 19쪽
BEGIN;

SELECT employee_id, salary
FROM pg_temp.employee_demo
WHERE employee_id = 100;

UPDATE pg_temp.employee_demo
SET salary = salary + 100000
WHERE employee_id = 100
RETURNING employee_id, salary;
-- 변경 직후 · 100 | 13400000

ROLLBACK;

SELECT employee_id, salary
FROM pg_temp.employee_demo
WHERE employee_id = 100;
-- 취소 후 · 100 | 13300000
