-- PostgreSQL 13장 · VIEW 기초 · 과제 자가점검
-- 학생별 hd 데이터베이스에서 문제를 먼저 푼 뒤, 문항 순서대로 비교하세요.
-- 이미 같은 이름의 VIEW를 직접 만들었다면, CREATE VIEW 대신 확인 SQL부터 실행하세요.
-- 처음부터 다시 풀 때는 마지막 문항의 DROP VIEW로 본인이 만든 연습 VIEW를 삭제하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다.

-- 준비 SQL
SELECT current_database(); -- hd
CREATE SCHEMA IF NOT EXISTS view_lab;

-- [과제 01] 부서별 급여 요약 VIEW 생성
-- 확인할 점 · 부서번호가 있는 직원만 부서별로 묶습니다. 직원 수와 평균급여를 계산해 세 열로 저장합니다.

-- 모범 SQL
CREATE VIEW view_lab.vw_homework_dept AS
SELECT department_id, COUNT(*) AS staff_count,
       ROUND(AVG(salary), 0) AS avg_salary
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id;

-- 확인 SQL
SELECT column_name
FROM information_schema.columns
WHERE table_schema = 'view_lab' AND table_name = 'vw_homework_dept'
ORDER BY ordinal_position;

SELECT COUNT(*) AS view_row_count FROM view_lab.vw_homework_dept;

-- 예상 결과
-- 열 순서 · department_id, staff_count, avg_salary
-- 조회 행 수 · 8행

-- [과제 02] VIEW에서 조건 검색 및 정렬
-- 확인할 점 · VIEW에서 직원 수가 10명 이상인 부서를 고릅니다. 직원 수가 같으면 부서번호로 순서를 정합니다.

-- 모범 SQL
SELECT department_id, staff_count, avg_salary
FROM view_lab.vw_homework_dept
WHERE staff_count >= 10
ORDER BY staff_count DESC, department_id;

-- 예상 결과
-- 2행 · department_id | staff_count | avg_salary
-- 40 | 16 | 5743750
-- 50 | 11 | 5381818

-- [과제 03] VIEW 삭제
-- 확인할 점 · 연습 VIEW를 삭제한 뒤 VIEW가 사라지고 원본 직원 데이터가 조회되는지 확인합니다.

-- 모범 SQL
DROP VIEW view_lab.vw_homework_dept;
SELECT COUNT(*) AS employee_count FROM public.employees;

-- 확인 SQL
SELECT to_regclass('view_lab.vw_homework_dept') IS NULL AS view_removed;

-- 예상 결과
-- view_removed = true, 원본 직원 수 = 69
