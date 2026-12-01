-- PostgreSQL 9장 · CTE와 WITH 문 · 과제 자가점검
-- hd 데이터베이스에서 먼저 문제를 풀고, 내 결과를 아래 모범 SQL과 비교하세요.
-- WITH부터 끝의 SELECT까지 하나의 문장으로 실행하세요. ①·②가 있으면 각각 실행하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다. … 표시가 있는 표는 일부 행입니다.


-- 과제-01 | 재직 직원 고액 급여 목록
-- 확인할 점 · CTE에서 재직 직원을 고르고, 바깥 쿼리에서 급여 700만 원 이상인 사람만 추립니다.

-- 모범 SQL
WITH active_employees AS (
    SELECT employee_id, first_name, salary
    FROM employees
    WHERE employment_status = '재직'
)
SELECT employee_id, first_name, salary
FROM active_employees
WHERE salary >= 7000000
ORDER BY salary DESC, employee_id;

-- 예상 결과
-- 전체 9행
-- employee_id | first_name | salary
-- ------------+------------+---------
-- 100         | 민수         | 13300000
-- 101         | 서연         | 8200000
-- 102         | 지훈         | 8000000
-- 104         | 현우         | 8000000
-- 106         | 도윤         | 7900000
-- 108         | 준호         | 7900000
-- …

-- 과제-02 | 직무별 평균급여와 직무 이름
-- 확인할 점 · job_id별로 평균급여를 구한 뒤 jobs와 연결합니다. 직무명이 출력되는지 확인합니다.

-- 모범 SQL
WITH job_salary AS (
    SELECT job_id, ROUND(AVG(salary),0) AS avg_salary
    FROM employees
    GROUP BY job_id
)
SELECT j.job_title, js.avg_salary
FROM job_salary js
JOIN jobs j ON j.job_id = js.job_id
WHERE js.avg_salary >= 5000000
ORDER BY js.avg_salary DESC, j.job_id;

-- 예상 결과
-- 전체 4행
-- job_title | avg_salary
-- ----------+-----------
-- 대표이사      | 13300000
-- 팀장        | 7900000
-- 소프트웨어 개발자 | 5892857
-- 데이터 분석가   | 5355556

-- 과제-03 | 두 CTE: 평균보다 직원이 많은 부서 이름
-- 확인할 점 · 부서별 직원 수를 먼저 구해 평균을 계산합니다. 평균보다 직원 수가 많은 부서만 부서번호 순으로 확인합니다.

-- 모범 SQL
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
),
base AS (
    SELECT AVG(staff_count) AS avg_staff
    FROM dept_counts
)
SELECT d.department_name, dc.staff_count
FROM dept_counts dc
JOIN departments d ON dc.department_id = d.department_id
WHERE dc.staff_count > (SELECT avg_staff FROM base)
ORDER BY d.department_id;

-- 예상 결과
-- 전체 3행
-- department_name | staff_count
-- ----------------+------------
-- 개발팀             | 16
-- 데이터분석팀          | 11
-- 영업팀             | 9

-- 과제-04 | 프로젝트 4건 이상 참여 직원
-- 확인할 점 · 직원별 참여 건수를 집계하고 4건 이상으로 제한합니다. 참여 건수가 같으면 사번으로 순서가 결정됩니다.

-- 모범 SQL
WITH participation AS (
    SELECT employee_id, COUNT(*) AS project_count
    FROM employee_projects
    GROUP BY employee_id
)
SELECT e.employee_id, e.first_name, p.project_count
FROM participation p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.project_count >= 4
ORDER BY p.project_count DESC, e.employee_id;

-- 예상 결과
-- 전체 5행
-- employee_id | first_name | project_count
-- ------------+------------+--------------
-- 123         | 시우         | 8
-- 124         | 민지         | 5
-- 138         | 주원         | 5
-- 139         | 혜원         | 5
-- 140         | 연우         | 5

-- 과제-05 | 단계별 조회: 부서별 직원 수로 필터링
-- 확인할 점 · 먼저 전체 부서별 인원을 확인합니다. 두 번째 문장에서 7명 이상을 적용한 결과와 비교합니다.

-- 모범 SQL
-- ① 중간 집계 검증
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
ORDER BY department_id;

-- ② 필터 적용 (CTE를 새 SQL에서 다시 작성)
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
WHERE staff_count >= 7
ORDER BY department_id;

-- 예상 결과
-- 1번째 SELECT 결과
-- 전체 8행
-- department_id | staff_count
-- --------------+------------
-- 10            | 6
-- 20            | 6
-- 30            | 6
-- 40            | 16
-- 50            | 11
-- 60            | 9
-- …
-- 2번째 SELECT 결과
-- 전체 4행
-- department_id | staff_count
-- --------------+------------
-- 40            | 16
-- 50            | 11
-- 60            | 9
-- 70            | 7
