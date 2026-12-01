-- ==========================================================================
-- PostgreSQL 4장 SELECT 기초 | 실습문제 | 학생용 모범답안
-- 43문항 · hd 데이터베이스 · PostgreSQL / DBeaver · UTF-8
-- 수업용 hd에 연결하고 hd_sample_data.sql이 적재되어 있는지 확인하세요.
-- 먼저 직접 푼 뒤 같은 번호의 모범답안을 확인하세요.
-- ①·②·③으로 나뉜 조회는 한 문장씩 실행해 각 결과를 비교하세요.
-- 개념 문항의 답은 주석으로 제공하며, 조회 결과는 수업용 초기 데이터 기준입니다.
-- ==========================================================================

SELECT current_database() AS current_db;
-- 실행 결과 확인 · current_db = hd

-- --------------------------------------------------------------------------
-- 소단원 01 | SQL 분류 · 논리적 처리 · 그룹화
-- --------------------------------------------------------------------------

-- [실습문제 01] SQL 명령어 분류
-- 문제  SELECT, INSERT, CREATE, GRANT, ROLLBACK이 각각 속하는 SQL 분류(DQL/DML/DDL/DCL/TCL)와 역할을 주석으로
-- 작성하시오.
-- [모범답안]
-- SELECT는 DQL이며 데이터를 조회합니다.
-- INSERT는 DML이며 행을 추가합니다.
-- CREATE는 DDL이며 테이블 등 데이터베이스 객체를 생성합니다.
-- GRANT는 DCL이며 사용자나 역할에 권한을 부여합니다.
-- ROLLBACK은 TCL이며 커밋 전 트랜잭션 변경을 취소합니다.

-- [실습문제 02] 작성 순서와 논리적 처리 순서
-- 문제  SELECT, FROM, WHERE, GROUP BY, HAVING, DISTINCT, ORDER BY, LIMIT/OFFSET을 SQL 작성 순서와 논리적 처리
-- 순서로 각각 나열하시오. DISTINCT의 작성 위치도 표기하시오.
-- [모범답안]
-- 작성: SELECT [DISTINCT] → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT/OFFSET
-- 처리: FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT/OFFSET

-- [실습문제 03] SELECT *로 구조 탐색 후 필요한 열만 선택
-- 문제  ① employees 전체 열에서 사번 순으로 앞의 3행을 조회하시오. ② 직원의 사번·이름·급여 열만 선택하여 사번 순으로 앞의 3행을 조회하시오.
-- [모범답안]
-- ① 전체 열
SELECT *
FROM employees
ORDER BY employee_id
LIMIT 3;
-- 실행 결과 확인 · 총 3행
-- SELECT *는 전체 12개 열을 반환합니다. 아래에는 비교용 열 3개를 표시합니다.
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- ② 사번·이름·급여만 선택
SELECT employee_id, first_name, salary
FROM employees
ORDER BY employee_id
LIMIT 3;
-- 실행 결과 확인 · 총 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 처음에는 전체 열로 데이터 구조를 훑고, 필요한 열을 알게 되면 SELECT에 직접 적습니다.

-- [실습문제 04] SELECT 별칭 AS
-- 문제  employees에서 employee_id·first_name·salary를 각각 사번·이름·급여라는 결과 열 이름으로 조회하고 사번 순으로 앞의 5명만
-- 출력하시오.
-- [모범답안]
SELECT employee_id AS 사번,
       first_name AS 이름,
       salary AS 급여
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 실행 결과 확인 · 총 5행
-- 사번 | 이름 | 급여
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 103 | 수빈 | 7800000
-- 104 | 현우 | 8000000

-- AS로 지정한 별칭은 조회 결과의 열 이름에 적용됩니다.

-- [실습문제 05] FROM → WHERE → SELECT: 행과 열 고르기
-- 문제  employee_id가 104인 직원의 first_name과 salary 두 열만 조회하시오. WHERE가 행을, SELECT가 열을 지정한다는 의미를 설명하시오.
-- [모범답안]
SELECT first_name, salary
FROM employees
WHERE employee_id = 104;
-- 실행 결과 확인 · 총 1행
-- first_name | salary
-- 현우 | 8000000

