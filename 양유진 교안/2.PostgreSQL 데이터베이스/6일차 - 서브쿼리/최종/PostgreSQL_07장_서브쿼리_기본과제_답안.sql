-- PostgreSQL 07장 | 서브쿼리 | 기본과제 모범답안
-- 교안: PostgreSQL_07장_서브쿼리.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 원본에 표시된 번호이며, 번호가 다른 경우 실제 슬라이드 위치를 함께 표시했습니다.
-- 집에서 복습한 뒤 제출하는 기본과제 15문항입니다.
-- 각 문항에서 SQL을 직접 작성한 뒤 예상 실행 결과와 비교하세요.

-- -----------------------------------------------------------------------------

-- [기본과제 01] MANAGER 평균 초과
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 06, 07, 11, 12쪽
-- 문제: MANAGER 직무의 평균 급여보다 급여가 높은 직원의 사번·이름·직무·급여를 조회하시오. 급여 높은 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, job_id, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees WHERE job_id = 'MANAGER')
ORDER BY salary DESC, employee_id;

-- 예상 실행 결과 | 총 4행 중 앞 3행
-- employee_id | first_name | job_id | salary
-- 100 | 민수 | CEO | 13300000
-- 101 | 서연 | MANAGER | 8200000
-- 102 | 지훈 | MANAGER | 8000000

-- 풀이 확인: 안쪽에서 MANAGER 평균 1개를 만든다.

-- -----------------------------------------------------------------------------

-- [기본과제 02] 평균 미만 직원 수
-- 교안에서 찾기: 교안 09쪽
-- 교안 설명: 05, 06, 07쪽
-- 문제: 전체 평균 급여보다 급여가 낮은 직원은 몇 명인지 서브쿼리로 조회하시오.

-- 모범답안

SELECT COUNT(*) AS below_avg
FROM employees WHERE salary < (SELECT AVG(salary) FROM employees);

-- 예상 실행 결과 | 총 1행
-- below_avg
-- 41

-- 풀이 확인: 반대 비교 < 사용.

-- -----------------------------------------------------------------------------

