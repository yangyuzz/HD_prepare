-- PostgreSQL 02장 | SELECT 기초 | 수업 답안
-- PostgreSQL / DBeaver, UTF-8
-- hd에 연결하고 hd_sample_data.sql이 적재되었는지 확인하세요.
-- 교안의 쪽수는 슬라이드 우측 하단에 표시됩니다.
-- PPT에 나온 핵심 실습 번호 또는 예제 번호를 이 파일에서 Ctrl+F로 찾으세요.
-- 실행할 SQL 문장만 선택해 실행하세요. 결과 표는 초기 샘플 데이터 기준입니다.
-- 표의 NULL은 값이 없음을 뜻합니다. TRUE/FALSE는 도구에서 t/f로 보일 수 있습니다.
-- 교안 순서로 위에서부터 진행하세요. 번호가 붙은 예제는 빈칸을 채워 실행하고,
--    [핵심 실습] 01~20번은 번호 순서대로 직접 작성합니다.

-- -----------------------------------------------------------------------------

-- === 교안 05쪽 | SQL과 명령어 분류 ===

-- [예제 01] SQL 명령어 분류
-- 빈칸 정답(위에서부터): SELECT
-- 교안 설명: 05쪽 「SQL과 명령어 분류」
-- 학습 요소: SQL 분류

-- SELECT는 DQL이며 데이터를 조회합니다.
-- INSERT는 DML이며 행을 추가합니다.
-- CREATE는 DDL이며 테이블 등 데이터베이스 객체를 생성합니다.
-- GRANT는 DCL이며 사용자나 역할에 권한을 부여합니다.
-- ROLLBACK은 TCL이며 커밋 전 트랜잭션 변경을 취소합니다.

SELECT employee_id
FROM employees
ORDER BY employee_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- employee_id
-- 100
-- 101
-- 102

-- -----------------------------------------------------------------------------

-- === 교안 06쪽 | 작성 순서와 논리적 처리 순서 ===

-- [예제 02] 작성 순서와 논리적 처리 순서
-- 빈칸 정답(위에서부터): DISTINCT
-- 교안 설명: 06쪽 「작성 순서와 논리적 처리 순서」
--            21쪽 「검색을 위한 SQL 문 요약 — 작성 순서와 처리 순서」
-- 학습 요소: 작성·처리 순서

-- 작성: SELECT [DISTINCT] → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT/OFFSET
-- 처리: FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT/OFFSET

SELECT DISTINCT department_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id
-- 10
-- 20
-- 30

-- -----------------------------------------------------------------------------

-- === 교안 07쪽 | SELECT 문의 기본 형식 ===

-- [핵심 실습 01] SELECT *로 구조 탐색 후 필요한 열만 선택
-- 교안 설명: 07쪽 「SELECT 문의 기본 형식」
--            08쪽 「SELECT 문의 기본 형식 — 용어와 절의 역할」
--            23쪽 「SELECT: 열 선택하기」
-- 문제: ① employees 전체 열에서 사번 순으로 앞의 3행을 조회하시오. ② 직원의 사번·이름·급여 열만 선택하여 사번 순으로 앞의 3행을 조회하시오.
-- 학습 요소: SELECT · FROM · * · LIMIT

-- 모범답안

SELECT *
FROM employees
ORDER BY employee_id
LIMIT 3;

SELECT employee_id, first_name, salary
FROM employees
ORDER BY employee_id
LIMIT 3;

-- 예상 실행 결과 ① | 총 3행
-- employee_id | first_name | last_name | email | phone_number | hire_date | job_id | salary | manager_id | department_id | employment_status | commission_pct
-- 100 | 민수 | 박 | employee100@hd-example.com | 010-3400-5300 | 2014-03-02 | CEO | 13300000 | NULL | 10 | 재직 | NULL
-- 101 | 서연 | 임 | employee101@hd-example.com | 010-3413-5343 | 2015-03-11 | MANAGER | 8200000 | 100 | 10 | 재직 | NULL
-- 102 | 지훈 | 안 | employee102@hd-example.com | 010-3426-5386 | 2015-04-12 | MANAGER | 8000000 | 100 | 20 | 재직 | NULL

-- 예상 실행 결과 ② | 총 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- -----------------------------------------------------------------------------

-- === 교안 09쪽 | SELECT 작동 원리: 행과 열 구분하기 ===

-- [핵심 실습 02] FROM → WHERE → SELECT: 행과 열 고르기
-- 교안 설명: 09쪽 「SELECT 작동 원리: 행과 열 구분하기」
--            10쪽 「SELECT 문의 작동 원리 — 행과 열을 고르는 과정」
-- 문제: employee_id가 104인 직원의 first_name과 salary 두 열만 조회하시오. WHERE가 행을, SELECT가 열을 지정한다는 의미를 설명하시오.
-- 학습 요소: FROM · WHERE · SELECT

-- 모범답안

SELECT first_name, salary
FROM employees
WHERE employee_id = 104;

-- WHERE는 사번 104번인 행만 남깁니다. SELECT는 그 행의 이름과 급여 두 열을 고릅니다.

-- 예상 실행 결과 | 총 1행
-- first_name | salary
-- 현우 | 8000000

-- -----------------------------------------------------------------------------

-- === 교안 12쪽 | GROUP BY: 같은 값끼리 묶기 ===

