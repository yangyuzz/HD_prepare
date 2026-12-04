-- PostgreSQL 07장 | 서브쿼리 | 실습 모범답안
-- 교안: PostgreSQL_07장_서브쿼리.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 원본에 표시된 번호이며, 번호가 다른 경우 실제 슬라이드 위치를 함께 표시했습니다.
-- 수업 후 혼자 푸는 실습 23문항입니다.
-- 각 문항에서 SQL을 직접 작성한 뒤 예상 실행 결과와 비교하세요.

-- -----------------------------------------------------------------------------

-- [실습 01] 평균값 계산
-- 교안에서 찾기: 교안 06쪽
-- 교안 설명: 05, 06, 07쪽
-- 문제: 회사 전체 직원의 평균 급여를 소수점 두 자리까지 조회하시오.

-- 모범답안

SELECT ROUND(AVG(salary), 2) AS avg_salary FROM employees;

-- 예상 실행 결과 | 총 1행
-- avg_salary
-- 5110144.93

-- 풀이 확인: 집계 결과는 단일 값이다.

-- -----------------------------------------------------------------------------

-- [실습 02] 평균 초과 직원
-- 교안에서 찾기: 교안 09쪽
-- 교안 설명: 05, 06, 07, 09쪽
-- 문제: 전체 평균 급여보다 급여가 높은 직원을 사번 순으로 조회하시오. (사번·이름·급여)

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 28행 중 앞 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 풀이 확인: WHERE 서브쿼리와 단일 값을 비교한다.

-- 다른 풀이
-- 평균을 한 행으로 만든 뒤 CROSS JOIN. 전체 평균을 담은 한 행을 각 직원 행에 붙인다. 직원 급여와 전체 평균을 나란히 다뤄야 할 때 읽기 쉽다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT e.employee_id, e.first_name, e.salary
FROM employees AS e
CROSS JOIN (
    SELECT AVG(salary) AS company_avg
    FROM employees
) AS a
WHERE e.salary > a.company_avg
ORDER BY e.employee_id;

-- -----------------------------------------------------------------------------

-- [실습 03] 최고 급여자
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 11, 12쪽
-- 문제: 전체 직원 중 공동 최고 급여자를 모두 찾아 사번·이름·급여를 사번 오름차순으로 조회하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000

-- 풀이 확인: MAX로 최고 급여 한 값을 구한다. 같은 급여를 받은 직원이 여러 명이면 모두 조회한다.

-- -----------------------------------------------------------------------------

-- [실습 04] 다중 행에 = 오류 수정
-- 교안에서 찾기: 교안 13쪽
-- 교안 설명: 13, 14, 15쪽
-- 문제: 판교(location_id = 2) 부서의 직원 사번·이름·부서번호를 사번 오름차순으로 조회하시오. 내부 SELECT가 반환하는 부서ID가 여러 개일 수 있으므로 IN을 사용하시오.

-- 모범답안

SELECT employee_id, first_name, department_id FROM employees
WHERE department_id IN (SELECT department_id FROM departments WHERE location_id = 2)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 27행 중 앞 3행
-- employee_id | first_name | department_id
-- 104 | 현우 | 40
-- 105 | 지은 | 50
-- 123 | 시우 | 40

-- 풀이 확인: 판교의 부서 목록은 2행이므로 = 대신 IN을 사용한다.

-- 다른 풀이
-- IN을 = ANY로. = ANY는 목록에 같은 값이 하나라도 있는지 검사한다. 이 예제의 IN과 같은 조건이다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id = ANY (
    SELECT department_id
    FROM departments
    WHERE location_id = 2
)
ORDER BY employee_id;

-- -----------------------------------------------------------------------------

-- [실습 05] ANY 적용
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: 영업 담당자의 급여 중 하나보다 큰 급여를 받는 직원이 몇 명인지 ANY로 구하시오.

-- 모범답안

SELECT COUNT(*) AS employee_count FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE job_id = 'SALES');

-- 예상 실행 결과 | 총 1행
-- employee_count
-- 57

-- 풀이 확인: 하나라도 큰 관계가 성립하면 된다.

-- 다른 풀이
-- > ANY와 MIN 비교. 기준 목록에 값이 있고 NULL이 없으면 목록 중 하나보다 큰지 최솟값으로 확인할 수 있다. 실습 16에도 적용된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MIN(salary)
    FROM employees
    WHERE job_id = 'SALES'
);

-- -----------------------------------------------------------------------------

-- [실습 06] ALL 적용
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: 영업 담당자 모두보다 급여가 높은 직원 수를 ALL로 구하시오.

-- 모범답안

SELECT COUNT(*) AS employee_count FROM employees
WHERE salary > ALL (SELECT salary FROM employees WHERE job_id = 'SALES');

