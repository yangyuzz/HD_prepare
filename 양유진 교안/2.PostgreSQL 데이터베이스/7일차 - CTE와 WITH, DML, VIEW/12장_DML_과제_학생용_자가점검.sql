-- PostgreSQL 12장 · DML · 과제 자가점검
-- DBeaver에서 hd에 연결하고, 같은 SQL 편집기와 연결을 유지하세요.
-- 이미 직접 풀었다면 준비 SQL을 다시 실행하기 전에 자신의 결과를 확인하세요.
-- 모범 SQL을 재현하려면 준비 SQL부터 실행한 뒤 위에서 아래 순서로 진행하세요.
-- 준비 SQL은 현재 연결의 임시 테이블만 초기화합니다.

-- 과제 02는 BEGIN부터 ROLLBACK까지 같은 연결에서 실행하세요.

-- 준비 SQL
CREATE TEMP TABLE IF NOT EXISTS ch12_employee_demo (
    employee_id INTEGER PRIMARY KEY,
    first_name VARCHAR(30) NOT NULL,
    salary INTEGER NOT NULL DEFAULT 0
);

TRUNCATE TABLE pg_temp.ch12_employee_demo;

INSERT INTO pg_temp.ch12_employee_demo (employee_id, first_name, salary)
SELECT employee_id, first_name, salary
FROM public.employees
WHERE employee_id IN (100, 101, 102);

SELECT employee_id, first_name, salary
FROM pg_temp.ch12_employee_demo
ORDER BY employee_id;

-- 준비 결과 · employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- [과제 01] DEFAULT 활용 INSERT
-- 확인할 점 · INSERT의 열 목록에서 salary를 생략하면 기본값 0이 들어갑니다.
INSERT INTO pg_temp.ch12_employee_demo (employee_id, first_name)
VALUES (930, '가온')
RETURNING *;
-- 예상 결과 · 930 | 가온 | 0


-- [과제 02] ROLLBACK 활용
BEGIN;

UPDATE pg_temp.ch12_employee_demo
SET salary = 3500000
WHERE employee_id = 930
RETURNING employee_id, salary;
-- 변경 직후 · 930 | 3500000

ROLLBACK;

SELECT employee_id, salary
FROM pg_temp.ch12_employee_demo
WHERE employee_id = 930;
-- 취소 후 · 930 | 0


-- [과제 03] DELETE 후 확인
SELECT employee_id, first_name, salary
FROM pg_temp.ch12_employee_demo
WHERE employee_id = 930;

DELETE FROM pg_temp.ch12_employee_demo
WHERE employee_id = 930
RETURNING employee_id, first_name, salary;
-- 삭제된 행 · 930 | 가온 | 0

-- 확인 SQL
SELECT employee_id, first_name, salary
FROM pg_temp.ch12_employee_demo
WHERE employee_id = 930;
-- 예상 결과 · 0행
