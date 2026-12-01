-- PostgreSQL 2장 | 과제문제 모범답안 (12문항)
-- 환경: PostgreSQL / DBeaver / UTF-8
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결합니다.
-- 과제 11의 BEGIN부터 ROLLBACK까지는 같은 연결에서 이어서 실행합니다.

-- [과제 01] 급여 조건과 정렬
-- 개발팀, 급여, 재직 조건을 모두 충족하는 직원만 남깁니다.
SELECT employee_id, last_name, first_name, salary
FROM employees
WHERE department_id = 40
  AND salary >= 6000000
  AND employment_status = '재직'
ORDER BY salary DESC, employee_id;

-- [과제 02] 2025년 이후 입사자
-- 2025-01-01 당일을 포함합니다. 출력의 이름은 first_name입니다.
SELECT employee_id, first_name, hire_date, job_id
FROM employees
WHERE hire_date >= DATE '2025-01-01'
  AND employment_status = '재직'
ORDER BY hire_date DESC, employee_id;

-- [과제 03] 연락처 누락 점검
SELECT employee_id, last_name, first_name, department_id
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;

-- [과제 04] 직무별 재직 인원
-- 재직자를 먼저 고른 뒤 직무별로 묶어 행 수를 셉니다.
SELECT job_id, COUNT(*) AS headcount
FROM employees
WHERE employment_status = '재직'
GROUP BY job_id
ORDER BY headcount DESC, job_id;

-- [과제 05] 개발팀 평균 급여
-- 문제에서 고용상태 조건을 지정하지 않았으므로 개발팀에 속한 모든 직원을 포함합니다.
SELECT COUNT(*) AS employee_count,
       ROUND(AVG(salary), 0) AS average_salary
FROM employees
WHERE department_id = 40;

-- [과제 06] 부서와 근무 지역
-- 모든 부서를 기준으로 조회합니다. 위치가 미등록인 부서의 도시는 NULL입니다.
SELECT d.department_name, l.city, d.annual_budget
FROM departments AS d
LEFT JOIN locations AS l
    ON d.location_id = l.location_id
ORDER BY d.department_id;

-- [과제 07] 직원이 없는 부서까지
-- 부서 기준으로 연결하고, 실제 직원번호가 있는 행만 셉니다.
SELECT d.department_id, d.department_name,
       COUNT(e.employee_id) AS employee_count
FROM departments AS d
LEFT JOIN employees AS e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- [과제 08] HAVING 조건
-- WHERE는 재직·부서 배정 여부를 행 단위로 확인하고
-- HAVING은 부서별 집계 결과가 5명 이상인지 확인합니다.
SELECT department_id, COUNT(*) AS active_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY active_count DESC, department_id;

-- [과제 09] 관리자 찾기 [도전]
-- employees를 직원(e)과 관리자(m) 역할로 각각 사용합니다.
-- 직원의 manager_id를 관리자의 employee_id에 연결합니다. 첫 15명은 사번순입니다.
SELECT e.employee_id,
       e.last_name AS employee_last_name,
       e.first_name AS employee_first_name,
       m.last_name AS manager_last_name,
       m.first_name AS manager_first_name
FROM employees AS e
JOIN employees AS m
    ON e.manager_id = m.employee_id
ORDER BY e.employee_id
LIMIT 15;

-- [과제 10] 프로젝트 참여 인원 [도전]
-- 프로젝트를 기준으로 연결합니다. 참여자의 employee_id가 NULL이면 집계에서 제외합니다.
SELECT p.project_id, p.project_name,
       COUNT(ep.employee_id) AS participant_count
FROM projects AS p
LEFT JOIN employee_projects AS ep
    ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name
ORDER BY p.project_id;

-- [과제 11] 안전한 급여 수정과 취소
BEGIN;

-- 변경 전 급여 확인
SELECT employee_id, salary
FROM employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;

UPDATE employees
SET salary = salary + 100000
WHERE employee_id IN (123, 124);

-- 변경 후 급여 확인
SELECT employee_id, salary
FROM employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;

ROLLBACK;

-- 취소 후 원래 급여 확인
SELECT employee_id, salary
FROM employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;

-- [과제 12] 자체 테이블 설계 [도전]
-- 최초 실행 시 테이블을 생성합니다. INSERT를 다시 실행하면 새 피드백이 한 건 더 추가됩니다.
CREATE TABLE IF NOT EXISTS training_feedback (
    feedback_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES employees(employee_id),
    score       INTEGER NOT NULL CHECK (score BETWEEN 1 AND 5),
    comments    VARCHAR(200),
    created_at  DATE NOT NULL DEFAULT CURRENT_DATE
);

INSERT INTO training_feedback (employee_id, score, comments)
VALUES (123, 5, 'SQL 학습 참여도가 높았습니다.');

SELECT feedback_id, employee_id, score, comments, created_at
FROM training_feedback
WHERE employee_id = 123
ORDER BY feedback_id;
