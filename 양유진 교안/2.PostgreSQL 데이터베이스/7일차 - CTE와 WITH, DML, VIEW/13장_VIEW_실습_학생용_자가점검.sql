-- PostgreSQL 13장 · VIEW 기초 · 실습 자가점검
-- 학생별 hd 데이터베이스에서 문제를 먼저 푼 뒤, 문항 순서대로 비교하세요.
-- 이미 같은 이름의 VIEW를 직접 만들었다면, CREATE VIEW 대신 확인 SQL부터 실행하세요.
-- 처음부터 다시 풀 때는 마지막 문항의 DROP VIEW로 본인이 만든 연습 VIEW를 삭제하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다.

-- 준비 SQL
SELECT current_database(); -- hd
CREATE SCHEMA IF NOT EXISTS view_lab;

-- [실습 01] 직원·부서 정보를 연결한 VIEW 생성
-- 확인할 점 · LEFT JOIN을 쓰면 부서 정보가 비어 있는 직원도 직원 목록에 남습니다.

-- 모범 SQL
CREATE VIEW view_lab.vw_employee_info AS
SELECT e.employee_id, e.first_name,
       d.department_name, e.salary
FROM public.employees e
LEFT JOIN public.departments d
  ON e.department_id = d.department_id;

-- 확인 SQL
SELECT column_name
FROM information_schema.columns
WHERE table_schema = 'view_lab' AND table_name = 'vw_employee_info'
ORDER BY ordinal_position;

SELECT COUNT(*) AS view_row_count FROM view_lab.vw_employee_info;

-- 예상 결과
-- 열 순서 · employee_id, first_name, department_name, salary
-- 조회 행 수 · 69행

-- [실습 02] VIEW 조회하기
-- 확인할 점 · ORDER BY employee_id로 순서를 먼저 정하고 나서 LIMIT 4로 4행만 확인합니다.

-- 모범 SQL
SELECT employee_id, first_name, department_name, salary
FROM view_lab.vw_employee_info
ORDER BY employee_id
LIMIT 4;

-- 예상 결과
-- 4행 · 사번 100, 101, 102, 103
-- employee_id | first_name | department_name | salary
-- 100 | 민수 | 경영지원팀 | 13300000
-- 101 | 서연 | 경영지원팀 | 8200000
-- 102 | 지훈 | 인사팀 | 8000000
-- 103 | 수빈 | 재무팀 | 7800000

-- [실습 03] VIEW를 재사용하여 개발팀 직원만 조회하기
-- 확인할 점 · VIEW에 department_name 조건을 적용합니다. 개발팀 직원 16명이 나오는지 확인합니다.

-- 모범 SQL
SELECT employee_id, first_name, salary
FROM view_lab.vw_employee_info
WHERE department_name = '개발팀'
ORDER BY employee_id;

-- 예상 결과
-- 총 16행 · 처음 두 행은 104 | 현우 | 8000000, 123 | 시우 | 5900000

-- [실습 04] VIEW 삭제하기
-- 확인할 점 · 실습 01~03을 비교한 뒤 이 문항을 실행하세요. 삭제 후 VIEW 존재 여부와 원본 행 수를 확인합니다.

-- 모범 SQL
DROP VIEW view_lab.vw_employee_info;

SELECT COUNT(*) AS employee_count FROM public.employees;
SELECT COUNT(*) AS department_count FROM public.departments;

-- 확인 SQL
SELECT to_regclass('view_lab.vw_employee_info') IS NULL AS view_removed;

-- 예상 결과
-- view_removed = true, 원본 직원 수 = 69, 원본 부서 수 = 9
