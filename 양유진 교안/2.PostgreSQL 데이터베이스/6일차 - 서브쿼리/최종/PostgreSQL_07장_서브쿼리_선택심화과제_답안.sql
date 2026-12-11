-- PostgreSQL 07장 | 서브쿼리 | 선택심화과제 모범답안
-- 교안: PostgreSQL_07장_서브쿼리.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 원본에 표시된 번호이며, 번호가 다른 경우 실제 슬라이드 위치를 함께 표시했습니다.
-- 실습과 기본과제를 마친 뒤 더 연습하고 싶은 학생이 골라서 푸는 선택심화과제 6문항입니다.
-- ANY·ALL, 스칼라 서브쿼리가 0행일 때, 여러 겹의 파생 테이블을 다룹니다.
-- 05·06번(여러 겹 파생 테이블)은 7일차에 CTE(WITH)를 배운 뒤 WITH로 다시 풀어 보면 좋습니다.
-- 각 문항에서 SQL을 직접 작성한 뒤 예상 실행 결과와 비교하세요.
-- 비교 문항의 SQL 1과 SQL 2는 따로 작성하고 실행하세요.
-- "원래 위치"는 이 문항이 원래 들어 있던 실습·기본과제 번호입니다(수정 전 파일 기준).

-- -----------------------------------------------------------------------------

-- [선택심화 01] ANY로 급여 범위 비교
-- 원래 위치: 기본과제 09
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

-- [선택심화 02] ALL과 직무 필터
-- 원래 위치: 기본과제 08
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

-- [선택심화 03] 개발 직무 급여 목록으로 ANY와 ALL 비교
-- 원래 위치: 실습 22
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

-- [선택심화 04] 스칼라 0행
-- 원래 위치: 실습 13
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

-- [선택심화 05] 중첩 파생 테이블
-- 원래 위치: 기본과제 15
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

-- -----------------------------------------------------------------------------

-- [선택심화 06] 두 겹의 파생 테이블로 인원이 많은 직무 찾기
-- 원래 위치: 실습 23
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