-- [예제 03] GROUP BY와 COUNT(*)
-- 빈칸 정답(위에서부터): GROUP BY
-- 교안 설명: 12쪽 「GROUP BY: 같은 값끼리 묶기」
--            13쪽 「GROUP BY 처리 과정」
-- 학습 요소: GROUP BY · COUNT(*)

SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | employee_count
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6

-- -----------------------------------------------------------------------------

-- [예제 04] WHERE를 먼저 적용하는 그룹 집계
-- 빈칸 정답(위에서부터): WHERE
-- 교안 설명: 12쪽 「GROUP BY: 같은 값끼리 묶기」
--            13쪽 「GROUP BY 처리 과정」
--            15쪽 「WHERE와 HAVING」
-- 학습 요소: WHERE · GROUP BY · COUNT

SELECT department_id, COUNT(*) AS active_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | active_count
-- 10 | 6
-- 20 | 6
-- 30 | 5
-- 40 | 15
-- 50 | 10
-- 60 | 9
-- 70 | 6
-- 80 | 6

-- -----------------------------------------------------------------------------

-- [예제 05] 부서별 평균 급여 AVG
-- 빈칸 정답(위에서부터): AVG
-- 교안 설명: 12쪽 「GROUP BY: 같은 값끼리 묶기」
-- 학습 요소: GROUP BY · AVG · ORDER BY

SELECT department_id, AVG(salary) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY avg_salary DESC, department_id ASC;

-- 예상 실행 결과 | 총 8행
-- department_id | avg_salary
-- 10 | 6133333.333333333333
-- 40 | 5743750.000000000000
-- 50 | 5381818.181818181818
-- 70 | 5100000.000000000000
-- 60 | 4888888.888888888889
-- 30 | 4866666.666666666667
-- 20 | 4350000.000000000000
-- 80 | 4216666.666666666667

-- -----------------------------------------------------------------------------

-- [핵심 실습 03] 직무 코드별 직원 수 세기
-- 교안 설명: 12쪽, 13쪽
-- 문제: employees에서 직무 코드(job_id)별 직원 수를 구하시오. 결과 열은 job_id와 직무인원이며, 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id, COUNT(*) AS 직무인원
FROM employees
GROUP BY job_id
ORDER BY job_id;

-- 예상 실행 결과 | 총 11행 (처음 8행 표시)
-- job_id | 직무인원
-- ADMIN | 5
-- CEO | 1
-- CS | 5
-- DATA | 9
-- DEV | 14
-- FIN | 4
-- HR | 4
-- INTERN | 5

-- -----------------------------------------------------------------------------

-- === 교안 14쪽 | HAVING: 그룹에 조건 적용 ===

-- [예제 06] HAVING으로 그룹 필터링
-- 빈칸 정답(위에서부터): HAVING
-- 교안 설명: 14쪽 「HAVING: 그룹에 조건 적용」
--            15쪽 「WHERE와 HAVING」
--            16쪽 「HAVING 처리 과정 — 조건에 맞는 그룹만 남기기」
-- 학습 요소: GROUP BY · HAVING

SELECT department_id, COUNT(*) AS active_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY active_count DESC, department_id ASC;

-- 예상 실행 결과 | 총 8행
-- department_id | active_count
-- 40 | 15
-- 50 | 10
-- 60 | 9
-- 10 | 6
-- 20 | 6
-- 70 | 6
-- 80 | 6
-- 30 | 5

-- -----------------------------------------------------------------------------

-- [핵심 실습 04] WHERE와 HAVING으로 재직 인원이 많은 부서 찾기
-- 교안 설명: 14쪽, 15쪽, 16쪽
-- 문제: employees에서 재직('재직') 중이고 부서가 배정된 직원만 대상으로 부서별 재직 인원을 구하시오.
-- 재직 인원이 7명 이상인 부서의 부서번호·재직인원을 조회하시오. 재직인원이 많은 순으로 정렬하고, 동점이면 부서번호가 작은 순으로 정렬하시오.

-- 모범답안

SELECT department_id, COUNT(*) AS 재직인원
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 7
ORDER BY 재직인원 DESC, department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | 재직인원
-- 40 | 15
-- 50 | 10
-- 60 | 9

-- -----------------------------------------------------------------------------

-- === 교안 17쪽 | ORDER BY와 LIMIT - 정렬과 개수 제한 ===

-- [예제 07] ORDER BY + LIMIT의 처리 과정
-- 빈칸 정답(위에서부터): LIMIT
-- 교안 설명: 17쪽 「ORDER BY와 LIMIT - 정렬과 개수 제한」
--            18쪽 「ORDER BY와 LIMIT — 정렬 전 · 정렬 후 · 개수 제한」
--            45쪽 「LIMIT: 결과 행 수 제한」
-- 학습 요소: ORDER BY · LIMIT

SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 2;

-- 예상 실행 결과 | 총 2행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000

-- -----------------------------------------------------------------------------

-- === 교안 19쪽 | 전체 처리 과정 따라가기 ===

-- [예제 08] 전체 SQL 논리적 흐름
-- 빈칸 정답(위에서부터): WHERE / HAVING
-- 교안 설명: 19쪽 「전체 처리 과정 따라가기」
--            20쪽 「전체 처리 과정 따라가기 — SQL의 각 절에서 달라지는 결과」
-- 학습 요소: 논리적 처리 순서 · 종합

SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY employee_count DESC, department_id ASC
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id | employee_count
-- 40 | 15
-- 50 | 10
-- 60 | 9

-- -----------------------------------------------------------------------------

