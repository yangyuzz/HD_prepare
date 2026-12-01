-- PostgreSQL 9장 · CTE와 WITH 문 · 복습 자가점검
-- hd 데이터베이스에서 먼저 문제를 풀고, 내 결과를 아래 모범 SQL과 비교하세요.
-- WITH부터 끝의 SELECT까지 하나의 문장으로 실행하세요. ①·②가 있으면 각각 실행하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다. … 표시가 있는 표는 일부 행입니다.


-- 복습-01 | WITH 기본: 급여 600만 원 이상 직원
-- 확인할 점 · 먼저 CTE에서 급여가 600만 원 이상인 직원을 고릅니다. 급여가 같으면 사번이 작은 직원이 먼저 나옵니다.

-- 모범 SQL
WITH high_salary AS (
    SELECT employee_id, first_name, salary
    FROM employees
    WHERE salary >= 6000000
)
SELECT employee_id, first_name, salary
FROM high_salary
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 결과
-- 전체 5행
-- employee_id | first_name | salary
-- ------------+------------+---------
-- 100         | 민수         | 13300000
-- 101         | 서연         | 8200000
-- 102         | 지훈         | 8000000
-- 104         | 현우         | 8000000
-- 106         | 도윤         | 7900000

-- 복습-02 | 집계 CTE: 직원 10명 이상인 부서
-- 확인할 점 · GROUP BY로 부서별 인원을 구한 뒤, 바깥 SELECT에서 10명 이상인 부서를 고릅니다.

-- 모범 SQL
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
WHERE staff_count >= 10
ORDER BY department_id;

-- 예상 결과
-- 전체 2행
-- department_id | staff_count
-- --------------+------------
-- 40            | 16
-- 50            | 11

-- 복습-03 | CTE + JOIN: 부서명과 평균급여
-- 확인할 점 · 부서번호로 집계 결과와 부서 테이블을 연결합니다. 부서명과 평균급여 두 열이 보여야 합니다.

-- 모범 SQL
WITH dept_salary AS (
    SELECT department_id, ROUND(AVG(salary),0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT d.department_name, ds.avg_salary
FROM dept_salary ds
JOIN departments d ON ds.department_id = d.department_id
WHERE ds.avg_salary >= 5000000
ORDER BY ds.avg_salary DESC, d.department_id;

-- 예상 결과
-- 전체 4행
-- department_name | avg_salary
-- ----------------+-----------
-- 경영지원팀           | 6133333
-- 개발팀             | 5743750
-- 데이터분석팀          | 5381818
-- 마케팅팀            | 5100000

-- 복습-04 | 두 개의 CTE 연결: 부서 직원 수 평균과 비교
-- 확인할 점 · 첫 CTE는 부서마다 한 행을, 둘째 CTE는 비교 기준인 평균 직원 수 한 값을 만듭니다. 평균과 같은 부서는 제외합니다.

-- 모범 SQL
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
),
baseline AS (
    SELECT AVG(staff_count) AS avg_staff
    FROM dept_counts
)
SELECT department_id, staff_count
FROM dept_counts
WHERE staff_count > (SELECT avg_staff FROM baseline)
ORDER BY staff_count DESC, department_id;

-- 예상 결과
-- 전체 3행
-- department_id | staff_count
-- --------------+------------
-- 40            | 16
-- 50            | 11
-- 60            | 9

-- 복습-05 | CTE 재사용: 부서별 평균급여의 최고·최저
-- 확인할 점 · 부서별 평균급여 중 최고값과 최저값을 구한 다음 각각 원 단위로 반올림합니다.

-- 모범 SQL
WITH dept_stats AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT ROUND((SELECT MAX(avg_salary) FROM dept_stats),0) AS highest_avg,
       ROUND((SELECT MIN(avg_salary) FROM dept_stats),0) AS lowest_avg;

-- 예상 결과
-- 전체 1행
-- highest_avg | lowest_avg
-- ------------+-----------
-- 6133333     | 4216667