-- WHERE는 104번 직원 행을 고르고, SELECT는 그 행의 이름과 급여를 표시합니다.

-- [실습문제 06] GROUP BY와 COUNT(*)
-- 문제  부서가 배정된 직원만 대상으로 department_id별 직원 수를 계산하고, 부서 ID 오름차순으로 표시하시오. 결과 열 별칭은 employee_count로
-- 작성하시오.
-- [모범답안]
SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;
-- 실행 결과 확인 · 총 8행
-- 아래는 결과의 처음 3행입니다.
-- department_id | employee_count
-- 10 | 6
-- 20 | 6
-- 30 | 6

-- GROUP BY로 부서를 묶고 COUNT(*)로 각 그룹의 직원 수를 셉니다.

-- [실습문제 07] WHERE를 먼저 적용하는 그룹 집계
-- 문제  재직 중인 직원만 대상으로 부서별 직원 수를 계산하시오. NULL 부서는 제외하고 부서 ID 오름차순으로 표시하시오.
-- [모범답안]
SELECT department_id, COUNT(*) AS active_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;
-- 실행 결과 확인 · 총 8행
-- 아래는 결과의 처음 3행입니다.
-- department_id | active_count
-- 10 | 6
-- 20 | 6
-- 30 | 5

-- WHERE에서 재직 직원만 고른 뒤 부서별로 집계합니다.

-- [실습문제 08] HAVING으로 그룹 필터링
-- 문제  재직 직원이 5명 이상인 부서만 조회하시오. 부서별 재직 인원 수를 표시하고, 인원 내림차순·부서 ID 오름차순으로 정렬하시오.
-- [모범답안]
SELECT department_id, COUNT(*) AS active_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY active_count DESC, department_id ASC;
-- 실행 결과 확인 · 총 8행
-- 아래는 결과의 처음 3행입니다.
-- department_id | active_count
-- 40 | 15
-- 50 | 10
-- 60 | 9

-- WHERE는 직원 행을, HAVING은 집계가 끝난 부서 그룹을 걸러냅니다.

-- [실습문제 09] 부서별 평균 급여 AVG
-- 문제  부서가 배정된 직원의 부서별 평균 급여를 구하고 평균 급여가 높은 순으로 정렬하시오. 결과 열 별칭은 avg_salary로 작성하시오.
-- [모범답안]
SELECT department_id, AVG(salary) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY avg_salary DESC, department_id ASC;
-- 실행 결과 확인 · 총 8행
-- 아래는 결과의 처음 3행입니다.
-- department_id | avg_salary
-- 10 | 6133333.333333333333
-- 40 | 5743750.000000000000
-- 50 | 5381818.181818181818

-- AVG(salary)는 각 부서 그룹의 평균 급여를 계산합니다.

-- [실습문제 10] ORDER BY + LIMIT의 처리 과정
-- 문제  직원 전체 중 급여가 가장 높은 2명의 사번·이름·급여를 조회하시오. 급여 동점이면 사번 오름차순으로 정렬하시오.
-- [모범답안]
SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 2;
-- 실행 결과 확인 · 총 2행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000

-- 급여를 내림차순으로 정렬하고 동점은 사번으로 정리한 뒤 앞에서 두 행을 가져옵니다.

-- [실습문제 11] 전체 SQL 논리적 흐름
-- 문제  부서가 배정된 재직 직원의 부서별 인원을 집계하고, 5명 이상인 그룹 중 인원 상위 3개 부서를 조회하시오. 인원 동점이면 부서 ID 오름차순.
-- [모범답안]
SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY employee_count DESC, department_id ASC
LIMIT 3;
-- 실행 결과 확인 · 총 3행
-- department_id | employee_count
-- 40 | 15
-- 50 | 10
-- 60 | 9

-- WHERE에서 재직자를 고르고 HAVING에서 인원을 검사한 뒤 인원 순으로 상위 3개를 고릅니다.