-- === 교안 24쪽 | 별칭(Alias): 결과 열 이름 바꾸기 ===

-- [핵심 실습 05] SELECT 별칭 AS
-- 교안 설명: 24쪽 「별칭(Alias): 결과 열 이름 바꾸기」
-- 문제: employees에서 employee_id·first_name·salary를 각각 사번·이름·급여라는 결과 열 이름으로 조회하고 사번 순으로 앞의 5명만 출력하시오.
-- 학습 요소: SELECT · AS

-- 모범답안

SELECT employee_id AS 사번,
       first_name AS 이름,
       salary AS 급여
FROM employees
ORDER BY employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- 사번 | 이름 | 급여
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 103 | 수빈 | 7800000
-- 104 | 현우 | 8000000

-- -----------------------------------------------------------------------------

-- === 교안 25쪽 | WHERE: 비교 연산자로 행 필터링 ===

-- [예제 09] 비교 연산자 > 와 <
-- 빈칸 정답(위에서부터): > / <
-- 교안 설명: 25쪽 「WHERE: 비교 연산자로 행 필터링」
--            27쪽 「비교 연산자 사용 예제」
-- 학습 요소: > · <

SELECT employee_id, salary
FROM employees
WHERE salary > 7000000
ORDER BY employee_id;

SELECT employee_id, salary
FROM employees
WHERE salary < 3000000
ORDER BY employee_id;

-- 예상 실행 결과 ① | 총 9행
-- employee_id | salary
-- 100 | 13300000
-- 101 | 8200000
-- 102 | 8000000
-- 103 | 7800000
-- 104 | 8000000
-- 105 | 7800000
-- 106 | 7900000
-- 107 | 7600000
-- 108 | 7900000

-- 예상 실행 결과 ② | 총 5행
-- employee_id | salary
-- 117 | 2400000
-- 137 | 2300000
-- 147 | 2300000
-- 167 | 2200000
-- 168 | 2200000

-- -----------------------------------------------------------------------------

-- [예제 10] 비교 연산자 >= 와 <=
-- 빈칸 정답(위에서부터): >= / <=
-- 교안 설명: 25쪽 「WHERE: 비교 연산자로 행 필터링」
--            27쪽 「비교 연산자 사용 예제」
-- 학습 요소: >= · <=

SELECT employee_id, salary
FROM employees
WHERE salary >= 5000000
ORDER BY employee_id;

SELECT employee_id, salary
FROM employees
WHERE salary <= 3000000
ORDER BY employee_id;

-- 예상 실행 결과 ① | 총 32행 (처음 5행만 표시)
-- employee_id | salary
-- 100 | 13300000
-- 101 | 8200000
-- 102 | 8000000
-- 103 | 7800000
-- 104 | 8000000

-- 예상 실행 결과 ② | 총 5행
-- employee_id | salary
-- 117 | 2400000
-- 137 | 2300000
-- 147 | 2300000
-- 167 | 2200000
-- 168 | 2200000

-- -----------------------------------------------------------------------------

-- [핵심 실습 06] 비교 연산자 = 와 <>
-- 교안 설명: 25쪽 「WHERE: 비교 연산자로 행 필터링」
--            27쪽 「비교 연산자 사용 예제」
-- 문제: ① 개발팀(부서 ID 40) 직원의 사번·부서번호를 조회하시오. ② 직무가 인턴(INTERN)이 아닌 직원의 사번·직무를 조회하시오. 각 결과는 사번순 앞의 10행만 표시하시오.
-- 학습 요소: = · <> · WHERE

-- 모범답안

SELECT employee_id, department_id
FROM employees
WHERE department_id = 40
ORDER BY employee_id
LIMIT 10;

SELECT employee_id, job_id
FROM employees
WHERE job_id <> 'INTERN'
ORDER BY employee_id
LIMIT 10;

-- 예상 실행 결과 ① | 총 10행
-- employee_id | department_id
-- 104 | 40
-- 123 | 40
-- 124 | 40
-- 125 | 40
-- 126 | 40
-- 127 | 40
-- 128 | 40
-- 129 | 40
-- 130 | 40
-- 131 | 40

-- 예상 실행 결과 ② | 총 10행
-- employee_id | job_id
-- 100 | CEO
-- 101 | MANAGER
-- 102 | MANAGER
-- 103 | MANAGER
-- 104 | MANAGER
-- 105 | MANAGER
-- 106 | MANAGER
-- 107 | MANAGER
-- 108 | MANAGER
-- 109 | ADMIN

-- -----------------------------------------------------------------------------

-- === 교안 26쪽 | WHERE에서 SELECT 별칭을 쓸 수 없는 이유 ===

-- [예제 11] WHERE에서 SELECT 별칭 사용 불가
-- 빈칸 정답(위에서부터): salary * 12
-- 교안 설명: 26쪽 「WHERE에서 SELECT 별칭을 쓸 수 없는 이유」
-- 학습 요소: WHERE · 별칭

SELECT employee_id, salary * 12 AS annual_salary
FROM employees
WHERE salary * 12 > 60000000
ORDER BY annual_salary DESC, employee_id;

-- WHERE는 출력 별칭을 붙이기 전에 처리하므로 계산식을 씁니다. ORDER BY에는 출력 별칭을 쓸 수 있습니다.

-- 예상 실행 결과 | 총 28행 (처음 5행만 표시)
-- employee_id | annual_salary
-- 100 | 159600000
-- 101 | 98400000
-- 102 | 96000000
-- 104 | 96000000
-- 106 | 94800000

