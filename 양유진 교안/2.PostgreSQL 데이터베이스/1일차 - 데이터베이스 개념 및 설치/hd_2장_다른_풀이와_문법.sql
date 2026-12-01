-- PostgreSQL 2장 | 다른 풀이와 문법 (보충)
-- 환경: PostgreSQL / DBeaver / UTF-8
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결합니다.
-- 각 제목에 모범답안과 비교할 문항 번호를 표시했습니다.
-- 기초 비교 예시는 문항별로 실행할 수 있습니다. 심화 예시는 설명용입니다.

-- [기초 01 | 실습 02] FETCH FIRST로 상위 N행 가져오기
-- LIMIT 10과 같은 결과입니다. FETCH FIRST는 SQL 표준 문법입니다.
SELECT employee_id, last_name, first_name, department_id, salary
FROM employees
ORDER BY employee_id
FETCH FIRST 10 ROWS ONLY;

-- [기초 02 | 실습 04] BETWEEN으로 날짜 범위 지정하기
-- BETWEEN은 양 끝을 모두 포함합니다. hire_date는 DATE 타입이어서
-- 2025-12-31까지 포함하면 2026-01-01 미만과 같은 결과입니다.
-- 시각을 저장하는 TIMESTAMP 열에는 모범답안의 '다음 날 미만' 형태를 쓰면 됩니다.
SELECT employee_id, hire_date
FROM employees
WHERE hire_date BETWEEN DATE '2024-01-01' AND DATE '2025-12-31'
ORDER BY hire_date, employee_id;

-- [기초 03 | 실습 07] GROUP BY로 고용상태별 한 행 만들기
-- 상태값이 같은 행을 한 그룹으로 묶고 그룹당 상태값을 한 번 출력합니다.
-- 중복 제거만 필요할 때는 DISTINCT가 의도를 더 직접적으로 보여줍니다.
SELECT employment_status
FROM employees
GROUP BY employment_status
ORDER BY employment_status;

-- [기초 04 | 과제 06] USING으로 이름이 같은 열을 연결하기
-- 두 테이블 모두 연결 열의 이름이 location_id입니다.
SELECT d.department_name, l.city, d.annual_budget
FROM departments AS d
LEFT JOIN locations AS l USING (location_id)
ORDER BY d.department_id;

-- [심화 05 | 실습 09·과제 07] 먼저 집계한 다음 JOIN과 COALESCE 적용하기
-- employees를 먼저 집계하므로 직원이 없는 부서는 집계 결과에 존재하지 않습니다.
-- LEFT JOIN으로 모든 부서를 유지하고, 집계가 없는 부서의 NULL을 COALESCE로 0으로 바꿉니다.
/*
SELECT d.department_id, d.department_name,
       COALESCE(s.employee_count, 0) AS employee_count
FROM departments AS d
LEFT JOIN (
    SELECT department_id, COUNT(*) AS employee_count
    FROM employees
    GROUP BY department_id
) AS s
    ON d.department_id = s.department_id
ORDER BY d.department_id;
*/

-- [심화 06 | 과제 08] FILTER로 집계 함수에 전달할 행 고르기
-- WHERE는 부서가 배정된 행을 골라 그룹을 만들고,
-- FILTER는 각 그룹에서 재직 상태인 행만 COUNT에 전달합니다.
-- 이 문항은 기준이 5명이라 재직 인원이 0명인 그룹은 HAVING에서 제외됩니다.
/*
SELECT department_id,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS active_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) FILTER (WHERE employment_status = '재직') >= 5
ORDER BY active_count DESC, department_id;
*/

-- [심화 07 | 과제 10] 상관 서브쿼리로 프로젝트별 참여 인원 세기
-- 바깥 쿼리의 프로젝트 번호로 참여 테이블을 조회합니다.
-- 일치하는 참여 행이 없으면 COUNT(*)가 0을 반환합니다.
/*
SELECT p.project_id, p.project_name,
       (
           SELECT COUNT(*)
           FROM employee_projects AS ep
           WHERE ep.project_id = p.project_id
       ) AS participant_count
FROM projects AS p
ORDER BY p.project_id;
*/

-- [심화 08 | 과제 11] RETURNING으로 변경된 행 바로 확인하기
-- RETURNING은 UPDATE가 변경한 행의 새 급여를 즉시 보여줍니다.
-- 출력 순서는 보장되지 않으므로 결과는 사번으로 비교합니다.
-- 아래 블록은 설명용입니다. 실행할 경우 BEGIN부터 ROLLBACK까지 같은 연결을 사용합니다.
/*
BEGIN;

UPDATE employees
SET salary = salary + 100000
WHERE employee_id = 123 OR employee_id = 124
RETURNING employee_id, salary;

ROLLBACK;

SELECT employee_id, salary
FROM employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;
*/