-- --------------------------------------------------------------------------
-- 소단원 02 | SELECT · WHERE · 조건 검색
-- --------------------------------------------------------------------------

-- [실습문제 12] 비교 연산자 = 와 <>
-- 문제  ① 개발팀(부서 ID 40) 직원의 사번·부서번호를 조회하시오. ② 직무가 인턴(INTERN)이 아닌 직원의 사번·직무를 조회하시오. 각 결과는 사번순 앞의
-- 10행만 표시하시오.
-- [모범답안]
-- ① 개발팀 직원
SELECT employee_id, department_id
FROM employees
WHERE department_id = 40
ORDER BY employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id
-- 104 | 40
-- 123 | 40
-- 124 | 40

-- ② 인턴이 아닌 직원
SELECT employee_id, job_id
FROM employees
WHERE job_id <> 'INTERN'
ORDER BY employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | job_id
-- 100 | CEO
-- 101 | MANAGER
-- 102 | MANAGER

-- =는 같음을, <>는 다름을 비교합니다.

-- [실습문제 13] 비교 연산자 > 와 <
-- 문제  ① 급여가 700만 원 초과인 직원의 사번·급여를 조회하시오. ② 급여가 300만 원 미만인 직원의 사번·급여를 조회하시오. 각각 사번 순으로 표시하시오.
-- [모범답안]
-- ① 700만 원 초과
SELECT employee_id, salary
FROM employees
WHERE salary > 7000000
ORDER BY employee_id;
-- 실행 결과 확인 · 총 9행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | salary
-- 100 | 13300000
-- 101 | 8200000
-- 102 | 8000000

-- ② 300만 원 미만
SELECT employee_id, salary
FROM employees
WHERE salary < 3000000
ORDER BY employee_id;
-- 실행 결과 확인 · 총 5행
-- employee_id | salary
-- 117 | 2400000
-- 137 | 2300000
-- 147 | 2300000
-- 167 | 2200000
-- 168 | 2200000

-- >와 <는 경계값을 제외합니다.

-- [실습문제 14] 비교 연산자 >= 와 <=
-- 문제  ① 급여가 500만 원 이상인 직원, ② 급여가 300만 원 이하인 직원의 사번·급여를 각각 사번 순으로 조회하시오.
-- [모범답안]
-- ① 500만 원 이상
SELECT employee_id, salary
FROM employees
WHERE salary >= 5000000
ORDER BY employee_id;
-- 실행 결과 확인 · 총 32행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | salary
-- 100 | 13300000
-- 101 | 8200000
-- 102 | 8000000

-- ② 300만 원 이하
SELECT employee_id, salary
FROM employees
WHERE salary <= 3000000
ORDER BY employee_id;
-- 실행 결과 확인 · 총 5행
-- employee_id | salary
-- 117 | 2400000
-- 137 | 2300000
-- 147 | 2300000
-- 167 | 2200000
-- 168 | 2200000

-- >=와 <=는 경계값을 포함합니다.

-- [실습문제 15] AND 조건
-- 문제  재직 상태이며 급여가 600만 원 이상인 직원의 사번·이름·급여를 높은 급여 순으로 조회하시오. 동점이면 사번 오름차순.
-- [모범답안]
SELECT employee_id, first_name, salary
FROM employees
WHERE employment_status = '재직'
  AND salary >= 6000000
ORDER BY salary DESC, employee_id;
-- 실행 결과 확인 · 총 17행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- AND의 양쪽 조건을 모두 충족한 직원만 표시합니다.

-- [실습문제 16] OR 조건
-- 문제  부서 ID가 40 또는 50인 직원의 사번·부서를 사번 순으로 조회하시오.
-- [모범답안]
SELECT employee_id, department_id
FROM employees
WHERE department_id = 40
   OR department_id = 50
ORDER BY employee_id;
-- 실행 결과 확인 · 총 27행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id
-- 104 | 40
-- 105 | 50
-- 123 | 40

-- OR의 조건 중 하나 이상을 충족한 직원이 표시됩니다.

