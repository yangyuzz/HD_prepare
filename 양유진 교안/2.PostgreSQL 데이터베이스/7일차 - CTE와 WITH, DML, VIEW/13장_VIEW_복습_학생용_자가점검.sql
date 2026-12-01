-- PostgreSQL 13장 · VIEW 기초 · 복습 자가점검
-- 학생별 hd 데이터베이스에서 문제를 먼저 푼 뒤, 문항 순서대로 비교하세요.
-- 이미 같은 이름의 VIEW를 직접 만들었다면, CREATE VIEW 대신 확인 SQL부터 실행하세요.
-- 처음부터 다시 풀 때는 마지막 문항의 DROP VIEW로 본인이 만든 연습 VIEW를 삭제하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다.

-- 준비 SQL
SELECT current_database(); -- hd
CREATE SCHEMA IF NOT EXISTS view_lab;

-- [복습 01] 직원 급여 정보 VIEW 생성
-- 확인할 점 · 직원번호, 이름, 급여 세 열을 선택해 VIEW를 만듭니다.

-- 모범 SQL
CREATE VIEW view_lab.vw_review_employee AS
SELECT employee_id, first_name, salary
FROM public.employees;

-- 확인 SQL
SELECT column_name
FROM information_schema.columns
WHERE table_schema = 'view_lab' AND table_name = 'vw_review_employee'
ORDER BY ordinal_position;

SELECT COUNT(*) AS view_row_count FROM view_lab.vw_review_employee;

-- 예상 결과
-- 열 순서 · employee_id, first_name, salary
-- 조회 행 수 · 69행

-- [복습 02] VIEW 활용
-- 확인할 점 · 급여가 같으면 사번이 작은 직원이 먼저 나와야 합니다.

-- 모범 SQL
SELECT employee_id, first_name, salary
FROM view_lab.vw_review_employee
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 결과
-- 5행 · employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000

-- [복습 03] VIEW 삭제 및 개념 확인
-- 확인할 점 · CTE 이름은 그 SQL 문 안에서, VIEW 이름은 삭제하기 전까지 다른 SQL 문에서도 쓸 수 있습니다.

-- 모범 SQL
DROP VIEW view_lab.vw_review_employee;

-- 확인 SQL
SELECT to_regclass('view_lab.vw_review_employee') IS NULL AS view_removed;
SELECT COUNT(*) AS employee_count FROM public.employees;

-- 예상 결과
-- view_removed = true, 원본 직원 수 = 69