-- 예상 실행 결과 | 총 1행
-- employee_count
-- 25

-- 풀이 확인: 모든 영업 급여를 초과해야 한다.

-- 다른 풀이
-- > ALL과 MAX 비교. 기준 목록에 값이 있고 NULL이 없으면 모두보다 큰지 최댓값으로 확인할 수 있다. 실습 17에도 적용된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MAX(salary)
    FROM employees
    WHERE job_id = 'SALES'
);

-- -----------------------------------------------------------------------------

-- [실습 07] IN 포함 검사
-- 교안에서 찾기: 교안 19쪽
-- 교안 설명: 18, 19쪽
-- 문제: 프로젝트에 한 번이라도 참여한 직원의 사번·이름을 IN으로 조회하시오.

-- 모범답안

SELECT employee_id, first_name FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 59행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- 풀이 확인: 참여기록의 사번 목록을 활용한다.

-- -----------------------------------------------------------------------------

-- [실습 08] NOT IN과 NULL
-- 교안에서 찾기: 교안 22쪽
-- 교안 설명: 20, 21, 22쪽
-- 문제: 직원이 없는 부서를 NOT IN으로 찾으시오. NULL 때문에 결과가 사라지지 않게 작성하시오.

-- 모범답안

SELECT department_id, department_name FROM departments
WHERE department_id NOT IN (
    SELECT department_id FROM employees WHERE department_id IS NOT NULL
)
ORDER BY department_id;

-- 예상 실행 결과 | 총 1행
-- department_id | department_name
-- 90 | 신사업기획팀

-- 풀이 확인: 내부 목록에서 NULL을 제외한다.

-- 다른 풀이
-- LEFT JOIN 후 직원 사번이 NULL인 부서를 남기면 같은 목록을 얻는다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT d.department_id, d.department_name
FROM departments AS d
LEFT JOIN employees AS e ON e.department_id = d.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;

-- -----------------------------------------------------------------------------

-- [실습 09] EXISTS 독립 존재 검사
-- 교안에서 찾기: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: 90번 부서가 데이터베이스에 존재하는지 EXISTS로 TRUE/FALSE를 조회하시오.

-- 모범답안

SELECT EXISTS (SELECT 1 FROM departments WHERE department_id = 90) AS exists_dept;

-- 예상 실행 결과 | 총 1행
-- exists_dept
-- TRUE

-- 풀이 확인: 안쪽 쿼리는 독립적으로 실행 가능하다.

-- -----------------------------------------------------------------------------

-- [실습 10] NOT EXISTS 독립 존재 검사
-- 교안에서 찾기: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: 999번 부서가 없는지 NOT EXISTS로 확인하시오. 결과를 missing_dept 열의 TRUE 또는 FALSE로 표시하시오.

-- 모범답안

SELECT NOT EXISTS (SELECT 1 FROM departments WHERE department_id = 999) AS missing_dept;

-- 예상 실행 결과 | 총 1행
-- missing_dept
-- TRUE

-- 풀이 확인: 안쪽이 0행이면 NOT EXISTS는 TRUE다.

-- -----------------------------------------------------------------------------

-- [실습 11] FROM 파생 테이블
-- 교안에서 찾기: 교안 29쪽 (슬라이드 28)
-- 교안 설명: 27, 28, 29쪽
-- 문제: FROM 서브쿼리에서 부서별 평균을 구한 뒤, 평균이 600만 원을 초과하는 부서의 부서번호와 평균 급여를 부서ID 오름차순으로 조회하시오. 비교는 반올림 전에 하고 평균 급여는 원 단위로 표시하시오.

-- 모범답안

SELECT t.department_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) AS t
WHERE t.avg_salary > 6000000
ORDER BY t.department_id;

-- 예상 실행 결과 | 총 1행
-- department_id | avg_salary
-- 10 | 6133333

-- 풀이 확인: 안쪽 집계에 t라는 이름을 붙인다. 바깥 WHERE에서 반올림 전 평균을 비교한 뒤 출력할 때 반올림한다.

-- -----------------------------------------------------------------------------

-- [실습 12] SELECT 스칼라
-- 교안에서 찾기: 교안 31쪽 (슬라이드 30)
-- 교안 설명: 30, 31쪽
-- 문제: 사번 100~102 직원의 급여 옆에 전체 평균 급여를 하나의 열로 추가하시오.

-- 모범답안

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS company_avg
FROM employees
WHERE employee_id BETWEEN 100 AND 102
ORDER BY employee_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | first_name | salary | company_avg
-- 100 | 민수 | 13300000 | 5110145
-- 101 | 서연 | 8200000 | 5110145
-- 102 | 지훈 | 8000000 | 5110145

