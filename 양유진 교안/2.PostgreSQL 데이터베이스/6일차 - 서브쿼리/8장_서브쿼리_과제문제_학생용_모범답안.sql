-- ============================================================================
-- PostgreSQL 8장 서브쿼리 | 과제문제 | 학생용 모범답안
-- 15문항 · UTF-8
-- ============================================================================
-- hd 데이터베이스에 hd_sample_data.sql을 적재한 뒤 실행한다.
-- DBeaver에서는 원하는 SQL 문장에 커서를 두고 Ctrl+Enter를 누른다.
-- 결과 확인은 초기 hd 샘플 데이터 기준이다. 실행 가능한 문장은 모두 SELECT다.

-- [과제 01] MANAGER 평균 초과
-- 문제  MANAGER 직무의 평균 급여보다 급여가 높은 직원의 사번·이름·직무·급여를 조회하시오. 급여 높은 순으로 정렬하시오.
-- 풀이  안쪽에서 MANAGER 평균 1개를 만든다.

SELECT employee_id, first_name, job_id, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees WHERE job_id = 'MANAGER')
ORDER BY salary DESC, employee_id;
-- 결과 확인  4행 중 앞 3행
-- employee_id | first_name | job_id | salary
-- 100 | 민수 | CEO | 13300000
-- 101 | 서연 | MANAGER | 8200000
-- 102 | 지훈 | MANAGER | 8000000

-- [과제 02] 평균 미만 직원 수
-- 문제  전체 평균 급여보다 급여가 낮은 직원은 몇 명인지 서브쿼리로 조회하시오.
-- 풀이  반대 비교 < 사용.

SELECT COUNT(*) AS below_avg
FROM employees WHERE salary < (SELECT AVG(salary) FROM employees);
-- 결과 확인  1행 · below_avg = 41

-- [과제 03] 개발 직무 최고 급여
-- 문제  DEV 직무에서 최고 급여와 같은 급여를 받는 직원의 사번·이름·급여를 조회하시오.
-- 풀이  안쪽에서 DEV의 최고 급여를 구한다. 바깥에서도 직무를 DEV로 제한해 같은 최고 급여를 받은 두 직원이 모두 나온다.

SELECT employee_id, first_name, salary
FROM employees
WHERE job_id = 'DEV' AND salary = (
    SELECT MAX(salary) FROM employees WHERE job_id = 'DEV'
)
ORDER BY employee_id;
-- 결과 확인  2행
-- employee_id | first_name | salary
-- 124 | 민지 | 6800000
-- 146 | 준혁 | 6800000

-- [과제 04] 서울 소재 부서 직원
-- 문제  도시(city)가 서울인 부서에 속한 직원 사번·이름·부서번호를 조회하시오. locations → departments를 안쪽에서 연결한 IN 서브쿼리를 사용하시오.
-- 풀이  독립형 서브쿼리 안에도 JOIN을 사용할 수 있다.

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id IN (
    SELECT d.department_id FROM departments d
    JOIN locations l ON d.location_id = l.location_id
    WHERE l.city = '서울'
)
ORDER BY employee_id;
-- 결과 확인  34행 중 앞 3행
-- employee_id | first_name | department_id
-- 100 | 민수 | 10
-- 101 | 서연 | 10
-- 102 | 지훈 | 20

-- [과제 05] 재직 중인 프로젝트 참여자
-- 문제  프로젝트 참여 경험이 있는 재직 직원의 사번·이름을 IN으로 조회하시오.
-- 풀이  상태 조건과 IN 목록 조건을 함께 사용한다.

SELECT employee_id, first_name
FROM employees WHERE employment_status = '재직'
 AND employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id;
-- 결과 확인  55행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- [과제 06] 프로젝트 미참여 직원
-- 문제  프로젝트에 한 번도 참여하지 않은 직원의 사번·이름을 NOT IN으로 조회하시오.
-- 풀이  employee_projects의 employee_id는 복합 기본 키에 포함되어 NULL이 들어갈 수 없다. 참여 사번 목록에 없는 직원만 남긴다.

SELECT employee_id, first_name
FROM employees
WHERE employee_id NOT IN (
    SELECT employee_id FROM employee_projects
)
ORDER BY employee_id;
-- 결과 확인  10행 중 앞 3행
-- employee_id | first_name
-- 100 | 민수
-- 126 | 은우
-- 128 | 정우

-- [과제 07] 직원 없는 부서
-- 문제  직원이 없는 부서의 부서번호와 부서명을 NOT IN으로 조회하시오. NULL을 안전하게 처리하시오.
-- 풀이  NOT IN의 내부 NULL 제거가 필수다.

SELECT department_id, department_name FROM departments
WHERE department_id NOT IN (
    SELECT department_id FROM employees WHERE department_id IS NOT NULL
)
ORDER BY department_id;
-- 결과 확인  1행 · department_id = 90, department_name = 신사업기획팀