-- -----------------------------------------------------------------------------

-- === 교안 28쪽 | AND · OR · NOT — 원본의 조건별 사례 확장 ===

-- [예제 12] OR 조건
-- 빈칸 정답(위에서부터): OR
-- 교안 설명: 28쪽 「AND · OR · NOT — 원본의 조건별 사례 확장」
-- 학습 요소: OR

SELECT employee_id, department_id
FROM employees
WHERE department_id = 40
   OR department_id = 50
ORDER BY employee_id;

-- 예상 실행 결과 | 총 27행 (처음 5행만 표시)
-- employee_id | department_id
-- 104 | 40
-- 105 | 50
-- 123 | 40
-- 124 | 40
-- 125 | 40

-- -----------------------------------------------------------------------------

-- [예제 13] NOT으로 퇴사자 제외
-- 빈칸 정답(위에서부터): NOT
-- 교안 설명: 28쪽 「AND · OR · NOT — 원본의 조건별 사례 확장」
-- 학습 요소: NOT

SELECT employee_id, employment_status
FROM employees
WHERE NOT employment_status = '퇴사'
ORDER BY employee_id
LIMIT 10;

-- 예상 실행 결과 | 총 10행
-- employee_id | employment_status
-- 100 | 재직
-- 101 | 재직
-- 102 | 재직
-- 103 | 재직
-- 104 | 재직
-- 105 | 재직
-- 106 | 재직
-- 107 | 재직
-- 108 | 재직
-- 109 | 재직

-- -----------------------------------------------------------------------------

-- [핵심 실습 07] AND 조건
-- 교안 설명: 28쪽 「AND · OR · NOT — 원본의 조건별 사례 확장」
-- 문제: 재직 상태이며 급여가 600만 원 이상인 직원의 사번·이름·급여를 높은 급여 순으로 조회하시오. 동점이면 사번 오름차순.
-- 학습 요소: AND

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE employment_status = '재직'
  AND salary >= 6000000
ORDER BY salary DESC, employee_id;

-- 예상 실행 결과 | 총 17행 (처음 5행만 표시)
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000

-- -----------------------------------------------------------------------------

-- === 교안 29쪽 | 연산자 우선순위: AND가 OR보다 먼저 ===

-- [핵심 실습 08] AND/OR 우선순위와 괄호 비교
-- 교안 설명: 29쪽 「연산자 우선순위: AND가 OR보다 먼저」
-- 문제: ① 괄호 없이 "재직이고 40번 부서이거나 50번 부서" 조건을 작성하시오. ② "재직이며 (40번 또는 50번 부서)" 조건을 작성하시오. 두 SQL의 직원 수를 COUNT(*)로 비교하시오.
-- 학습 요소: AND · OR · 우선순위

-- 모범답안

SELECT COUNT(*) AS ungrouped_count
FROM employees
WHERE employment_status = '재직'
  AND department_id = 40
   OR department_id = 50;

SELECT COUNT(*) AS grouped_count
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50);

-- ①은 (재직 AND 부서 40) OR 부서 50으로 해석됩니다. ②는 40·50번 부서 모두에 재직 조건을 적용합니다.

-- 예상 실행 결과 ① | 총 1행
-- ungrouped_count
-- 26

-- 예상 실행 결과 ② | 총 1행
-- grouped_count
-- 25

-- -----------------------------------------------------------------------------

-- === 교안 30쪽 | IN: 여러 값을 한 번에 비교 ===

-- [핵심 실습 09] IN으로 여러 부서 선택
-- 교안 설명: 30쪽 「IN: 여러 값을 한 번에 비교」
-- 문제: 부서번호가 40·50·60 중 하나인 직원의 사번·부서를 조회하고 부서·사번 순으로 정렬하시오.
-- 학습 요소: IN

-- 모범답안

SELECT employee_id, department_id
FROM employees
WHERE department_id IN (40, 50, 60)
ORDER BY department_id, employee_id;

-- 예상 실행 결과 | 총 36행 (처음 5행만 표시)
-- employee_id | department_id
-- 104 | 40
-- 123 | 40
-- 124 | 40
-- 125 | 40
-- 126 | 40

-- -----------------------------------------------------------------------------

-- === 교안 31쪽 | NOT IN과 NULL: 결과가 달라지는 이유 ===

-- [예제 14] NOT IN과 목록 속 NULL
-- 빈칸 정답(위에서부터): NOT IN
-- 교안 설명: 31쪽 「NOT IN과 NULL: 결과가 달라지는 이유」
-- 학습 요소: NOT IN · NULL

SELECT employee_id, department_id
FROM employees
WHERE department_id NOT IN (40, 50)
   OR department_id IS NULL
ORDER BY employee_id;

-- ② 목록에서 40과 일치하지 않는 값도 NULL과의 비교에서 UNKNOWN이 됩니다. WHERE는 TRUE인 행만 남깁니다.

-- 예상 실행 결과 | 총 42행 (처음 5행만 표시)
-- employee_id | department_id
-- 100 | 10
-- 101 | 10
-- 102 | 20
-- 103 | 30
-- 106 | 60

-- -----------------------------------------------------------------------------

-- === 교안 32쪽 | BETWEEN: 양쪽 끝을 포함하는 범위 ===