-- [실습문제 17] NOT 조건
-- 문제  퇴사 상태가 아닌 직원의 사번·상태를 사번 순으로 조회하시오. 처음 10명만 출력하시오.
-- [모범답안]
SELECT employee_id, employment_status
FROM employees
WHERE NOT employment_status = '퇴사'
ORDER BY employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | employment_status
-- 100 | 재직
-- 101 | 재직
-- 102 | 재직

-- NOT은 뒤 조건의 참·거짓을 뒤집습니다. 조건이 UNKNOWN이면 결과도 UNKNOWN입니다.

-- [실습문제 18] AND/OR 우선순위와 괄호 비교
-- 문제  ① 괄호 없이 "재직이고 40번 부서이거나 50번 부서" 조건을 작성하시오. ② "재직이며 (40번 또는 50번 부서)" 조건을 작성하시오. 두 SQL의 직원 수를
-- COUNT(*)로 비교하시오.
-- [모범답안]
-- ① 괄호 없이 평가
SELECT COUNT(*) AS ungrouped_count
FROM employees
WHERE employment_status = '재직'
  AND department_id = 40
   OR department_id = 50;
-- 실행 결과 확인 · 총 1행
-- ungrouped_count
-- 26

-- ② 두 부서 조건을 괄호로 묶어 평가
SELECT COUNT(*) AS grouped_count
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50);
-- 실행 결과 확인 · 총 1행
-- grouped_count
-- 25

-- AND가 OR에 우선합니다. ①은 부서 50의 비재직자도 포함할 수 있고, ②는 양쪽 부서 모두 재직자만 포함합니다.

-- [실습문제 19] WHERE에서 SELECT 별칭 사용 불가
-- 문제  연봉(salary * 12)을 annual_salary로 표시하고 연봉이 6천만 원을 초과하는 직원을 조회하시오. WHERE에서 annual_salary 별칭을
-- 쓰지 말고 올바른 식을 사용하시오.
-- [모범답안]
SELECT employee_id, salary * 12 AS annual_salary
FROM employees
WHERE salary * 12 > 60000000
ORDER BY annual_salary DESC, employee_id;
-- 실행 결과 확인 · 총 28행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | annual_salary
-- 100 | 159600000
-- 101 | 98400000
-- 102 | 96000000

-- WHERE에서는 원래 식으로 필터링하고, ORDER BY에서는 SELECT에서 붙인 별칭을 사용할 수 있습니다.

-- [실습문제 20] IN으로 여러 부서 선택
-- 문제  부서번호가 40·50·60 중 하나인 직원의 사번·부서를 조회하고 부서·사번 순으로 정렬하시오.
-- [모범답안]
SELECT employee_id, department_id
FROM employees
WHERE department_id IN (40, 50, 60)
ORDER BY department_id, employee_id;
-- 실행 결과 확인 · 총 36행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id
-- 104 | 40
-- 123 | 40
-- 124 | 40

-- IN은 한 열에서 여러 후보값을 확인합니다.

-- [실습문제 21] NOT IN과 목록 속 NULL
-- 문제  ① 부서가 40·50번이 아닌 직원을 조회하되 NULL 부서는 따로 포함하시오. ② NOT IN (40, NULL)을 사용할 때 왜 정상적인 다른 부서가 제외되는지
-- 주석으로 설명하시오.
-- [모범답안]
SELECT employee_id, department_id
FROM employees
WHERE department_id NOT IN (40, 50)
   OR department_id IS NULL
ORDER BY employee_id;
-- 실행 결과 확인 · 총 42행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id
-- 100 | 10
-- 101 | 10
-- 102 | 20

-- NOT IN (40, NULL)은 40이 아닌 부서도 NULL과 비교하게 되어 UNKNOWN입니다. WHERE는 TRUE인 행만 표시합니다.

-- [실습문제 22] BETWEEN 숫자 범위
-- 문제  급여가 400만 원부터 600만 원까지(양 끝값 포함)인 직원의 사번·급여를 조회하고 급여 오름차순으로 정렬하시오.
-- [모범답안]
SELECT employee_id, salary
FROM employees
WHERE salary BETWEEN 4000000 AND 6000000
ORDER BY salary, employee_id;
-- 실행 결과 확인 · 총 38행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | salary
-- 110 | 4000000
-- 112 | 4000000
-- 162 | 4000000

