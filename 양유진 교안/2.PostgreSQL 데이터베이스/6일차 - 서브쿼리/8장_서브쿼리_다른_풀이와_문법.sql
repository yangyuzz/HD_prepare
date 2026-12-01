-- ============================================================================
-- PostgreSQL 8장 서브쿼리 | 다른 풀이와 문법
-- ============================================================================
-- hd 데이터베이스에 hd_sample_data.sql을 적재한 뒤 실행한다.
-- 앞의 문항 번호는 모범답안과 같다. 특정 문법이 지정된 문제는 모범답안의 문법을 따른다.
-- 먼저 결과를 비교해 보고, 각 쿼리가 어떤 조건에서 같은 결과를 내는지 살펴본다.

-- 실습 07 · 파생 테이블의 WHERE를 HAVING으로
-- 집계 결과를 바로 거르려면 GROUP BY 뒤에 HAVING을 쓴다. 이 문항의 모범답안은 FROM 서브쿼리 구조를 보여 준다.

SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 10
ORDER BY department_id;
-- 결과 확인  40번 16명, 50번 11명

-- 복습 02 · 평균을 한 행으로 만든 뒤 CROSS JOIN
-- 전체 평균을 담은 한 행을 각 직원 행에 붙인다. 직원 급여와 전체 평균을 나란히 다뤄야 할 때 읽기 쉽다.

SELECT e.employee_id, e.first_name, e.salary
FROM employees AS e
CROSS JOIN (
    SELECT AVG(salary) AS company_avg
    FROM employees
) AS a
WHERE e.salary > a.company_avg
ORDER BY e.employee_id;
-- 결과 확인  28행

-- 복습 04 · IN을 = ANY로
-- = ANY는 목록에 같은 값이 하나라도 있는지 검사한다. 이 예제의 IN과 같은 조건이다.

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id = ANY (
    SELECT department_id
    FROM departments
    WHERE location_id = 2
)
ORDER BY employee_id;
-- 결과 확인  27행

-- 복습 05 · > ANY와 MIN 비교
-- 기준 목록에 값이 있고 NULL이 없으면 목록 중 하나보다 큰지 최솟값으로 확인할 수 있다. 실습 16에도 적용된다.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MIN(salary)
    FROM employees
    WHERE job_id = 'SALES'
);
-- 결과 확인  57명

-- 복습 06 · > ALL과 MAX 비교
-- 기준 목록에 값이 있고 NULL이 없으면 모두보다 큰지 최댓값으로 확인할 수 있다. 실습 17에도 적용된다.
-- 목록이 비면 ANY는 FALSE, ALL은 TRUE다. MIN과 MAX는 NULL을 반환한다.
-- 기준 목록에 NULL이 있으면 불리언 결과가 달라질 수 있다.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MAX(salary)
    FROM employees
    WHERE job_id = 'SALES'
);
-- 결과 확인  25명

-- 과제 03 · FETCH FIRST WITH TIES로 공동 1위 포함
-- 급여만 기준으로 1위와 동점인 직원을 모두 뽑는다. 사번 정렬은 바깥에서 적용해 동점 기준을 급여로 유지한다. PostgreSQL 13 이상에서 실행한다.

SELECT t.employee_id, t.first_name, t.salary
FROM (
    SELECT employee_id, first_name, salary
    FROM employees
    WHERE job_id = 'DEV'
      AND salary IS NOT NULL
    ORDER BY salary DESC
    FETCH FIRST 1 ROW WITH TIES
) AS t
ORDER BY t.employee_id;
-- 결과 확인  124번 민지, 146번 준혁

-- 과제 06 · EXCEPT로 참여 직원 집합 빼기
-- 전체 직원 집합에서 프로젝트 참여 직원 집합을 뺀다. 참여 기록이 여러 건인 직원도 집합 연산에서 한 번만 고려된다.

SELECT employee_id, first_name
FROM employees
EXCEPT
SELECT e.employee_id, e.first_name
FROM employees AS e
JOIN employee_projects AS ep ON ep.employee_id = e.employee_id
ORDER BY employee_id;
-- 결과 확인  10행

-- 과제 07 · LEFT JOIN과 IS NULL로 연결되지 않은 행 찾기
-- 모든 부서를 남기는 LEFT JOIN을 사용한다. 매칭되지 않은 부서는 직원 쪽 사번이 NULL로 표시된다.

SELECT d.department_id, d.department_name
FROM departments AS d
LEFT JOIN employees AS e ON e.department_id = d.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;
-- 결과 확인  90번 신사업기획팀

-- 과제 15 · WITH로 집계와 필터에 이름 붙이기
-- WITH 절에서 단계별 결과에 이름을 붙인다. 먼저 부서별 평균을 계산하고, 그 결과에서 조건을 만족하는 부서만 남긴다.

WITH department_averages AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
),
filtered_departments AS (
    SELECT department_id, avg_salary
    FROM department_averages
    WHERE avg_salary > 5000000
)
SELECT department_id, ROUND(avg_salary, 0) AS avg_salary
FROM filtered_departments
ORDER BY filtered_departments.avg_salary DESC, department_id;
-- 결과 확인  10번, 40번, 50번, 70번 순서

-- PostgreSQL 공식 문서
-- https://www.postgresql.org/docs/18/functions-subquery.html
-- https://www.postgresql.org/docs/18/sql-select.html
