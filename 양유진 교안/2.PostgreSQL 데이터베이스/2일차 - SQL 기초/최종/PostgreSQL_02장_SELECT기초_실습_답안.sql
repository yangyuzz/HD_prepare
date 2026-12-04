-- PostgreSQL 02장 | SELECT 기초 | 실습 | 모범답안 (20문항)
-- 실행 환경: PostgreSQL / DBeaver, UTF-8
-- 준비: hd에 연결하고 hd_sample_data.sql이 적재되었는지 확인하세요.
-- 예상 결과는 초기 샘플 기준입니다. 화면에 표시되는 행 수와 값으로 답을 확인하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 도구에 따라 TRUE/FALSE는 t/f로 보일 수 있습니다.
-- 01~05번은 개념 확인, 06~20번은 SQL 작성입니다. 같은 번호의 답안은 직접 풀고 확인하세요.

-- -----------------------------------------------------------------------------

-- 소단원 01 | SQL 분류 · 논리적 처리 · 그룹화

-- [실습 01] SQL의 분류와 조회 목적
-- ------------------------------------------------------------------------------
-- 문제: SELECT, INSERT, CREATE가 각각 어떤 SQL 분류인지 작성하고 SELECT가 하는 일을 간단히 설명하시오.
-- 학습 요소: SQL 분류

-- 모범답안

-- SELECT는 DQL이며 조건에 맞는 행과 필요한 열을 조회합니다.
-- INSERT는 DML이며 테이블에 행을 추가합니다.
-- CREATE는 DDL이며 테이블 등 데이터베이스 객체를 생성합니다.

-- -----------------------------------------------------------------------------

-- [실습 02] SQL 작성과 처리 순서
-- ------------------------------------------------------------------------------
-- 문제: SELECT·FROM·WHERE·GROUP BY·HAVING·ORDER BY·LIMIT의 작성 순서와 처리 순서를 각각 정리하고 DISTINCT의 처리 위치를 설명하시오.
-- 학습 요소: SQL 논리적 처리

-- 모범답안

-- 작성 순서   SELECT [DISTINCT] → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT
-- 처리 순서   FROM → WHERE → GROUP BY → HAVING → SELECT → DISTINCT → ORDER BY → LIMIT
-- DISTINCT는 SELECT 바로 뒤에 쓰며, SELECT 결과의 중복을 ORDER BY 전에 제거합니다.

-- -----------------------------------------------------------------------------

-- [실습 03] WHERE와 HAVING
-- ------------------------------------------------------------------------------
-- 문제: 급여 500만 원 이상의 개별 직원만 남길 때와 직원이 5명 이상인 부서 그룹만 남길 때 사용할 절을 구분하시오.
-- 학습 요소: WHERE · HAVING

-- 모범답안

-- WHERE salary >= 5000000   그룹화 전에 조건에 맞는 직원 행을 남깁니다.
-- HAVING COUNT(*) >= 5      그룹화 후 직원이 5명 이상인 부서 그룹을 남깁니다.

-- -----------------------------------------------------------------------------

-- 소단원 02 | SELECT · WHERE · 조건 검색

-- [실습 04] SELECT 별칭과 SELECT *
-- ------------------------------------------------------------------------------
-- 문제: WHERE에서 같은 SELECT 절의 별칭을 사용할 수 없는 이유, ORDER BY에서 가능한 이유를 설명하고 SELECT *가 실무에서 불리한 이유 2가지를 작성하시오.
-- 학습 요소: 별칭 · SELECT *

-- 모범답안

-- WHERE는 같은 SELECT의 별칭을 붙이기 전에 평가하므로 원래 열이나 계산식을 씁니다.
-- ORDER BY에서는 출력 열 별칭을 정렬 기준으로 사용할 수 있습니다.
-- SELECT *는 필요 없는 열까지 가져오고, 테이블 구조가 바뀌면 반환 열도 바뀔 수 있습니다.

-- -----------------------------------------------------------------------------

-- [실습 05] AND/OR 우선순위
-- ------------------------------------------------------------------------------
-- 문제: A OR B AND C는 괄호가 없으면 어떻게 평가되는지 작성하고, 괄호가 필요한 이유를 설명하시오.
-- 학습 요소: AND · OR

-- 모범답안

-- A OR (B AND C)로 해석됩니다. AND가 OR보다 먼저 평가됩니다.
-- (A OR B) AND C가 의도라면 괄호로 A와 B를 먼저 묶습니다.

-- -----------------------------------------------------------------------------

-- [실습 06] IN·NOT IN과 NULL
-- 문제: employees에서 부서가 40 또는 50인 직원의 사번과 부서번호를 조회하시오.
-- IN을 사용하고 사번 오름차순의 처음 5행을 표시하시오.
-- 개념 확인: NOT IN (40, NULL)에 NULL이 있을 때의 결과를 주석으로 설명하시오.