-- BETWEEN은 400만 원과 600만 원을 모두 포함합니다.

-- [실습문제 23] BETWEEN DATE 범위
-- 문제  입사일이 2024-01-01부터 2024-12-31까지인 직원의 사번·이름·입사일을 입사일·사번 순으로 조회하시오.
-- [모범답안]
SELECT employee_id, first_name, hire_date
FROM employees
WHERE hire_date BETWEEN DATE '2024-01-01' AND DATE '2024-12-31'
ORDER BY hire_date, employee_id;
-- 실행 결과 확인 · 총 13행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | hire_date
-- 159 | 가은 | 2024-01-01
-- 156 | 태윤 | 2024-01-22
-- 131 | 은지 | 2024-06-05

-- hire_date는 DATE 열이므로 12월 31일도 포함됩니다.

-- [실습문제 24] TIMESTAMP 종료일 포함의 함정
-- 문제  2024-12-31 오후 2시 30분이 ① BETWEEN 2024-01-01과 2024-12-31 사이인지, ② 2025-01-01 미만 범위에 해당하는지 각각
-- SQL로 확인하시오. (독립적인 TIMESTAMP 리터럴 사용)
-- [모범답안]
-- ① 12월 31일 00:00:00까지 포함
SELECT TIMESTAMP '2024-12-31 14:30:00'
       BETWEEN TIMESTAMP '2024-01-01 00:00:00'
           AND TIMESTAMP '2024-12-31 00:00:00' AS between_result;
-- 실행 결과 확인 · 총 1행
-- between_result
-- false

-- ② 다음 해 1월 1일 00:00:00 미만
SELECT TIMESTAMP '2024-12-31 14:30:00' >= TIMESTAMP '2024-01-01'
   AND TIMESTAMP '2024-12-31 14:30:00' < TIMESTAMP '2025-01-01' AS half_open_result;
-- 실행 결과 확인 · 총 1행
-- half_open_result
-- true

-- TIMESTAMP는 시각까지 비교합니다. 종료일 전체를 포함하려면 다음 날 0시 미만을 조건으로 씁니다.

-- [실습문제 25] LIKE %: 접두·접미·포함 검색
-- 문제  ① 이름이 '지'로 시작하는 직원 ② 이름이 '연'으로 끝나는 직원 ③ 이메일에 'hd-example'이 들어 있는 직원의 사번·해당 열을 각각 조회하시오.
-- [모범답안]
-- ① '지'로 시작
SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '지%'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 7행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name
-- 102 | 지훈
-- 105 | 지은
-- 114 | 지민

-- ② '연'으로 끝남
SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '%연'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 3행
-- employee_id | first_name
-- 101 | 서연
-- 117 | 소연
-- 164 | 나연

-- ③ 이메일에 'hd-example' 포함
SELECT employee_id, email
FROM employees
WHERE email LIKE '%hd-example%'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 69행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | email
-- 100 | employee100@hd-example.com
-- 101 | employee101@hd-example.com
-- 102 | employee102@hd-example.com

-- %는 문자가 없거나 여러 개인 경우와 일치합니다. %를 붙이는 위치가 시작·끝·포함 조건을 결정합니다.

-- [실습문제 26] LIKE _: 정확히 한 문자
-- 문제  first_name이 '지'로 시작하고 정확히 두 글자인 직원과, 두 번째 글자가 '연'인 직원을 각각 검색하시오. 사번·이름을 출력하시오.
-- [모범답안]
-- ① '지'로 시작하는 두 글자 이름
SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '지_'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 7행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name
-- 102 | 지훈
-- 105 | 지은
-- 114 | 지민

-- ② 둘째 글자가 '연'인 이름
SELECT employee_id, first_name
FROM employees
WHERE first_name LIKE '_연%'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 3행
-- employee_id | first_name
-- 101 | 서연
-- 117 | 소연
-- 164 | 나연