-- [핵심 실습 10] BETWEEN 숫자 범위
-- 교안 설명: 32쪽 「BETWEEN: 양쪽 끝을 포함하는 범위」
-- 문제: 급여가 400만 원부터 600만 원까지(양 끝값 포함)인 직원의 사번·급여를 조회하고 급여 오름차순으로 정렬하시오.
-- 학습 요소: BETWEEN · 비교 경계
-- 급여가 같으면 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, salary
FROM employees
WHERE salary BETWEEN 4000000 AND 6000000
ORDER BY salary, employee_id;

-- 예상 실행 결과 | 총 38행 (처음 5행만 표시)
-- employee_id | salary
-- 110 | 4000000
-- 112 | 4000000
-- 162 | 4000000
-- 121 | 4100000
-- 122 | 4100000

-- -----------------------------------------------------------------------------

-- === 교안 33쪽 | BETWEEN 날짜 범위와 시간 포함 — 종료일의 함정 ===

-- [예제 15] TIMESTAMP 종료일 포함 범위
-- 빈칸 정답(위에서부터): BETWEEN / <
-- 교안 설명: 33쪽 「BETWEEN 날짜 범위와 시간 포함 — 종료일의 함정」
-- 학습 요소: DATE · TIMESTAMP · BETWEEN

SELECT TIMESTAMP '2024-12-31 14:30:00'
       BETWEEN TIMESTAMP '2024-01-01 00:00:00'
           AND TIMESTAMP '2024-12-31 00:00:00' AS between_result;

SELECT TIMESTAMP '2024-12-31 14:30:00' >= TIMESTAMP '2024-01-01'
   AND TIMESTAMP '2024-12-31 14:30:00' < TIMESTAMP '2025-01-01' AS half_open_result;

-- 날짜만 적은 TIMESTAMP의 시각은 00:00:00입니다. 다음 날 00:00:00 미만으로 비교하면 종료일 전체가 포함됩니다.

-- 예상 실행 결과 ① | 총 1행
-- between_result
-- FALSE

-- 예상 실행 결과 ② | 총 1행
-- half_open_result
-- TRUE

-- -----------------------------------------------------------------------------

-- [핵심 실습 11] BETWEEN DATE 범위
-- 교안 설명: 33쪽 「BETWEEN 날짜 범위와 시간 포함 — 종료일의 함정」
-- 문제: 입사일이 2024-01-01부터 2024-12-31까지인 직원의 사번·이름·입사일을 입사일·사번 순으로 조회하시오.
-- 학습 요소: BETWEEN · DATE

-- 모범답안

SELECT employee_id, first_name, hire_date
FROM employees
WHERE hire_date BETWEEN DATE '2024-01-01' AND DATE '2024-12-31'
ORDER BY hire_date, employee_id;

-- 예상 실행 결과 | 총 13행 (처음 5행만 표시)
-- employee_id | first_name | hire_date
-- 159 | 가은 | 2024-01-01
-- 156 | 태윤 | 2024-01-22
-- 131 | 은지 | 2024-06-05
-- 134 | 성민 | 2024-06-11
-- 137 | 수아 | 2024-06-17

-- -----------------------------------------------------------------------------

-- === 교안 34쪽 | LIKE: 문자열 패턴 검색 ===

-- [핵심 실습 12] LIKE %: 접두·접미·포함 검색
-- 교안 설명: 34쪽 「LIKE: 문자열 패턴 검색」
--            35쪽 「LIKE 패턴 검색 — 와일드카드와 다섯 가지 패턴」
--            36쪽 「LIKE로 직원 이름 검색하기」
-- 문제: ① 이름이 '지'로 시작하는 직원 ② 이름이 '연'으로 끝나는 직원 ③ 이메일에 'hd-example'이 들어 있는 직원의 사번·해당 열을 각각 조회하시오.
-- 학습 요소: LIKE · %
-- 각 결과는 사번 오름차순으로 표시하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '지%'
ORDER BY employee_id;

SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '%연'
ORDER BY employee_id;

SELECT employee_id, email
FROM employees
WHERE email LIKE '%hd-example%'
ORDER BY employee_id;

-- %는 문자가 없어도 일치하며, 여러 문자와도 일치합니다.

-- 예상 실행 결과 ① | 총 7행
-- employee_id | first_name
-- 102 | 지훈
-- 105 | 지은
-- 114 | 지민
-- 122 | 지아
-- 127 | 지원
-- 132 | 지호
-- 141 | 지수

-- 예상 실행 결과 ② | 총 3행
-- employee_id | first_name
-- 101 | 서연
-- 117 | 소연
-- 164 | 나연

-- 예상 실행 결과 ③ | 총 69행 (처음 5행만 표시)
-- employee_id | email
-- 100 | employee100@hd-example.com
-- 101 | employee101@hd-example.com
-- 102 | employee102@hd-example.com
-- 103 | employee103@hd-example.com
-- 104 | employee104@hd-example.com

-- -----------------------------------------------------------------------------

-- === 교안 35쪽 | LIKE 패턴 검색 — 와일드카드와 다섯 가지 패턴 ===

-- [예제 16] LIKE에서 _로 글자 한 개 지정
-- 빈칸 정답(위에서부터): '지_' / '_연%'
-- 교안 설명: 35쪽 「LIKE 패턴 검색 — 와일드카드와 다섯 가지 패턴」
--            34쪽 「LIKE: 문자열 패턴 검색」
-- 학습 요소: LIKE · _

SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '지_'
ORDER BY employee_id;

SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '_연%'
ORDER BY employee_id;

