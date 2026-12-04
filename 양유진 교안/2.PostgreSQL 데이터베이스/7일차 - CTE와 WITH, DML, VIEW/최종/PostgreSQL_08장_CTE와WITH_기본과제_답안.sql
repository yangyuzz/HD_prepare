-- PostgreSQL 08장 | CTE와 WITH | 기본과제 모범답안
-- 교안: PostgreSQL_08장_CTE와WITH.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 슬라이드에 표시된 번호입니다.
-- 집에서 복습한 뒤 제출하는 기본과제 3문항입니다.
-- 각 문항에서 SQL을 직접 작성한 뒤 예상 실행 결과와 비교하세요.

-- -----------------------------------------------------------------------------

-- [기본과제 01] CTE에 담은 개발 직무 직원에서 급여 조건 적용
-- 교안에서 찾기: 교안 09쪽
-- 교안 설명: 06, 07, 09쪽
-- 문제: DEV 직무 직원의 사번·이름·급여를 dev_staff CTE에 담으시오. 최종 SELECT에서 급여가 600만 원 이상인 직원만 출력하시오. 급여 내림차순으로 정렬하고, 동률이면 사번 오름차순으로 정렬하시오.

-- 모범답안

WITH dev_staff AS (
    SELECT employee_id, first_name, salary
    FROM employees
    WHERE job_id = 'DEV'
)
SELECT employee_id, first_name, salary
FROM dev_staff
WHERE salary >= 6000000
ORDER BY salary DESC, employee_id;

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | salary
-- 124 | 민지 | 6800000
-- 146 | 준혁 | 6800000
-- 133 | 다현 | 6600000
-- 130 | 하준 | 6500000
-- 127 | 지원 | 6300000
-- 126 | 은우 | 6000000

-- 풀이 확인: 안쪽에서 직무를 고른 뒤 바깥쪽에서 급여 기준을 적용한다.

-- 다른 풀이
-- 직무 조건과 급여 조건을 같은 WHERE 절에 쓰면 조회 결과가 같다.
-- 문제에서 CTE를 요구하므로 모범답안의 형태로 먼저 작성하세요.

SELECT employee_id, first_name, salary
FROM employees
WHERE job_id = 'DEV'
  AND salary >= 6000000
ORDER BY salary DESC, employee_id;

-- -----------------------------------------------------------------------------

-- [기본과제 02] 직원이 7명 이상인 부서
-- 교안에서 찾기: 교안 14쪽
-- 교안 설명: 10, 12, 14쪽
-- 문제: 부서가 배정된 직원으로 부서별 직원 수를 집계하는 dept_counts CTE를 작성하시오. 최종 SELECT에서 7명 이상인 부서의 부서ID와 인원수를 조회하시오. 인원수 내림차순, 동률이면 부서ID 오름차순으로 정렬하시오.

-- 모범답안

WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
WHERE staff_count >= 7
ORDER BY staff_count DESC, department_id;

-- 예상 실행 결과 | 총 4행
-- department_id | staff_count
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7

-- 풀이 확인: 직원 수 조건을 적용할 때 먼저 부서별로 집계한 결과를 참조한다.

-- 다른 풀이
-- CTE 없이 HAVING으로 집계 결과를 필터링할 수 있다.
-- 문제에서 CTE를 요구하므로 모범답안의 형태로 먼저 작성하세요.

SELECT department_id, COUNT(*) AS staff_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 7
ORDER BY staff_count DESC, department_id;

-- -----------------------------------------------------------------------------

-- [기본과제 03] 직무별 평균급여 상위 3개
-- 교안에서 찾기: 교안 10쪽
-- 교안 설명: 09, 10, 11쪽
-- 문제: 직무별 직원 수와 평균급여를 계산하는 job_salary CTE를 작성하시오. 평균급여를 원 단위로 반올림하고, 평균급여가 높은 3개 직무의 직무ID·직원 수·평균급여를 급여 내림차순으로 조회하시오. 동률이면 직무ID 오름차순으로 정렬하시오.

-- 모범답안

WITH job_salary AS (
    SELECT job_id, COUNT(*) AS staff_count,
           ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    GROUP BY job_id
)
SELECT job_id, staff_count, avg_salary
FROM job_salary
ORDER BY avg_salary DESC, job_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- job_id | staff_count | avg_salary
-- CEO | 1 | 13300000
-- MANAGER | 8 | 7900000
-- DEV | 14 | 5892857

-- 풀이 확인: 부서별 집계 예제와 같은 구조에서 집계 기준 열을 job_id로 바꾼다.