-- _는 정확히 한 글자와 일치하고 %는 뒤에 글자가 더 오는 경우도 허용합니다. 두 글자로 한정할 때는 '_연'을 씁니다.

-- [실습문제 27] ILIKE: 대소문자 무시
-- 문제  이메일에 employee12가 포함된 직원의 사번·이메일을 대문자 검색 패턴 EMPLOYEE12로 조회하시오. LIKE와 ILIKE의 차이를 주석으로 설명하시오.
-- [모범답안]
SELECT employee_id, email
FROM employees
WHERE email ILIKE '%EMPLOYEE12%'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | email
-- 120 | employee120@hd-example.com
-- 121 | employee121@hd-example.com
-- 122 | employee122@hd-example.com

-- LIKE는 대소문자를 구분하고 PostgreSQL의 ILIKE는 대소문자를 무시합니다.

-- --------------------------------------------------------------------------
-- 소단원 03 | NULL과 대체 함수
-- --------------------------------------------------------------------------

-- [실습문제 28] NULL·0·빈 문자열의 차이
-- 문제  SQL로 NULL, 숫자 0, 빈 문자열('')이 각각 NULL인지 IS NULL을 이용해 확인하시오. 세 결과 열의 별칭을 null_check,
-- zero_check, empty_check로 하시오.
-- [모범답안]
SELECT NULL IS NULL AS null_check,
       0 IS NULL AS zero_check,
       '' IS NULL AS empty_check;
-- 실행 결과 확인 · 총 1행
-- null_check | zero_check | empty_check
-- true | false | false

-- NULL은 값이 없거나 알려지지 않은 상태입니다. 숫자 0과 빈 문자열은 값입니다.

-- [실습문제 29] IS NULL로 연락처 미등록자 조회
-- 문제  전화번호가 NULL인 직원의 사번·이름·전화번호를 사번 순으로 조회하시오.
-- [모범답안]
SELECT employee_id, first_name, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;
-- 실행 결과 확인 · 총 7행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | phone_number
-- 108 | 준호 | NULL
-- 117 | 소연 | NULL
-- 126 | 은우 | NULL

-- IS NULL을 사용하면 값이 비어 있는 행을 찾을 수 있습니다.

-- [실습문제 30] IS NOT NULL로 연락처 등록자 조회
-- 문제  전화번호가 있는 직원의 수를 등록인원이라는 별칭으로 조회하시오.
-- [모범답안]
SELECT COUNT(*) AS 등록인원
FROM employees
WHERE phone_number IS NOT NULL;
-- 실행 결과 확인 · 총 1행
-- 등록인원
-- 62

-- IS NOT NULL로 전화번호 값이 있는 행을 남긴 뒤 COUNT(*)로 셉니다.

-- [실습문제 31] = NULL의 UNKNOWN 확인
-- 문제  ① WHERE phone_number = NULL로 직원 수를 세어 보고 ② WHERE phone_number IS NULL로 다시 세어 보시오. 두 결과가 다른
-- 이유를 주석으로 설명하시오.
-- [모범답안]
-- ① = NULL로 비교
SELECT COUNT(*) AS equal_null_count
FROM employees
WHERE phone_number = NULL;
-- 실행 결과 확인 · 총 1행
-- equal_null_count
-- 0

-- ② IS NULL로 검사
SELECT COUNT(*) AS is_null_count
FROM employees
WHERE phone_number IS NULL;
-- 실행 결과 확인 · 총 1행
-- is_null_count
-- 7

-- = NULL은 UNKNOWN을 반환합니다. WHERE는 TRUE인 행만 남기므로 NULL 여부는 IS NULL로 검사합니다.

-- [실습문제 32] COALESCE로 미등록 연락처 표시
-- 문제  직원의 사번·이름·전화번호를 조회하되 번호가 NULL이면 '미등록'으로 표시하시오. 10명만 출력하시오.
-- [모범답안]
SELECT employee_id, first_name,
       COALESCE(phone_number, '미등록') AS 연락처