-- _는 정확히 한 문자만 대신합니다. 뒤에 %를 추가하면 두 번째 글자 뒤의 길이를 제한하지 않습니다.

-- 예상 실행 결과 ① | 총 7행
-- employee_id | first_name
-- 102 | 지훈
-- 105 | 지은
-- 114 | 지민
-- 122 | 지아
-- 127 | 지원
-- 132 | 지호
-- 141 | 지수

-- 예상 실행 결과 ② | 총 3행
-- employee_id | first_name
-- 101 | 서연
-- 117 | 소연
-- 164 | 나연

-- -----------------------------------------------------------------------------

-- === 교안 37쪽 | LIKE와 ILIKE — 동일 검색어로 결과 비교 ===

-- [핵심 실습 13] ILIKE: 대소문자 무시
-- 교안 설명: 37쪽 「LIKE와 ILIKE — 동일 검색어로 결과 비교」
--            36쪽 「LIKE로 직원 이름 검색하기」
-- 문제: 이메일에 employee12가 포함된 직원의 사번·이메일을 대문자 검색 패턴 EMPLOYEE12로 조회하시오. LIKE와 ILIKE의 차이를 주석으로 설명하시오.
-- 학습 요소: LIKE · ILIKE
-- 사번 오름차순으로 표시하시오.

-- 모범답안

SELECT employee_id, email
FROM employees
WHERE email ILIKE '%EMPLOYEE12%'
ORDER BY employee_id;

-- LIKE는 대소문자를 구분합니다. ILIKE는 이 예시의 영문 이메일에서 대소문자를 구분하지 않습니다.

-- 예상 실행 결과 | 총 10행
-- employee_id | email
-- 120 | employee120@hd-example.com
-- 121 | employee121@hd-example.com
-- 122 | employee122@hd-example.com
-- 123 | employee123@hd-example.com
-- 124 | employee124@hd-example.com
-- 125 | employee125@hd-example.com
-- 126 | employee126@hd-example.com
-- 127 | employee127@hd-example.com
-- 128 | employee128@hd-example.com
-- 129 | employee129@hd-example.com

-- -----------------------------------------------------------------------------

-- === 교안 39쪽 | NULL: 값이 없음 또는 알 수 없음 ===

-- [예제 17] NULL·0·빈 문자열의 차이
-- 빈칸 정답(위에서부터): IS NULL
-- 교안 설명: 39쪽 「NULL: 값이 없음 또는 알 수 없음」
-- 학습 요소: NULL · 0 · 빈 문자열

SELECT NULL IS NULL AS null_check,
       0 IS NULL AS zero_check,
       '' IS NULL AS empty_check;

-- 예상 실행 결과 | 총 1행
-- null_check | zero_check | empty_check
-- TRUE | FALSE | FALSE

-- -----------------------------------------------------------------------------

-- [예제 18] IS NOT NULL로 연락처 등록자 조회
-- 빈칸 정답(위에서부터): IS NOT NULL
-- 교안 설명: 39쪽 「NULL: 값이 없음 또는 알 수 없음」
-- 학습 요소: IS NOT NULL

SELECT COUNT(*) AS 등록인원
FROM employees
WHERE phone_number IS NOT NULL;

-- 예상 실행 결과 | 총 1행
-- 등록인원
-- 62

-- -----------------------------------------------------------------------------

-- [핵심 실습 14] IS NULL로 연락처 미등록자 조회
-- 교안 설명: 39쪽 「NULL: 값이 없음 또는 알 수 없음」
--            40쪽 「NULL을 = 로 비교하지 않는 이유」
-- 문제: 전화번호가 NULL인 직원의 사번·이름·전화번호를 사번 순으로 조회하시오.
-- 학습 요소: IS NULL

-- 모범답안

SELECT employee_id, first_name, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;

-- 예상 실행 결과 | 총 7행
-- employee_id | first_name | phone_number
-- 108 | 준호 | NULL
-- 117 | 소연 | NULL
-- 126 | 은우 | NULL
-- 135 | 혜진 | NULL
-- 144 | 서준 | NULL
-- 153 | 다인 | NULL
-- 162 | 준영 | NULL

-- -----------------------------------------------------------------------------

-- === 교안 40쪽 | NULL을 = 로 비교하지 않는 이유 ===

-- [예제 19] = NULL의 UNKNOWN 확인
-- 빈칸 정답(위에서부터): IS NULL
-- 교안 설명: 40쪽 「NULL을 = 로 비교하지 않는 이유」
-- 학습 요소: NULL · 3값 논리

SELECT COUNT(*) AS equal_null_count
FROM employees
WHERE phone_number = NULL;

SELECT COUNT(*) AS is_null_count
FROM employees
WHERE phone_number IS NULL;

-- = NULL 비교는 UNKNOWN입니다. IS NULL은 NULL인지 검사하여 해당 행을 남깁니다.

-- 예상 실행 결과 ① | 총 1행
-- equal_null_count
-- 0

-- 예상 실행 결과 ② | 총 1행
-- is_null_count
-- 7

-- -----------------------------------------------------------------------------

-- [예제 20] NULL이 포함된 계산과 비교 결과
-- 빈칸 정답(위에서부터): ||
-- 교안 설명: 40쪽 「NULL을 = 로 비교하지 않는 이유」
-- 학습 요소: NULL · 연산

SELECT NULL + 100 AS null_add,
       NULL || '문자' AS null_concat,
       NULL = NULL AS null_compare;