-- 모범답안

SELECT employee_id, department_id
FROM employees
WHERE department_id IN (40, 50)
ORDER BY employee_id
LIMIT 5;

-- 부서 40 또는 50을 찾는 조건은 department_id IN (40, 50)입니다.
-- NOT IN (40, NULL)에서는 40과 일치하지 않아도 NULL과의 비교가 UNKNOWN입니다.
-- WHERE는 TRUE인 행만 남기므로 40이 아닌 부서도 조회되지 않습니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | department_id
-- 104 | 40
-- 105 | 50
-- 123 | 40
-- 124 | 40
-- 125 | 40

-- -----------------------------------------------------------------------------

-- [실습 07] BETWEEN: 숫자와 날짜 경계
-- 문제: employees에서 급여가 400만 원 이상 600만 원 이하인 직원의 사번·급여를 조회하시오.
-- BETWEEN을 사용하고 사번 오름차순의 처음 5행을 표시하시오.
-- 개념 확인: 위 BETWEEN을 비교식으로 바꾸고, TIMESTAMP로 종료일 하루를 포함하는 조건을 설명하시오.

-- 모범답안

SELECT employee_id, salary
FROM employees
WHERE salary BETWEEN 4000000 AND 6000000
ORDER BY employee_id
LIMIT 5;

-- salary BETWEEN 4000000 AND 6000000은 아래 조건과 같습니다.
-- salary >= 4000000 AND salary <= 6000000
-- 2024년 마지막 날 전체를 포함하려면 시작 이상, 2025년 첫날 미만으로 비교합니다.
-- event_time >= TIMESTAMP '2024-01-01'
-- AND event_time < TIMESTAMP '2025-01-01'

-- 예상 실행 결과 | 총 5행
-- employee_id | salary
-- 110 | 4000000
-- 112 | 4000000
-- 114 | 4200000
-- 115 | 4200000
-- 118 | 4600000

-- -----------------------------------------------------------------------------

-- [실습 08] LIKE·ILIKE의 비교
-- 문제: employees에서 이메일에 'EMPLOYEE12'가 들어 있는 직원의 사번·이메일을 조회하시오.
-- 대소문자를 구분하지 않고 사번 오름차순의 처음 5행을 표시하시오.
-- 개념 확인: LIKE에서 %와 _가 나타내는 문자 수를 주석으로 쓰시오.

-- 모범답안

SELECT employee_id, email
FROM employees
WHERE email ILIKE '%EMPLOYEE12%'
ORDER BY employee_id
LIMIT 5;

-- %는 0개 이상의 임의 문자, _는 정확히 1개의 임의 문자와 일치합니다.
-- 대소문자를 무시하는 조건은 email ILIKE '%EMPLOYEE12%'입니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | email
-- 120 | employee120@hd-example.com
-- 121 | employee121@hd-example.com
-- 122 | employee122@hd-example.com
-- 123 | employee123@hd-example.com
-- 124 | employee124@hd-example.com

-- -----------------------------------------------------------------------------

-- 소단원 03 | NULL과 대체 함수

-- [실습 09] NULL의 비교·대체
-- 문제: employees에서 전화번호가 NULL인 직원만 조회하시오. 사번·이름·연락처를 출력하되
-- NULL인 연락처는 '미등록'으로 표시하시오. 사번 오름차순의 처음 5행을 조회하시오.
-- 개념 확인: NULL, 0, 빈 문자열의 차이와 0으로 나누기를 막는 함수명을 주석으로 쓰시오.

-- 모범답안

SELECT employee_id, first_name,
       COALESCE(phone_number, '미등록') AS 연락처
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id
LIMIT 5;

-- NULL은 값이 없거나 미정임을 나타냅니다. 0과 ''는 각각 숫자와 길이 0인 문자열입니다.
-- 전화번호가 없는 조건은 phone_number IS NULL입니다.
-- 화면 표시용 대체 값은 COALESCE(phone_number, '미등록')으로 지정합니다.
-- 예를 들어 10 / NULLIF(0, 0)은 분모가 NULL이 되므로 오류 없이 NULL을 반환합니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name | 연락처
-- 108 | 준호 | 미등록
-- 117 | 소연 | 미등록
-- 126 | 은우 | 미등록
-- 135 | 혜진 | 미등록
-- 144 | 서준 | 미등록

-- -----------------------------------------------------------------------------

-- 소단원 04 | 중복 제거 · 정렬 · 페이징