-- [과제 08] ALL과 직무 필터
-- 문제  영업직 전체 급여보다 높은 급여를 받는 직원 중 영업직이 아닌 직원 수를 ALL로 구하시오.
-- 풀이  영업직 급여 모두를 넘겨야 하고 바깥에서 영업직 제외.

SELECT COUNT(*) AS non_sales_above_all_sales
FROM employees
WHERE job_id <> 'SALES'
  AND salary > ALL (SELECT salary FROM employees WHERE job_id = 'SALES');
-- 결과 확인  1행 · non_sales_above_all_sales = 25

-- [과제 09] ANY로 급여 범위 비교
-- 문제  DATA 직무 급여 중 하나보다 급여가 높은 직원 수를 ANY로 구하시오.
-- 풀이  급여가 DATA 직무의 급여 중 하나라도 넘으면 조건을 만족한다.

SELECT COUNT(*) AS higher_than_any_data FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE job_id = 'DATA');
-- 결과 확인  1행 · higher_than_any_data = 41

-- [과제 10] 독립 EXISTS 진위값
-- 문제  판교(location_id=2)에 부서가 하나라도 있는지 EXISTS로 TRUE/FALSE를 확인하시오.
-- 풀이  안쪽 결과에 행이 하나라도 있는가를 확인한다.

SELECT EXISTS(SELECT 1 FROM departments WHERE location_id = 2) AS has_pangyo_department;
-- 결과 확인  1행 · has_pangyo_department = TRUE

-- [과제 11] 부서 직원 수 파생 테이블
-- 문제  부서별 직원 수를 FROM 서브쿼리로 계산하고 인원 10명 이상인 부서번호·직원 수를 조회하시오.
-- 풀이  집계 후 WHERE에서 계산된 headcount를 필터한다.

SELECT t.department_id, t.headcount
FROM (
    SELECT department_id, COUNT(*) AS headcount
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS t
WHERE t.headcount >= 10
ORDER BY t.headcount DESC, t.department_id;
-- 결과 확인  2행
-- department_id | headcount
-- 40 | 16
-- 50 | 11

-- [과제 12] 직무 평균급여 파생 테이블
-- 문제  직무별 평균 급여를 계산한 파생 테이블에서 평균이 550만 원 이상인 직무와 평균 급여를 구하시오. 평균 높은 순 정렬.
-- 풀이  안쪽 집계에서 직무별 평균을 구한다. 바깥에서 실제 평균으로 필터링하고 정렬한 뒤, 표시할 값만 반올림한다.

SELECT t.job_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT job_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY job_id
) AS t
WHERE t.avg_salary >= 5500000
ORDER BY t.avg_salary DESC, t.job_id;
-- 결과 확인  3행
-- job_id | avg_salary
-- CEO | 13,300,000
-- MANAGER | 7,900,000
-- DEV | 5,892,857

-- [과제 13] 급여와 전체 평균 차이
-- 문제  급여 높은 직원 5명을 뽑아 사번·이름·급여·전체 평균·평균과의 차이를 표시하시오. SELECT 스칼라 서브쿼리를 사용하시오.
-- 풀이  전체 평균 단일 값을 출력 컬럼과 계산식에서 활용한다.

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS company_avg,
       ROUND(salary - (SELECT AVG(salary) FROM employees), 0) AS diff_from_avg
FROM employees
ORDER BY salary DESC, employee_id
LIMIT 5;
-- 결과 확인  5행 중 앞 3행
-- employee_id | first_name | salary | company_avg | diff_from_avg
-- 100 | 민수 | 13300000 | 5,110,145 | 8,189,855
-- 101 | 서연 | 8200000 | 5,110,145 | 3,089,855
-- 102 | 지훈 | 8000000 | 5,110,145 | 2,889,855

-- [과제 14] HAVING으로 부서 평균 비교
-- 문제  직원이 속한 부서 중 회사 전체 평균보다 평균 급여가 높은 부서를 조회하시오. 평균 높은 순으로 정렬하시오.
-- 풀이  안쪽 회사 평균을 HAVING에 넣는다.

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY AVG(salary) DESC, department_id;
-- 결과 확인  3행
-- department_id | avg_salary
-- 10 | 6,133,333
-- 40 | 5,743,750
-- 50 | 5,381,818

-- [과제 15] 중첩 파생 테이블
-- 문제  부서별 평균을 먼저 구하고 500만 원을 초과하는 부서만 남긴 뒤 평균 급여 높은 순으로 정렬하시오. FROM 서브쿼리 두 겹(t1,t2)을 사용하시오.
-- 풀이  t1은 부서별 평균 계산, t2는 500만 원 초과 필터링을 맡는다. 마지막 SELECT에서 평균으로 정렬하고 표시할 값만 반올림한다.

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
-- 결과 확인  4행 중 앞 3행
-- department_id | avg_salary
-- 10 | 6,133,333
-- 40 | 5,743,750
-- 50 | 5,381,818