-- 이 세 표현식은 모두 NULL을 반환합니다. 비교 결과 NULL은 UNKNOWN을 나타냅니다.

-- 예상 실행 결과 | 총 1행
-- null_add | null_concat | null_compare
-- NULL | NULL | NULL

-- -----------------------------------------------------------------------------

-- === 교안 41쪽 | NULL 함수: COALESCE · NULLIF ===

-- [예제 21] NULLIF: 값이 같으면 NULL
-- 빈칸 정답(위에서부터): NULLIF
-- 교안 설명: 41쪽 「NULL 함수: COALESCE · NULLIF」
-- 학습 요소: NULLIF

SELECT NULLIF(0, 0) AS same_value,
       NULLIF(2, 0) AS different_value;

SELECT 10 / NULLIF(0, 0) AS safe_division;

-- 분모가 0이면 NULLIF가 NULL을 반환하므로 나눗셈 결과도 NULL입니다.

-- 예상 실행 결과 ① | 총 1행
-- same_value | different_value
-- NULL | 2

-- 예상 실행 결과 ② | 총 1행
-- safe_division
-- NULL

-- -----------------------------------------------------------------------------

-- [핵심 실습 15] COALESCE로 미등록 연락처 표시
-- 교안 설명: 41쪽 「NULL 함수: COALESCE · NULLIF」
-- 문제: 직원의 사번·이름·전화번호를 조회하되 번호가 NULL이면 '미등록'으로 표시하시오. 
-- 학습 요소: COALESCE
-- 사번 오름차순의 첫 10명을 확인하시오.

-- 모범답안

SELECT employee_id, first_name,
       COALESCE(phone_number, '미등록') AS 연락처
FROM employees
ORDER BY employee_id
LIMIT 10;

-- COALESCE는 첫 번째로 NULL이 아닌 값을 결과에 표시합니다.

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | 연락처
-- 100 | 민수 | 010-3400-5300
-- 101 | 서연 | 010-3413-5343
-- 102 | 지훈 | 010-3426-5386
-- 103 | 수빈 | 010-3439-5429
-- 104 | 현우 | 010-3452-5472
-- 105 | 지은 | 010-3465-5515
-- 106 | 도윤 | 010-3478-5558
-- 107 | 하린 | 010-3491-5601
-- 108 | 준호 | 미등록
-- 109 | 예린 | 010-3517-5687

-- -----------------------------------------------------------------------------

-- === 교안 42쪽 | DISTINCT: 조회 결과의 중복 제거 ===

-- [예제 22] DISTINCT: 두 열의 조합
-- 빈칸 정답(위에서부터): DISTINCT
-- 교안 설명: 42쪽 「DISTINCT: 조회 결과의 중복 제거」
-- 학습 요소: DISTINCT · 복수 열

SELECT DISTINCT department_id, job_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id, job_id;

-- 한 부서에 직무가 여러 개라면 조합이 다른 행은 각각 결과에 남습니다.

-- 예상 실행 결과 | 총 25행 (처음 5행만 표시)
-- department_id | job_id
-- 10 | ADMIN
-- 10 | CEO
-- 10 | HR
-- 10 | MANAGER
-- 20 | ADMIN

-- -----------------------------------------------------------------------------

-- [핵심 실습 16] DISTINCT: 한 열 중복 제거
-- 교안 설명: 42쪽 「DISTINCT: 조회 결과의 중복 제거」
-- 문제: employees에 존재하는 department_id를 중복 없이 조회하시오. NULL 부서는 제외하고 ID 오름차순으로 정렬하시오.
-- 학습 요소: DISTINCT

-- 모범답안

SELECT DISTINCT department_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id
-- 10
-- 20
-- 30
-- 40
-- 50
-- 60
-- 70
-- 80

-- -----------------------------------------------------------------------------

-- === 교안 43쪽 | ORDER BY: 조회 결과 정렬 ===

-- [핵심 실습 17] ORDER BY ASC·DESC
-- 교안 설명: 43쪽 「ORDER BY: 조회 결과 정렬」
-- 문제: ① 사번 오름차순 앞 5명 ② 급여 내림차순 앞 5명을 각각 출력하시오. 각각 사번·이름·급여를 표시하시오.
-- 학습 요소: ORDER BY · ASC · DESC
-- ②에서 급여가 같으면 사번 오름차순으로 표시하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
ORDER BY employee_id ASC
LIMIT 5;

SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 5;

-- 예상 실행 결과 ① | 총 5행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 103 | 수빈 | 7800000
-- 104 | 현우 | 8000000

-- 예상 실행 결과 ② | 총 5행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000

-- -----------------------------------------------------------------------------

-- [핵심 실습 18] 여러 열로 정렬하기
-- 교안 설명: 43쪽 「ORDER BY: 조회 결과 정렬」
-- 문제: 부서가 배정된 직원의 사번·부서·급여를 조회하시오. 부서 오름차순, 같은 부서에서는 급여 내림차순, 동점은 사번 오름차순.
-- 학습 요소: ORDER BY 다중 정렬

-- 모범답안

SELECT employee_id, department_id, salary
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id ASC, salary DESC, employee_id ASC;

-- 예상 실행 결과 | 총 67행 (처음 5행만 표시)
-- employee_id | department_id | salary
-- 100 | 10 | 13300000
-- 101 | 10 | 8200000
-- 110 | 10 | 4000000
-- 112 | 10 | 4000000
-- 109 | 10 | 3900000