-- 풀이 확인: 스칼라 결과가 각 행에 같은 값으로 표시된다.

-- -----------------------------------------------------------------------------

-- [실습 13] 스칼라 0행
-- 교안에서 찾기: 교안 32쪽 (슬라이드 31)
-- 교안 설명: 30, 32쪽
-- 문제: SELECT 절 안에 부서번호 999번의 부서명을 찾는 스칼라 서브쿼리를 넣고 결과를 확인하시오.

-- 모범답안

SELECT (SELECT department_name FROM departments WHERE department_id = 999) AS missing_dept_name;

-- 예상 실행 결과 | 총 1행
-- missing_dept_name
-- NULL

-- 풀이 확인: 0행을 반환하므로 NULL이다.

-- -----------------------------------------------------------------------------

-- [실습 14] HAVING 집계 서브쿼리
-- 교안에서 찾기: 교안 33쪽 (슬라이드 32)
-- 교안 설명: 08, 33쪽
-- 문제: 부서별 평균 급여가 전체 직원 평균보다 높은 부서번호·평균 급여를 조회하시오. HAVING에 서브쿼리를 사용하시오.

-- 모범답안

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818

-- 풀이 확인: 집계된 부서 결과를 단일 회사 평균과 비교한다.

-- -----------------------------------------------------------------------------

-- [실습 15] JOIN과 IN의 행 수
-- 교안에서 찾기: 교안 34쪽 (슬라이드 33)
-- 교안 설명: 34, 36쪽
-- 문제: JOIN 후 직원-프로젝트 참여 기록 수와 IN으로 조회한 고유 참여 직원 수를 각각 조회하시오.

-- 모범답안

-- SQL 1
SELECT COUNT(*) AS join_rows FROM employees e
JOIN employee_projects ep ON e.employee_id = ep.employee_id;

-- SQL 2
SELECT COUNT(*) AS in_count FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects);

-- 예상 실행 결과 1 | 총 1행
-- join_rows
-- 102

-- 예상 실행 결과 2 | 총 1행
-- in_count
-- 59

-- 풀이 확인: JOIN 결과에는 같은 직원이 여러 번 나타날 수 있다.

-- -----------------------------------------------------------------------------

-- [실습 16] 개발 직무 평균을 기준으로 급여 비교
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 12쪽
-- 문제: DEV 직무 전체의 평균 급여보다 급여가 높은 직원의 사번·이름·급여를 조회하시오. 평균은 안쪽 SELECT에서 계산하고, 결과는 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees WHERE job_id = 'DEV')
ORDER BY employee_id;

-- 예상 실행 결과 | 총 19행 중 앞 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- -----------------------------------------------------------------------------

-- [실습 17] 프로젝트 3 또는 4에 참여한 직원
-- 교안에서 찾기: 교안 19쪽
-- 교안 설명: 19쪽
-- 문제: 프로젝트 3번 또는 4번에 참여한 직원의 사번·이름을 IN 서브쿼리로 조회하시오. 두 프로젝트에 모두 참여한 직원도 한 번만 표시하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees
WHERE employee_id IN (
    SELECT employee_id FROM employee_projects WHERE project_id IN (3, 4)
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 13행 중 앞 3행
-- employee_id | first_name
-- 104 | 현우
-- 105 | 지은
-- 123 | 시우

-- -----------------------------------------------------------------------------

-- [실습 18] 프로젝트 3번에 참여하지 않은 재직 직원
-- 교안에서 찾기: 교안 22쪽
-- 교안 설명: 22쪽
-- 문제: 재직 직원 중 3번 프로젝트에 참여하지 않은 직원의 사번·이름을 NOT IN으로 조회하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees
WHERE employment_status = '재직'
  AND employee_id NOT IN (
      SELECT employee_id FROM employee_projects WHERE project_id = 3
  )
ORDER BY employee_id;

-- 예상 실행 결과 | 총 57행 중 앞 3행
-- employee_id | first_name
-- 100 | 민수
-- 101 | 서연
-- 102 | 지훈

-- -----------------------------------------------------------------------------

-- [실습 19] 평균 급여 500만 원 이상 직무
-- 교안에서 찾기: 교안 29쪽 (슬라이드 28)
-- 교안 설명: 29쪽 (슬라이드 28)
-- 문제: 직무별 평균 급여를 파생 테이블에서 구하고, 평균 급여가 500만 원 이상인 직무ID와 평균 급여를 조회하시오. 기준은 반올림 전 평균이며 출력만 원 단위로 반올림하시오. 직무ID 오름차순으로 정렬하시오.

-- 모범답안

SELECT t.job_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT job_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY job_id
) AS t
WHERE t.avg_salary >= 5000000
ORDER BY t.job_id;

