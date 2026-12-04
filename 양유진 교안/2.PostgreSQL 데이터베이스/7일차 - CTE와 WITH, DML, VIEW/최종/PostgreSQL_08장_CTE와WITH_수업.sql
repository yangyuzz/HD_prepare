-- PostgreSQL 08장 | CTE와 WITH | 수업 학생용
-- 교안: PostgreSQL_08장_CTE와WITH.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 슬라이드에 표시된 번호입니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 3개는 WITH부터 직접 작성하세요.
-- 예제 3개 중 함께 채우기 2개는 함께 풀고, 예제 03은 선택으로 진행합니다.

-- -----------------------------------------------------------------------------

-- 교안 09쪽 | WITH 문 기본 구조
-- [예제 01] CTE 결과에 이름 붙이기 | 함께 채우기
-- 수업 진행: 교안 09쪽
-- 교안 설명: 06, 07, 09쪽
-- 문제: WITH로 부서 목록의 CTE를 정의하고 최종 SELECT에서 부서ID가 작은 3개 부서를 조회한다.

-- ________를 채우고 SQL 문장별로 실행하세요.

WITH dept_list ________ (
    SELECT department_id, department_name
    FROM departments
)
SELECT department_id, department_name
FROM dept_list
ORDER BY department_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id | department_name
-- 10 | 경영지원팀
-- 20 | 인사팀
-- 30 | 재무팀

-- -----------------------------------------------------------------------------

-- [핵심 실습 01] 재직 직원 목록을 WITH로 작성
-- 수업 진행: 교안 09쪽
-- 교안 설명: 06, 07, 09쪽
-- 문제: 재직 직원의 사번과 이름을 active_staff라는 CTE에 담으시오. 최종 SELECT에서 사번 오름차순으로 앞 5명을 조회하시오.

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name
-- 100 | 민수
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈
-- 104 | 현우

-- 직접 작성




-- -----------------------------------------------------------------------------

-- 교안 10쪽 | WITH 기본 예제: 부서별 평균급여
-- [핵심 실습 02] 부서별 평균급여 상위 4개
-- 수업 진행: 교안 10쪽
-- 교안 설명: 09, 10, 11쪽
-- 문제: 부서가 배정된 직원으로 부서별 직원 수와 평균급여를 계산하는 dept_salary CTE를 작성하시오. 부서ID, 직원 수, 원 단위로 반올림한 평균급여를 출력하시오. 반올림한 평균급여이 높은 순으로 앞 4개 부서를 조회하고, 같으면 부서ID 오름차순으로 정렬하시오.

-- 예상 실행 결과 | 총 4행
-- department_id | staff_count | avg_salary
-- 10 | 6 | 6133333
-- 40 | 16 | 5743750
-- 50 | 11 | 5381818
-- 70 | 7 | 5100000

-- 직접 작성




-- -----------------------------------------------------------------------------

-- 교안 12쪽 | 같은 결과, 다른 작성법
-- [예제 02] 파생 테이블과 WITH 결과 비교 | 함께 채우기
-- 수업 진행: 교안 12쪽
-- 교안 설명: 09, 12, 13쪽
-- 문제: 두 SQL을 각각 실행한다. 부서별 평균급여가 원 단위 기준으로 500만 원 이상인 부서의 부서ID와 평균급여가 같은지 비교한다.

-- ________를 채우고 SQL 문장별로 실행하세요.

-- SQL 1
SELECT d.department_id, d.avg_salary
FROM (
    SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS d
WHERE d.avg_salary >= 5000000
ORDER BY d.department_id;

-- SQL 2
WITH dept_salary AS (
    SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, avg_salary
FROM ________
WHERE avg_salary >= 5000000
ORDER BY department_id;

-- 예상 실행 결과 1 | 총 4행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818
-- 70 | 5100000

-- 예상 실행 결과 2 | 총 4행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818
-- 70 | 5100000

-- -----------------------------------------------------------------------------

-- 교안 14쪽 | CTE: 중간 집계를 다시 조건 검색
-- [핵심 실습 03] 부서별 직원 수를 집계하고 다시 필터링
-- 수업 진행: 교안 14쪽
-- 교안 설명: 10, 12, 14쪽
-- 문제: 부서가 배정된 직원으로 부서별 직원 수를 구하는 dept_headcount CTE를 작성하시오. 최종 SELECT에서 직원 수가 10명 이상인 부서의 부서ID와 직원 수를 부서ID 오름차순으로 조회하시오.

-- 예상 실행 결과 | 총 2행
-- department_id | staff_count
-- 40 | 16
-- 50 | 11

-- 직접 작성




-- -----------------------------------------------------------------------------

-- 교안 17쪽 | 여러 개의 CTE 사용하기
-- [예제 03] 두 번째 CTE에서 첫 번째 CTE 참조 | 선택 참고
-- 수업 진행: 교안 17쪽
-- 교안 설명: 17, 20쪽
-- 문제: 첫 CTE에 40번 부서 직원을 담고 둘째 CTE에서 그 결과의 직원 수를 계산한다.

-- ________를 채우고 SQL 문장별로 실행하세요.

WITH dept40 AS (
    SELECT employee_id
    FROM employees
    WHERE department_id = 40
),
dept40_count AS (
    SELECT COUNT(*) AS staff_count
    FROM ________
)
SELECT staff_count
FROM dept40_count;

-- 예상 실행 결과 | 총 1행
-- staff_count
-- 16