-- [실습 10] DISTINCT와 ORDER BY
-- 문제: employees에서 부서번호·직무 코드의 중복 없는 조합을 조회하시오. 미배정 부서는 제외하시오.
-- 부서번호, 직무 코드 오름차순의 처음 5행을 표시하시오.
-- 개념 확인: ORDER BY salary DESC, employee_id ASC의 정렬 우선순위를 설명하시오.

-- 모범답안

SELECT DISTINCT department_id, job_id
FROM employees
WHERE department_id IS NOT NULL
ORDER BY department_id, job_id
LIMIT 5;

-- SELECT DISTINCT는 (department_id, job_id) 조합이 같은 행을 한 번만 표시합니다.
-- ORDER BY salary DESC, employee_id ASC는 급여부터 내림차순으로 정렬하고, 동점에서 사번을 오름차순으로 정렬합니다.

-- 예상 실행 결과 | 총 5행
-- department_id | job_id
-- 10 | ADMIN
-- 10 | CEO
-- 10 | HR
-- 10 | MANAGER
-- 20 | ADMIN

-- -----------------------------------------------------------------------------

-- [실습 11] NULLS FIRST/LAST 선택
-- 문제: employees의 사번·수수료율을 수수료율이 높은 순서로 조회하시오. NULL은 마지막에 두고,
-- 수수료율이 같으면 사번이 작은 직원이 먼저 오도록 정렬하여 처음 5행을 표시하시오.
-- 개념 확인: PostgreSQL에서 DESC의 기본 NULL 위치를 주석으로 설명하시오.

-- 모범답안

SELECT employee_id, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS LAST, employee_id ASC
LIMIT 5;

-- PostgreSQL의 DESC에서 기본 NULL 위치는 맨 앞(NULLS FIRST)입니다.
-- NULL을 뒤로 보내려면 ORDER BY commission_pct DESC NULLS LAST를 사용합니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | commission_pct
-- 148 | 0.10
-- 152 | 0.10
-- 155 | 0.10
-- 150 | 0.07
-- 154 | 0.07

-- -----------------------------------------------------------------------------

-- [실습 12] LIMIT·OFFSET 페이징
-- 문제: employees를 사번 오름차순으로 정렬하고 페이지당 10건씩 표시하시오.
-- 3페이지의 사번과 이름을 조회하는 SQL을 작성하시오.
-- 개념 확인: 건너뛸 행 수와 ORDER BY가 필요한 이유를 주석으로 설명하시오.

-- 모범답안

SELECT employee_id, first_name
FROM employees
ORDER BY employee_id
LIMIT 10 OFFSET 20;

-- 3페이지 전에 (3 - 1) × 10 = 20행을 건너뜁니다.
-- 사번처럼 고유한 열로 정렬하면 같은 데이터에서 페이지 경계가 일정합니다.

-- 예상 실행 결과 | 총 10행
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

-- 추가 실습 | 조회와 집계

-- [실습 13] 내림차순 정렬 후 상위 6명 조회
-- 교안 설명: 24쪽, 43쪽, 45쪽
-- 문제: employees에서 사번, 이름(first_name), 급여를 각각 사번, 이름, 월급으로 표시하시오.
-- 월급이 높은 순으로 6명을 조회하되 동점이면 사번이 작은 직원이 먼저 나오도록 하시오.

-- 모범답안

SELECT employee_id AS 사번, first_name AS 이름, salary AS 월급
FROM employees
ORDER BY 월급 DESC, 사번 ASC
LIMIT 6;

-- 예상 실행 결과 | 총 6행
-- 사번 | 이름 | 월급
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000
-- 108 | 준호 | 7900000

-- -----------------------------------------------------------------------------

-- [실습 14] 날짜 범위로 2025년 입사자 찾기
-- 교안 설명: 25쪽, 32쪽, 33쪽, 43쪽
-- 문제: employees에서 2025년 1월 1일부터 12월 31일까지 입사한 직원의 사번·이름(first_name)·입사일을 조회하시오.
-- 입사일 오름차순으로 정렬하고, 입사일이 같으면 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, hire_date
FROM employees
WHERE hire_date BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
ORDER BY hire_date, employee_id;

-- 예상 실행 결과 | 총 2행
-- employee_id | first_name | hire_date
-- 113 | 유진 | 2025-04-06
-- 116 | 건우 | 2025-04-12

-- -----------------------------------------------------------------------------

-- [실습 15] 고용 상태별 인원 집계
-- 교안 설명: 12쪽, 13쪽
-- 문제: employees에서 고용 상태(employment_status)별 직원 수를 조회하시오. 결과에는 고용 상태와 직원수를 표시하고 고용 상태 오름차순으로 정렬하시오.

-- 모범답안