-- 예상 실행 결과 | 총 4행 중 앞 3행
-- job_id | avg_salary
-- CEO | 13300000
-- DATA | 5355556
-- DEV | 5892857

-- 다른 풀이
-- HAVING으로 집계 직후에 같은 조건을 적용한다. 기준값과 비교할 때는 반올림 전 평균을 사용한다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT job_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
GROUP BY job_id
HAVING AVG(salary) >= 5000000
ORDER BY job_id;

-- -----------------------------------------------------------------------------

-- [실습 20] 내 급여 옆에 DATA 직무 평균 표시
-- 교안에서 찾기: 교안 31쪽 (슬라이드 30)
-- 교안 설명: 31쪽 (슬라이드 30)
-- 문제: 사번 104~109의 사번·이름·급여와 DATA 직무 평균 급여를 나란히 조회하시오. DATA 직무 평균은 SELECT 절의 스칼라 서브쿼리에서 계산하고 원 단위로 반올림하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees WHERE job_id = 'DATA') AS data_avg
FROM employees
WHERE employee_id BETWEEN 104 AND 109
ORDER BY employee_id;

-- 예상 실행 결과 | 총 6행 중 앞 3행
-- employee_id | first_name | salary | data_avg
-- 104 | 현우 | 8000000 | 5355556
-- 105 | 지은 | 7800000 | 5355556
-- 106 | 도윤 | 7900000 | 5355556

-- -----------------------------------------------------------------------------

-- [실습 21] DATA 직무 평균보다 높은 직무별 평균
-- 교안에서 찾기: 교안 33쪽 (슬라이드 32)
-- 교안 설명: 33쪽 (슬라이드 32)
-- 문제: DATA 직무 평균 급여보다 평균 급여가 높은 직무의 직무ID와 평균 급여를 조회하시오. HAVING에 서브쿼리를 넣고 직무ID 오름차순으로 정렬하시오. 비교는 반올림 전 평균으로 하고 출력 평균만 원 단위로 반올림하시오.

-- 모범답안

SELECT job_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
GROUP BY job_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees WHERE job_id = 'DATA')
ORDER BY job_id;

-- 예상 실행 결과 | 총 3행
-- job_id | avg_salary
-- CEO | 13300000
-- DEV | 5892857
-- MANAGER | 7900000

-- -----------------------------------------------------------------------------

-- [실습 22] 개발 직무 급여 목록으로 ANY와 ALL 비교
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 16쪽
-- 문제: DEV 직무 급여 중 하나보다 높은 급여를 받는 직원 수와, DEV 직무 모두보다 높은 급여를 받는 직원 수를 각각 조회하시오. 첫 SQL에는 > ANY, 둘째 SQL에는 > ALL을 사용하시오.

-- 모범답안

-- SQL 1
SELECT COUNT(*) AS higher_than_any_dev
FROM employees
WHERE salary > ANY (SELECT salary FROM employees WHERE job_id = 'DEV');

-- SQL 2
SELECT COUNT(*) AS higher_than_all_dev
FROM employees
WHERE salary > ALL (SELECT salary FROM employees WHERE job_id = 'DEV');

-- 예상 실행 결과 1 | 총 1행
-- higher_than_any_dev
-- 32

-- 예상 실행 결과 2 | 총 1행
-- higher_than_all_dev
-- 9

-- -----------------------------------------------------------------------------

-- [실습 23] 두 겹의 파생 테이블로 인원이 많은 직무 찾기
-- 교안에서 찾기: 교안 38쪽 (슬라이드 36)
-- 교안 설명: 38쪽 (슬라이드 36)
-- 문제: 가장 안쪽 파생 테이블에서 직무별 인원수를 구하고, 그 바깥 파생 테이블에서 5명 이상인 직무를 남기시오. 최종 SELECT에서 직무ID와 직원 수를 인원수 내림차순, 동률이면 직무ID 오름차순으로 조회하시오.

-- 모범답안

SELECT t2.job_id, t2.headcount
FROM (
    SELECT t1.job_id, t1.headcount
    FROM (
        SELECT job_id, COUNT(*) AS headcount
        FROM employees
        GROUP BY job_id
    ) AS t1
    WHERE t1.headcount >= 5
) AS t2
ORDER BY t2.headcount DESC, t2.job_id;

-- 예상 실행 결과 | 총 8행 중 앞 3행
-- job_id | headcount
-- DEV | 14
-- DATA | 9
-- MANAGER | 8

-- 다른 풀이
-- 외부에서 집계 값에 추가 연산을 하지 않는 이 문제는 HAVING으로 바로 필터링해도 같은 결과가 나온다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT job_id, COUNT(*) AS headcount
FROM employees
GROUP BY job_id
HAVING COUNT(*) >= 5
ORDER BY headcount DESC, job_id;