-- -----------------------------------------------------------------------------

-- === 교안 44쪽 | NULLS FIRST / NULLS LAST: 빈 값의 위치 ===

-- [예제 23] NULLS FIRST와 NULLS LAST
-- 빈칸 정답(위에서부터): NULLS FIRST / NULLS LAST
-- 교안 설명: 44쪽 「NULLS FIRST / NULLS LAST: 빈 값의 위치」
-- 학습 요소: NULLS FIRST · NULLS LAST

SELECT employee_id, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS FIRST, employee_id
LIMIT 10;

SELECT employee_id, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS LAST, employee_id
LIMIT 10;

-- NULLS FIRST 또는 NULLS LAST로 NULL의 위치를 지정합니다. 사번은 값이 같을 때의 순서를 고정합니다.

-- 예상 실행 결과 ① | 총 10행
-- employee_id | commission_pct
-- 100 | NULL
-- 101 | NULL
-- 102 | NULL
-- 103 | NULL
-- 104 | NULL
-- 105 | NULL
-- 106 | NULL
-- 107 | NULL
-- 108 | NULL
-- 109 | NULL

-- 예상 실행 결과 ② | 총 10행
-- employee_id | commission_pct
-- 148 | 0.10
-- 152 | 0.10
-- 155 | 0.10
-- 150 | 0.07
-- 154 | 0.07
-- 151 | 0.05
-- 153 | 0.05
-- 149 | 0.03
-- 100 | NULL
-- 101 | NULL

-- -----------------------------------------------------------------------------

-- === 교안 45쪽 | LIMIT: 결과 행 수 제한 ===

-- [핵심 실습 19] LIMIT으로 상위 N명 조회
-- 교안 설명: 45쪽 「LIMIT: 결과 행 수 제한」
--            17쪽 「ORDER BY와 LIMIT - 정렬과 개수 제한」
--            18쪽 「ORDER BY와 LIMIT — 정렬 전 · 정렬 후 · 개수 제한」
-- 문제: 급여가 높은 직원 10명을 사번·이름·급여로 출력하시오. 급여 동점은 사번 오름차순.
-- 학습 요소: LIMIT

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 10;

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000
-- 108 | 준호 | 7900000
-- 103 | 수빈 | 7800000
-- 105 | 지은 | 7800000
-- 107 | 하린 | 7600000
-- 124 | 민지 | 6800000

-- -----------------------------------------------------------------------------

-- [예제 24] 정렬·중복·페이징 종합
-- 빈칸 정답(위에서부터): DISTINCT / LIMIT
-- 교안 설명: 45쪽 「LIMIT: 결과 행 수 제한」
--            42쪽 「DISTINCT: 조회 결과의 중복 제거」
-- 학습 요소: DISTINCT · WHERE · ORDER BY · LIMIT

SELECT DISTINCT job_id
FROM employees
WHERE employment_status = '재직'
ORDER BY job_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- job_id
-- ADMIN
-- CEO
-- CS
-- DATA
-- DEV

-- -----------------------------------------------------------------------------

-- === 교안 46쪽 | OFFSET: 앞의 행을 건너뛰기 ===

-- [핵심 실습 20] OFFSET: 1·2·3페이지 조회
-- 교안 설명: 46쪽 「OFFSET: 앞의 행을 건너뛰기」
-- 문제: 직원을 사번 오름차순으로 정렬하여 한 페이지에 10명씩 1·2·3페이지를 각각 조회하시오. 사번·이름을 표시하시오.
-- 학습 요소: LIMIT · OFFSET

-- 모범답안

SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 0;

SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 10;

SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 20;

-- 페이지당 10행이면 1·2·3페이지 앞에는 각각 0·10·20행이 있습니다.

-- 예상 실행 결과 ① | 총 10행
-- employee_id | first_name
-- 100 | 민수
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈
-- 104 | 현우
-- 105 | 지은
-- 106 | 도윤
-- 107 | 하린
-- 108 | 준호
-- 109 | 예린

-- 예상 실행 결과 ② | 총 10행
-- employee_id | first_name
-- 110 | 태현
-- 111 | 다은
-- 112 | 승민
-- 113 | 유진
-- 114 | 지민
-- 115 | 나윤
-- 116 | 건우
-- 117 | 소연
-- 118 | 준서
-- 119 | 서윤

-- 예상 실행 결과 ③ | 총 10행
-- employee_id | first_name
-- 120 | 재현
-- 121 | 예준
-- 122 | 지아
-- 123 | 시우
-- 124 | 민지
-- 125 | 윤서
-- 126 | 은우
-- 127 | 지원
-- 128 | 정우
-- 129 | 채원

-- -----------------------------------------------------------------------------

-- === 교안 49쪽 | SQL 작성 체크리스트 ===

-- [예제 25] SQL 가독성을 높이는 줄바꿈
-- 빈칸 정답(위에서부터): ORDER BY
-- 교안 설명: 49쪽 「SQL 작성 체크리스트」
--            28쪽 「AND · OR · NOT — 원본의 조건별 사례 확장」
-- 학습 요소: SQL 가독성 · 종합

SELECT employee_id, department_id, salary
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50)
  AND salary >= 5000000
ORDER BY salary DESC, employee_id ASC
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- employee_id | department_id | salary
-- 104 | 40 | 8000000
-- 105 | 50 | 7800000
-- 124 | 40 | 6800000
-- 146 | 50 | 6800000
-- 133 | 40 | 6600000
