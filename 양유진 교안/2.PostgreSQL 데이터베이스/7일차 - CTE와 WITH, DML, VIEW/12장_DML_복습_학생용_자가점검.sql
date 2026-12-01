-- PostgreSQL 12장 · DML · 복습 자가점검
-- DBeaver에서 hd에 연결하고, 같은 SQL 편집기와 연결을 유지하세요.
-- 이미 직접 풀었다면 준비 SQL을 다시 실행하기 전에 자신의 결과를 확인하세요.
-- 모범 SQL을 재현하려면 준비 SQL부터 실행한 뒤 위에서 아래 순서로 진행하세요.
-- 준비 SQL은 현재 연결의 임시 테이블만 초기화합니다.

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

-- [복습 01] INSERT
-- 확인할 점 · RETURNING에 방금 추가한 901번 한 행이 보여야 합니다.
INSERT INTO pg_temp.ch12_employee_demo (employee_id, first_name, salary)
VALUES (901, '수아', 3900000)
RETURNING employee_id, first_name, salary;
-- 예상 결과 · 901 | 수아 | 3900000


-- [복습 02] UPDATE
-- 확인할 점 · 101번 한 명만 고르고, 기존 급여에 200000원을 더합니다.
SELECT employee_id, salary
FROM pg_temp.ch12_employee_demo
WHERE employee_id = 101;
-- 변경 전 · 101 | 8200000

UPDATE pg_temp.ch12_employee_demo
SET salary = salary + 200000
WHERE employee_id = 101
RETURNING employee_id, salary;
-- 변경 후 · 101 | 8400000


-- [복습 03] DELETE
-- 확인할 점 · SELECT와 DELETE에 같은 조건을 사용합니다.
SELECT employee_id, first_name, salary
FROM pg_temp.ch12_employee_demo
WHERE employee_id = 901;

DELETE FROM pg_temp.ch12_employee_demo
WHERE employee_id = 901
RETURNING employee_id, first_name, salary;
-- 삭제된 행 · 901 | 수아 | 3900000

-- 확인 SQL · 아래 SELECT는 학생이 직접 푼 상태에서도 실행할 수 있습니다.
SELECT employee_id, first_name, salary
FROM pg_temp.ch12_employee_demo
ORDER BY employee_id;
-- 예상 결과 · 3행, 901번 없음, 101번 급여 8400000