SELECT employment_status, COUNT(*) AS 직원수
FROM employees
GROUP BY employment_status
ORDER BY employment_status;

-- 예상 실행 결과 | 총 3행
-- employment_status | 직원수
-- 재직 | 65
-- 퇴사 | 2
-- 휴직 | 2

-- -----------------------------------------------------------------------------

-- [실습 16] 부서별 평균 급여 구하기
-- 교안 설명: 12쪽, 13쪽, 43쪽
-- 문제: employees에서 부서가 배정된 직원만 대상으로 부서별 평균 급여를 구하시오.
-- 부서번호와 평균급여를 표시하되 평균급여가 높은 순으로 정렬하고, 동점이면 부서번호가 작은 순으로 정렬하시오.

-- 모범답안

SELECT department_id, AVG(salary) AS 평균급여
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 평균급여 DESC, department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 평균급여
-- 10 | 6133333.333333333333
-- 40 | 5743750.000000000000
-- 50 | 5381818.181818181818
-- 70 | 5100000.000000000000
-- 60 | 4888888.888888888889
-- 30 | 4866666.666666666667
-- 20 | 4350000.000000000000
-- 80 | 4216666.666666666667

-- -----------------------------------------------------------------------------

-- [실습 17] 퇴사자만 남겨 부서별로 집계
-- 교안 설명: 12쪽, 13쪽, 15쪽
-- 문제: employees에서 고용 상태가 '퇴사'이고 부서가 배정된 직원만 대상으로 부서별 퇴사자 수를 구하시오.
-- 부서번호와 퇴사자수를 부서번호 오름차순으로 조회하시오.

-- 모범답안

SELECT department_id, COUNT(*) AS 퇴사자수
FROM employees
WHERE employment_status = '퇴사'
  AND department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | 퇴사자수
-- 40 | 1
-- 70 | 1

-- -----------------------------------------------------------------------------

-- [실습 18] 직원이 3명 이상인 직무만 표시
-- 교안 설명: 12쪽, 14쪽, 16쪽
-- 문제: employees에서 직무별 직원 수를 구하고, 직원이 3명 이상인 직무만 조회하시오.
-- 직무 코드와 직원수를 표시하고, 직원수가 많은 순으로 정렬하되 동점이면 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id, COUNT(*) AS 직원수
FROM employees
GROUP BY job_id
HAVING COUNT(*) >= 3
ORDER BY 직원수 DESC, job_id;

-- 예상 실행 결과 | 총 10행 (처음 8행 표시)
-- job_id | 직원수
-- DEV | 14
-- DATA | 9
-- MANAGER | 8
-- SALES | 8
-- MKT | 6
-- ADMIN | 5
-- CS | 5
-- INTERN | 5

-- -----------------------------------------------------------------------------

-- [실습 19] 입사일 조건과 집계 결과 조건 함께 적용
-- 교안 설명: 12쪽, 14쪽, 15쪽, 33쪽
-- 문제: employees에서 2021년 1월 1일부터 2025년 12월 31일까지 입사한 직원만 대상으로 직무별 입사 인원을 구하시오.
-- 입사 인원이 3명 이상인 직무의 직무 코드·입사인원을 조회하시오. 입사인원이 많은 순으로 정렬하고, 동점이면 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id, COUNT(*) AS 입사인원
FROM employees
WHERE hire_date BETWEEN DATE '2021-01-01' AND DATE '2025-12-31'
GROUP BY job_id
HAVING COUNT(*) >= 3
ORDER BY 입사인원 DESC, job_id;

-- 예상 실행 결과 | 총 6행
-- job_id | 입사인원
-- DEV | 9
-- DATA | 6
-- MKT | 4
-- CS | 3
-- HR | 3
-- INTERN | 3

-- -----------------------------------------------------------------------------

-- [실습 20] 조건에 맞는 직원이 많은 직무 상위 3개
-- 교안 설명: 14쪽, 15쪽, 19쪽, 20쪽, 45쪽
-- 문제: employees에서 급여가 400만 원 이상인 직원만 대상으로 직무별 인원을 구하시오. 해당 인원이 2명 이상인 직무만 남기시오.
-- 직무 코드와 해당인원을 표시하고, 해당인원이 많은 순으로 상위 3개 직무를 조회하시오. 동점이면 직무 코드가 작은 직무를 먼저 표시하시오.

-- 모범답안

SELECT job_id, COUNT(*) AS 해당인원
FROM employees
WHERE salary >= 4000000
GROUP BY job_id
HAVING COUNT(*) >= 2
ORDER BY 해당인원 DESC, job_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- job_id | 해당인원
-- DEV | 14
-- DATA | 9
-- MANAGER | 8

-- 문서 끝