FROM employees
ORDER BY employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | 연락처
-- 100 | 민수 | 010-3400-5300
-- 101 | 서연 | 010-3413-5343
-- 102 | 지훈 | 010-3426-5386

-- COALESCE는 앞에서부터 첫 번째 NULL이 아닌 값을 반환합니다.

-- [실습문제 33] NULLIF: 값이 같으면 NULL
-- 문제  NULLIF(0,0), NULLIF(2,0)의 결과를 확인하고, 10을 0으로 나누는 오류를 방지하는 표현식을 작성하시오.
-- [모범답안]
-- ① 두 값 비교
SELECT NULLIF(0, 0) AS same_value,
       NULLIF(2, 0) AS different_value;
-- 실행 결과 확인 · 총 1행
-- same_value | different_value
-- NULL | 2

-- ② 분모가 0일 때 NULL 반환
SELECT 10 / NULLIF(0, 0) AS safe_division;
-- 실행 결과 확인 · 총 1행
-- safe_division
-- NULL

-- NULLIF(분모, 0)은 분모가 0일 때 NULL을 반환하므로 0으로 나누는 오류를 피할 수 있습니다.

-- [실습문제 34] NULL이 포함된 계산과 비교 결과
-- 문제  NULL + 100, NULL || '문자', NULL = NULL의 결과를 각각 확인하시오.
-- [모범답안]
SELECT NULL + 100 AS null_add,
       NULL || '문자' AS null_concat,
       NULL = NULL AS null_compare;
-- 실행 결과 확인 · 총 1행
-- null_add | null_concat | null_compare
-- NULL | NULL | NULL

-- 덧셈과 문자열 연결 결과는 NULL이며, NULL = NULL은 비교 결과를 알 수 없어 UNKNOWN입니다.

-- --------------------------------------------------------------------------
-- 소단원 04 | 중복 제거 · 정렬 · 페이징
-- --------------------------------------------------------------------------

-- [실습문제 35] DISTINCT: 한 열 중복 제거
-- 문제  employees에 존재하는 department_id를 중복 없이 조회하시오. NULL 부서는 제외하고 ID 오름차순으로 정렬하시오.
-- [모범답안]
SELECT DISTINCT department_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id;
-- 실행 결과 확인 · 총 8행
-- 아래는 결과의 처음 3행입니다.
-- department_id
-- 10
-- 20
-- 30

-- DISTINCT는 조회 결과에서 같은 부서 ID를 한 번만 보여 줍니다.

-- [실습문제 36] DISTINCT: 두 열의 조합
-- 문제  department_id와 job_id의 중복 없는 조합을 조회하시오. NULL 부서는 제외하고 부서·직무 순으로 정렬하시오.
-- [모범답안]
SELECT DISTINCT department_id, job_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id, job_id;
-- 실행 결과 확인 · 총 25행
-- 아래는 결과의 처음 3행입니다.
-- department_id | job_id
-- 10 | ADMIN
-- 10 | CEO
-- 10 | HR

-- DISTINCT는 부서 ID와 직무 코드의 조합이 같은 행을 하나로 줄입니다.

-- [실습문제 37] ORDER BY ASC·DESC
-- 문제  ① 사번 오름차순 앞 5명 ② 급여 내림차순 앞 5명을 각각 출력하시오. 각각 사번·이름·급여를 표시하시오.
-- [모범답안]
-- ① 사번이 작은 직원부터
SELECT employee_id, first_name, salary
FROM employees
ORDER BY employee_id ASC
LIMIT 5;
-- 실행 결과 확인 · 총 5행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 103 | 수빈 | 7800000
-- 104 | 현우 | 8000000

-- ② 급여가 높은 직원부터
SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 5;
-- 실행 결과 확인 · 총 5행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000

-- ASC는 오름차순, DESC는 내림차순입니다. 같은 급여는 사번으로 순서를 정합니다.

