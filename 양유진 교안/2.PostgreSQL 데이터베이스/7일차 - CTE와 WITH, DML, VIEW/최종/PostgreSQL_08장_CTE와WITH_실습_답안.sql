-- PostgreSQL 08장 | CTE와 WITH | 실습 모범답안
-- 교안: PostgreSQL_08장_CTE와WITH.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 슬라이드에 표시된 번호입니다.
-- 수업 후 혼자 푸는 실습 4문항입니다.
-- 각 문항에서 SQL을 직접 작성한 뒤 예상 실행 결과와 비교하세요.

-- -----------------------------------------------------------------------------

-- [실습 01] 50번 부서 직원 조회
-- 교안에서 찾기: 교안 09쪽
-- 교안 설명: 06, 07, 09쪽
-- 문제: 50번 부서 직원의 사번과 이름을 dept50_staff CTE에 담으시오. 최종 SELECT에서 사번 오름차순으로 앞 5명을 조회하시오.

-- 모범답안

WITH dept50_staff AS (
    SELECT employee_id, first_name
    FROM employees
    WHERE department_id = 50
)
SELECT employee_id, first_name
FROM dept50_staff
ORDER BY employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name
-- 105 | 지은
-- 138 | 주원
-- 139 | 혜원
-- 140 | 연우
-- 141 | 지수

-- 풀이 확인: 부서 조건은 CTE 안에서 적용하고, 사번 정렬과 LIMIT은 최종 SELECT에서 적용한다.

-- -----------------------------------------------------------------------------

-- [실습 02] 부서별 평균급여가 낮은 3개 부서
-- 교안에서 찾기: 교안 10쪽
-- 교안 설명: 09, 10, 11쪽
-- 문제: 부서가 배정된 직원으로 부서별 평균급여를 구하는 dept_salary CTE를 작성하시오. 평균급여를 원 단위로 반올림하시오. 평균급여가 낮은 3개 부서의 부서ID와 평균급여를 오름차순으로 조회하시오. 동률이면 부서ID 오름차순으로 정렬하시오.

-- 모범답안

WITH dept_salary AS (
    SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, avg_salary
FROM dept_salary
ORDER BY avg_salary, department_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id | avg_salary
-- 80 | 4216667
-- 20 | 4350000
-- 30 | 4866667

-- 풀이 확인: 교안의 평균급여 상위 부서 예제에서 오름차순으로 바꾸어 하위 부서를 찾는다.

-- -----------------------------------------------------------------------------

-- [실습 03] FROM 파생 테이블을 WITH로 바꾸기
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 09, 12, 13쪽
-- 문제: 아래 SQL은 최고급여가 800만 원 이상인 부서를 조회합니다. dept_max라는 CTE를 사용해 다시 작성하시오. 출력 열, 필터 조건과 정렬을 유지하시오.

-- 바꿔 쓸 SQL
-- SELECT department_id, max_salary
-- FROM (
--     SELECT department_id, MAX(salary) AS max_salary
--     FROM employees
--     WHERE department_id IS NOT NULL
--     GROUP BY department_id
-- ) AS d
-- WHERE max_salary >= 8000000
-- ORDER BY department_id;

-- 모범답안

WITH dept_max AS (
    SELECT department_id, MAX(salary) AS max_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, max_salary
FROM dept_max
WHERE max_salary >= 8000000
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | max_salary
-- 10 | 13300000
-- 20 | 8000000
-- 40 | 8000000

-- 풀이 확인: FROM의 괄호 안 SELECT를 WITH 절로 옮기고 최종 SELECT의 FROM에서 그 이름을 참조한다.

-- 다른 풀이
-- 부서별 최고급여 조건은 HAVING으로도 표현할 수 있다.
-- 문제에서 CTE를 요구하므로 모범답안의 형태로 먼저 작성하세요.

SELECT department_id, MAX(salary) AS max_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING MAX(salary) >= 8000000
ORDER BY department_id;

-- -----------------------------------------------------------------------------

-- [실습 04] 중간 결과와 필터 후 결과의 행 수 비교
-- 교안에서 찾기: 교안 25쪽
-- 교안 설명: 10, 14, 25쪽
-- 문제: dept_counts CTE에서 부서가 배정된 직원의 부서별 인원수를 먼저 계산하시오. SQL 1은 부서ID·직원 수의 전체 결과를, SQL 2는 같은 CTE를 다시 정의해 직원 수가 8명 이상인 부서만 조회하시오. 두 결과 모두 부서ID 오름차순으로 정렬하시오.

-- 모범답안

-- SQL 1
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
ORDER BY department_id;

-- SQL 2
WITH dept_counts AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count
FROM dept_counts
WHERE staff_count >= 8
ORDER BY department_id;

-- 예상 실행 결과 1 | 총 8행
-- department_id | staff_count
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6

-- 예상 실행 결과 2 | 총 3행
-- department_id | staff_count
-- 40 | 16
-- 50 | 11
-- 60 | 9

-- 풀이 확인: CTE는 해당 SQL 문 안에서 참조하므로 두 번째 문장에서도 WITH 절을 정의한다.
