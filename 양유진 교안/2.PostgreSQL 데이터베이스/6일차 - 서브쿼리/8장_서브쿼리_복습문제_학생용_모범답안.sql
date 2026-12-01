-- ============================================================================
-- PostgreSQL 8장 서브쿼리 | 복습문제 | 학생용 모범답안
-- 15문항 · UTF-8
-- ============================================================================
-- hd 데이터베이스에 hd_sample_data.sql을 적재한 뒤 실행한다.
-- DBeaver에서는 원하는 SQL 문장에 커서를 두고 Ctrl+Enter를 누른다.
-- 결과 확인은 초기 hd 샘플 데이터 기준이다. 실행 가능한 문장은 모두 SELECT다.

-- [복습 01] 평균값 계산
-- 문제  회사 전체 직원의 평균 급여를 소수점 두 자리까지 조회하시오.
-- 풀이  집계 결과는 단일 값이다.

SELECT ROUND(AVG(salary), 2) AS avg_salary FROM employees;
-- 결과 확인  1행 · avg_salary = 5,110,144.93

-- [복습 02] 평균 초과 직원
-- 문제  전체 평균 급여보다 급여가 높은 직원을 사번 순으로 조회하시오. (사번·이름·급여)
-- 풀이  WHERE 서브쿼리와 단일 값을 비교한다.

SELECT employee_id, first_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY employee_id;
-- 결과 확인  28행 중 앞 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- [복습 03] 최고 급여자
-- 문제  급여가 전체 직원 중 가장 높은 직원의 사번·이름·급여를 조회하시오.
-- 풀이  MAX로 최고 급여 한 값을 구한다. 같은 급여를 받은 직원이 여러 명이면 모두 조회한다.

SELECT employee_id, first_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees);
-- 결과 확인  1행 · employee_id = 100, first_name = 민수, salary = 13300000

-- [복습 04] 다중 행에 = 오류 수정
-- 문제  다음 요구를 오류 없이 수행하시오: 판교(location_id=2) 부서의 직원 사번·이름·부서번호 조회. 서브쿼리에 IN을 사용하시오.
-- 풀이  판교의 부서 목록은 2행이므로 = 대신 IN을 사용한다.

SELECT employee_id, first_name, department_id FROM employees
WHERE department_id IN (SELECT department_id FROM departments WHERE location_id = 2)
ORDER BY employee_id;
-- 결과 확인  27행 중 앞 3행
-- employee_id | first_name | department_id
-- 104 | 현우 | 40
-- 105 | 지은 | 50
-- 123 | 시우 | 40

-- [복습 05] ANY 적용
-- 문제  영업 담당자의 급여 중 하나보다 큰 급여를 받는 직원이 몇 명인지 ANY로 구하시오.
-- 풀이  하나라도 큰 관계가 성립하면 된다.

SELECT COUNT(*) AS employee_count FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE job_id = 'SALES');
-- 결과 확인  1행 · employee_count = 57

-- [복습 06] ALL 적용
-- 문제  영업 담당자 모두보다 급여가 높은 직원 수를 ALL로 구하시오.
-- 풀이  모든 영업 급여를 초과해야 한다.

SELECT COUNT(*) AS employee_count FROM employees
WHERE salary > ALL (SELECT salary FROM employees WHERE job_id = 'SALES');
-- 결과 확인  1행 · employee_count = 25

-- [복습 07] IN 포함 검사
-- 문제  프로젝트에 한 번이라도 참여한 직원의 사번·이름을 IN으로 조회하시오.
-- 풀이  참여기록의 사번 목록을 활용한다.

SELECT employee_id, first_name FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id;
-- 결과 확인  59행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- [복습 08] NOT IN과 NULL
-- 문제  직원이 없는 부서를 NOT IN으로 찾으시오. NULL 때문에 결과가 사라지지 않게 작성하시오.
-- 풀이  내부 목록에서 NULL을 제외한다.