-- [기본과제 03] 개발 직무 최고 급여
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 11, 12쪽
-- 문제: DEV 직무에서 최고 급여와 같은 급여를 받는 직원의 사번·이름·급여를 조회하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE job_id = 'DEV' AND salary = (
    SELECT MAX(salary) FROM employees WHERE job_id = 'DEV'
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 2행
-- employee_id | first_name | salary
-- 124 | 민지 | 6800000
-- 146 | 준혁 | 6800000

-- 풀이 확인: 안쪽에서 DEV의 최고 급여를 구한다. 바깥에서도 직무를 DEV로 제한해 같은 최고 급여를 받은 두 직원이 모두 나온다.

-- 다른 풀이
-- FETCH FIRST WITH TIES로 공동 1위 포함. 급여만 기준으로 1위와 동점인 직원을 모두 뽑는다. 사번 정렬은 바깥에서 적용해 동점 기준을 급여로 유지한다. PostgreSQL 13 이상에서 실행한다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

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

-- -----------------------------------------------------------------------------

-- [기본과제 04] 서울 소재 부서 직원
-- 교안에서 찾기: 교안 18쪽
-- 교안 설명: 18, 19쪽
-- 문제: 도시(city)가 서울인 부서에 속한 직원 사번·이름·부서번호를 조회하시오. locations → departments를 안쪽에서 연결한 IN 서브쿼리를 사용하시오.

-- 모범답안

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id IN (
    SELECT d.department_id FROM departments d
    JOIN locations l ON d.location_id = l.location_id
    WHERE l.city = '서울'
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 34행 중 앞 3행
-- employee_id | first_name | department_id
-- 100 | 민수 | 10
-- 101 | 서연 | 10
-- 102 | 지훈 | 20

-- 풀이 확인: 독립형 서브쿼리 안에도 JOIN을 사용할 수 있다.

-- -----------------------------------------------------------------------------

-- [기본과제 05] 재직 중인 프로젝트 참여자
-- 교안에서 찾기: 교안 19쪽
-- 교안 설명: 18, 19쪽
-- 문제: 프로젝트 참여 경험이 있는 재직 직원의 사번·이름을 IN으로 조회하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees WHERE employment_status = '재직'
 AND employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 55행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- 풀이 확인: 상태 조건과 IN 목록 조건을 함께 사용한다.

-- -----------------------------------------------------------------------------

-- [기본과제 06] 프로젝트 미참여 직원
-- 교안에서 찾기: 교안 22쪽
-- 교안 설명: 20, 21, 22쪽
-- 문제: 프로젝트에 한 번도 참여하지 않은 직원의 사번·이름을 NOT IN으로 조회하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees
WHERE employee_id NOT IN (
    SELECT employee_id FROM employee_projects
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 10행 중 앞 3행
-- employee_id | first_name
-- 100 | 민수
-- 126 | 은우
-- 128 | 정우

-- 풀이 확인: employee_projects의 employee_id는 복합 기본 키에 포함되어 NULL이 들어갈 수 없다. 참여 사번 목록에 없는 직원만 남긴다.

-- 다른 풀이
-- EXCEPT로 참여 직원 집합 빼기. 전체 직원 집합에서 프로젝트 참여 직원 집합을 뺀다. 참여 기록이 여러 건인 직원도 집합 연산에서 한 번만 고려된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT employee_id, first_name
FROM employees
EXCEPT
SELECT e.employee_id, e.first_name
FROM employees AS e
JOIN employee_projects AS ep ON ep.employee_id = e.employee_id
ORDER BY employee_id;

-- -----------------------------------------------------------------------------

-- [기본과제 07] 직원 없는 부서
-- 교안에서 찾기: 교안 22쪽
-- 교안 설명: 20, 21, 22쪽
-- 문제: 직원이 없는 부서의 부서번호와 부서명을 NOT IN으로 조회하시오. NULL을 안전하게 처리하시오.

-- 모범답안

SELECT department_id, department_name FROM departments
WHERE department_id NOT IN (
    SELECT department_id FROM employees WHERE department_id IS NOT NULL
)
ORDER BY department_id;

-- 예상 실행 결과 | 총 1행
-- department_id | department_name
-- 90 | 신사업기획팀

-- 풀이 확인: NOT IN의 내부 NULL 제거가 필수다.

-- 다른 풀이
-- LEFT JOIN과 IS NULL로 연결되지 않은 행 찾기. 모든 부서를 남기는 LEFT JOIN을 사용한다. 매칭되지 않은 부서는 직원 쪽 사번이 NULL로 표시된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT d.department_id, d.department_name
FROM departments AS d
LEFT JOIN employees AS e ON e.department_id = d.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;

-- -----------------------------------------------------------------------------

-- [기본과제 08] ALL과 직무 필터
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: 영업직 전체 급여보다 높은 급여를 받는 직원 중 영업직이 아닌 직원 수를 ALL로 구하시오.

-- 모범답안

SELECT COUNT(*) AS non_sales_above_all_sales
FROM employees
WHERE job_id <> 'SALES'
  AND salary > ALL (SELECT salary FROM employees WHERE job_id = 'SALES');

-- 예상 실행 결과 | 총 1행
-- non_sales_above_all_sales
-- 25

-- 풀이 확인: 영업직 급여 모두를 넘겨야 하고 바깥에서 영업직 제외.

-- -----------------------------------------------------------------------------

-- [기본과제 09] ANY로 급여 범위 비교
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: DATA 직무 급여 중 하나보다 급여가 높은 직원 수를 ANY로 구하시오.

-- 모범답안

SELECT COUNT(*) AS higher_than_any_data FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE job_id = 'DATA');

-- 예상 실행 결과 | 총 1행
-- higher_than_any_data
-- 41

-- 풀이 확인: 급여가 DATA 직무의 급여 중 하나라도 넘으면 조건을 만족한다.

-- -----------------------------------------------------------------------------

-- [기본과제 10] 독립 EXISTS 진위값
-- 교안에서 찾기: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: 판교(location_id=2)에 부서가 하나라도 있는지 EXISTS로 TRUE/FALSE를 확인하시오.

-- 모범답안

SELECT EXISTS(SELECT 1 FROM departments WHERE location_id = 2) AS has_pangyo_department;

-- 예상 실행 결과 | 총 1행
-- has_pangyo_department
-- TRUE

-- 풀이 확인: 안쪽 결과에 행이 하나라도 있는가를 확인한다.

-- -----------------------------------------------------------------------------

-- [기본과제 11] 부서 직원 수 파생 테이블
-- 교안에서 찾기: 교안 27쪽 (슬라이드 26)
-- 교안 설명: 27, 28, 29쪽
-- 문제: 부서별 직원 수를 FROM 서브쿼리로 계산하고 인원 10명 이상인 부서번호·직원 수를 조회하시오.

-- 모범답안

SELECT t.department_id, t.headcount
FROM (
    SELECT department_id, COUNT(*) AS headcount
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS t
WHERE t.headcount >= 10
ORDER BY t.headcount DESC, t.department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | headcount
-- 40 | 16
-- 50 | 11

-- 풀이 확인: 집계 후 WHERE에서 계산된 headcount를 필터한다.

-- -----------------------------------------------------------------------------

-- [기본과제 12] 직무 평균급여 파생 테이블
-- 교안에서 찾기: 교안 29쪽 (슬라이드 28)
-- 교안 설명: 27, 28, 29쪽
-- 문제: 직무별 평균 급여를 계산한 파생 테이블에서 평균이 550만 원 이상인 직무와 평균 급여를 구하시오. 평균 높은 순 정렬.

-- 모범답안

SELECT t.job_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT job_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY job_id
) AS t
WHERE t.avg_salary >= 5500000
ORDER BY t.avg_salary DESC, t.job_id;

-- 예상 실행 결과 | 총 3행
-- job_id | avg_salary
-- CEO | 13300000
-- MANAGER | 7900000
-- DEV | 5892857

-- 풀이 확인: 안쪽 집계에서 직무별 평균을 구한다. 바깥에서 실제 평균으로 필터링하고 정렬한 뒤, 표시할 값만 반올림한다.

-- -----------------------------------------------------------------------------

-- [기본과제 13] 급여와 전체 평균 차이
-- 교안에서 찾기: 교안 31쪽 (슬라이드 30)
-- 교안 설명: 30, 31쪽
-- 문제: 급여 높은 직원 5명을 뽑아 사번·이름·급여·전체 평균·평균과의 차이를 표시하시오. SELECT 스칼라 서브쿼리를 사용하시오.

-- 모범답안

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS company_avg,
       ROUND(salary - (SELECT AVG(salary) FROM employees), 0) AS diff_from_avg
FROM employees
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행 중 앞 3행
-- employee_id | first_name | salary | company_avg | diff_from_avg
-- 100 | 민수 | 13300000 | 5110145 | 8189855
-- 101 | 서연 | 8200000 | 5110145 | 3089855
-- 102 | 지훈 | 8000000 | 5110145 | 2889855

-- 풀이 확인: 전체 평균 단일 값을 출력 컬럼과 계산식에서 활용한다.

-- -----------------------------------------------------------------------------

-- [기본과제 14] HAVING으로 부서 평균 비교
-- 교안에서 찾기: 교안 33쪽 (슬라이드 32)
-- 교안 설명: 08, 33쪽
-- 문제: 직원이 속한 부서 중 회사 전체 평균보다 평균 급여가 높은 부서를 조회하시오. 평균 높은 순으로 정렬하시오.

-- 모범답안

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY AVG(salary) DESC, department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818

-- 풀이 확인: 안쪽 회사 평균을 HAVING에 넣는다.

-- -----------------------------------------------------------------------------

-- [기본과제 15] 중첩 파생 테이블
-- 교안에서 찾기: 교안 38쪽 (슬라이드 36)
-- 교안 설명: 27, 28, 29, 37, 38쪽
-- 문제: 부서별 평균을 먼저 구하고 500만 원을 초과하는 부서만 남긴 뒤 평균 급여 높은 순으로 정렬하시오. FROM 서브쿼리 두 겹(t1,t2)을 사용하시오.

-- 모범답안

SELECT t2.department_id, ROUND(t2.avg_salary, 0) AS avg_salary
FROM (
    SELECT t1.department_id, t1.avg_salary
    FROM (
        SELECT department_id, AVG(salary) AS avg_salary
        FROM employees
        WHERE department_id IS NOT NULL
        GROUP BY department_id
    ) AS t1
    WHERE t1.avg_salary > 5000000
) AS t2
ORDER BY t2.avg_salary DESC, t2.department_id;

-- 예상 실행 결과 | 총 4행 중 앞 3행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818

-- 풀이 확인: t1은 부서별 평균 계산, t2는 500만 원 초과 필터링을 맡는다. 마지막 SELECT에서 평균으로 정렬하고 표시할 값만 반올림한다.

-- 다른 풀이
-- WITH로 집계와 필터에 이름 붙이기. WITH 절에서 단계별 결과에 이름을 붙인다. 먼저 부서별 평균을 계산하고, 그 결과에서 조건을 만족하는 부서만 남긴다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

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