-- [실습문제 38] 여러 열로 정렬하기
-- 문제  부서가 배정된 직원의 사번·부서·급여를 조회하시오. 부서 오름차순, 같은 부서에서는 급여 내림차순, 동점은 사번 오름차순.
-- [모범답안]
SELECT employee_id, department_id, salary
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id ASC, salary DESC, employee_id ASC;
-- 실행 결과 확인 · 총 67행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id | salary
-- 100 | 10 | 13300000
-- 101 | 10 | 8200000
-- 110 | 10 | 4000000

-- 왼쪽부터 부서, 급여, 사번 순으로 정렬 기준을 적용합니다.

-- [실습문제 39] NULLS FIRST와 NULLS LAST
-- 문제  commission_pct를 내림차순으로 정렬하여 ① NULL을 앞에 ② NULL을 뒤에 두는 SQL을 각각 작성하시오. 사번·수수료율을 10행씩 조회하시오.
-- [모범답안]
-- ① NULL을 앞에 배치
SELECT employee_id, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS FIRST, employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | commission_pct
-- 100 | NULL
-- 101 | NULL
-- 102 | NULL

-- ② NULL을 뒤에 배치
SELECT employee_id, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS LAST, employee_id
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | commission_pct
-- 148 | 0.10
-- 152 | 0.10
-- 155 | 0.10

-- PostgreSQL에서 DESC의 기본은 NULLS FIRST입니다. 뒤로 보내려면 NULLS LAST를 지정합니다.

-- [실습문제 40] LIMIT으로 상위 N명 조회
-- 문제  급여가 높은 직원 10명을 사번·이름·급여로 출력하시오. 급여 동점은 사번 오름차순.
-- [모범답안]
SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- ORDER BY로 급여 순서를 정한 뒤 LIMIT으로 처음 10행을 가져옵니다.

-- [실습문제 41] OFFSET: 1·2·3페이지 조회
-- 문제  직원을 사번 오름차순으로 정렬하여 한 페이지에 10명씩 1·2·3페이지를 각각 조회하시오. 사번·이름을 표시하시오.
-- [모범답안]
-- ① 1페이지
SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 0;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name
-- 100 | 민수
-- 101 | 서연
-- 102 | 지훈

-- ② 2페이지
SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name
-- 110 | 태현
-- 111 | 다은
-- 112 | 승민

-- ③ 3페이지
SELECT employee_id, first_name FROM employees
ORDER BY employee_id LIMIT 10 OFFSET 20;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name
-- 120 | 재현
-- 121 | 예준
-- 122 | 지아

-- OFFSET은 건너뛸 행의 개수입니다. (페이지 번호 - 1) × 페이지당 행 수로 계산합니다.

-- [실습문제 42] 정렬·중복·페이징 종합
-- 문제  재직 직원의 직무(job_id) 목록을 중복 없이 구하고 직무 코드 오름차순으로 정렬하여 앞의 5개만 조회하시오.
-- [모범답안]
SELECT DISTINCT job_id
FROM employees
WHERE employment_status = '재직'
ORDER BY job_id
LIMIT 5;
-- 실행 결과 확인 · 총 5행
-- job_id
-- ADMIN
-- CEO
-- CS
-- DATA
-- DEV

-- 재직자 행만 남긴 뒤 직무 코드 중복을 제거하고, 코드 순으로 앞의 5개를 가져옵니다.

-- [실습문제 43] SQL 가독성: 여러 절의 줄바꿈
-- 문제  재직 중이고 부서가 40 또는 50이며 급여가 500만 원 이상인 직원의 사번·부서·급여를 조회하시오. SQL 키워드·조건 괄호·들여쓰기를 사용하고 급여 내림차순
-- 앞 5명을 표시하시오.
-- [모범답안]
SELECT employee_id, department_id, salary
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50)
  AND salary >= 5000000
ORDER BY salary DESC, employee_id ASC
LIMIT 5;
-- 실행 결과 확인 · 총 5행
-- employee_id | department_id | salary
-- 104 | 40 | 8000000
-- 105 | 50 | 7800000
-- 124 | 40 | 6800000
-- 146 | 50 | 6800000
-- 133 | 40 | 6600000

-- 괄호로 두 부서 조건을 묶고, 묶음 전체에 재직 상태와 급여 조건을 함께 적용합니다.