SELECT department_id, department_name FROM departments
WHERE department_id NOT IN (
    SELECT department_id FROM employees WHERE department_id IS NOT NULL
)
ORDER BY department_id;
-- 결과 확인  1행 · department_id = 90, department_name = 신사업기획팀

-- [복습 09] EXISTS 독립 존재 검사
-- 문제  90번 부서가 데이터베이스에 존재하는지 EXISTS로 TRUE/FALSE를 조회하시오.
-- 풀이  안쪽 쿼리는 독립적으로 실행 가능하다.

SELECT EXISTS (SELECT 1 FROM departments WHERE department_id = 90) AS exists_dept;
-- 결과 확인  1행 · exists_dept = TRUE

-- [복습 10] NOT EXISTS 독립 존재 검사
-- 문제  999번 부서가 없는지를 NOT EXISTS로 TRUE/FALSE를 조회하시오.
-- 풀이  안쪽이 0행이면 NOT EXISTS는 TRUE다.

SELECT NOT EXISTS (SELECT 1 FROM departments WHERE department_id = 999) AS missing_dept;
-- 결과 확인  1행 · missing_dept = TRUE

-- [복습 11] FROM 파생 테이블
-- 문제  부서별 평균 급여를 구한 뒤, 평균이 600만 원 초과인 부서번호와 평균 급여를 조회하시오. FROM 서브쿼리를 사용하시오.
-- 풀이  안쪽 집계에 t라는 이름을 붙인다. 바깥 WHERE에서 반올림 전 평균을 비교한 뒤 출력할 때 반올림한다.

SELECT t.department_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) AS t
WHERE t.avg_salary > 6000000
ORDER BY t.department_id;
-- 결과 확인  1행 · department_id = 10, avg_salary = 6,133,333

-- [복습 12] SELECT 스칼라
-- 문제  사번 100~102 직원의 급여 옆에 전체 평균 급여를 하나의 열로 추가하시오.
-- 풀이  스칼라 결과가 각 행에 같은 값으로 표시된다.

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS company_avg
FROM employees
WHERE employee_id BETWEEN 100 AND 102
ORDER BY employee_id;
-- 결과 확인  3행
-- employee_id | first_name | salary | company_avg
-- 100 | 민수 | 13300000 | 5,110,145
-- 101 | 서연 | 8200000 | 5,110,145
-- 102 | 지훈 | 8000000 | 5,110,145

-- [복습 13] 스칼라 0행
-- 문제  SELECT 절 안에 부서번호 999번의 부서명을 찾는 스칼라 서브쿼리를 넣고 결과를 확인하시오.
-- 풀이  0행을 반환하므로 NULL이다.

SELECT (SELECT department_name FROM departments WHERE department_id = 999) AS missing_dept_name;
-- 결과 확인  1행 · missing_dept_name = NULL

-- [복습 14] HAVING 집계 서브쿼리
-- 문제  부서별 평균 급여가 전체 직원 평균보다 높은 부서번호·평균 급여를 조회하시오. HAVING에 서브쿼리를 사용하시오.
-- 풀이  집계된 부서 결과를 단일 회사 평균과 비교한다.

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY department_id;
-- 결과 확인  3행
-- department_id | avg_salary
-- 10 | 6,133,333
-- 40 | 5,743,750
-- 50 | 5,381,818

-- [복습 15] JOIN과 IN의 행 수
-- 문제  JOIN 후 직원-프로젝트 참여 기록 수와 IN으로 조회한 고유 참여 직원 수를 각각 조회하시오.
-- 풀이  JOIN 결과에는 같은 직원이 여러 번 나타날 수 있다.

-- 1) JOIN으로 참여 기록 수 계산
SELECT COUNT(*) AS join_rows FROM employees e
JOIN employee_projects ep ON e.employee_id = ep.employee_id;
-- 결과 확인  1행 · join_rows = 102

-- 2) IN으로 고유 참여 직원 수 계산
SELECT COUNT(*) AS in_count FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects);
-- 결과 확인  1행 · in_count = 59
