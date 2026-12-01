-- ==========================================================================
-- PostgreSQL 4장 SELECT 기초 | 과제문제 | 학생용 모범답안
-- 12문항 · hd 데이터베이스 · PostgreSQL / DBeaver · UTF-8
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

-- [과제문제 01] 조건별 직원 조회 보고서
-- 문제  재직 중인 직원 중 급여 600만 원 이상인 직원의 사번·이름·급여를 각각 사번·이름·급여라는 별칭으로 출력하시오. 급여 내림차순, 동점 사번 오름차순, 상위
-- 10명만 표시하시오.
-- [모범답안]
SELECT employee_id AS 사번, first_name AS 이름, salary AS 급여
FROM employees
WHERE employment_status = '재직'
  AND salary >= 6000000
ORDER BY 급여 DESC, 사번 ASC
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- 사번 | 이름 | 급여
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 재직 여부와 급여를 필터링한 뒤 급여와 사번 순으로 상위 10명을 고릅니다.

-- [과제문제 02] 재직 직원 부서별 집계
-- 문제  부서가 배정된 재직 직원만 대상으로 부서별 인원을 세시오. 재직자 5명 이상인 부서만 남기고 인원 내림차순, 부서 ID 오름차순으로 조회하시오.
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

-- WHERE로 집계 대상 직원을 고르고 HAVING으로 재직자가 5명 이상인 부서를 고릅니다.

-- --------------------------------------------------------------------------
-- 소단원 02 | SELECT · WHERE · 조건 검색
-- --------------------------------------------------------------------------

-- [과제문제 03] 논리 연산자와 괄호
-- 문제  재직 중이며 부서가 40 또는 50에 속한 직원의 사번·부서·상태를 사번 순으로 조회하시오. AND와 OR, 괄호를 반드시 사용하시오.
-- [모범답안]
SELECT employee_id, department_id, employment_status
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50)
ORDER BY employee_id;
-- 실행 결과 확인 · 총 25행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id | employment_status
-- 104 | 40 | 재직
-- 105 | 50 | 재직
-- 123 | 40 | 재직

-- 괄호 안의 부서 조건을 하나의 묶음으로 보고 재직 상태와 AND로 연결합니다.

-- [과제문제 04] IN + BETWEEN 동시 사용
-- 문제  부서가 40·50·60 중 하나이며 급여가 450만~650만 원(경계 포함)인 직원의 사번·부서·급여를 부서 오름차순, 급여 내림차순으로 조회하시오.
-- [모범답안]
SELECT employee_id, department_id, salary
FROM employees
WHERE department_id IN (40, 50, 60)
  AND salary BETWEEN 4500000 AND 6500000
ORDER BY department_id, salary DESC, employee_id;
-- 실행 결과 확인 · 총 24행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | department_id | salary
-- 130 | 40 | 6500000
-- 127 | 40 | 6300000
-- 126 | 40 | 6000000

-- 부서 목록과 양 끝값을 포함하는 급여 범위를 모두 만족해야 합니다.

-- [과제문제 05] 문자 패턴 복합 검색
-- 문제  이름이 '지'로 시작하거나 이메일에 'EMPLOYEE15'가 포함되는 직원을 조회하시오. 이메일 검색은 대소문자를 무시하고, 사번·이름·이메일을 사번 순으로
-- 표시하시오.
-- [모범답안]
SELECT employee_id, first_name, email
FROM employees
WHERE first_name LIKE '지%'
   OR email ILIKE '%EMPLOYEE15%'
ORDER BY employee_id;
-- 실행 결과 확인 · 총 17행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | email
-- 102 | 지훈 | employee102@hd-example.com
-- 105 | 지은 | employee105@hd-example.com
-- 114 | 지민 | employee114@hd-example.com

-- 이름이 '지'로 시작하거나, 이메일이 대소문자 구분 없이 패턴과 일치하면 조회합니다.

-- [과제문제 06] 2024년 입사자 검색
-- 문제  2024년 1월 1일부터 12월 31일까지 입사한 직원의 사번·이름·입사일을 입사일 오름차순, 사번 오름차순으로 조회하시오.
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

-- DATE형 입사일은 BETWEEN으로 시작일과 종료일을 모두 포함할 수 있습니다.

-- --------------------------------------------------------------------------
-- 소단원 03 | NULL과 대체 함수
-- --------------------------------------------------------------------------

-- [과제문제 07] NULL인 연락처를 표시용 값으로 변환
-- 문제  전화번호가 없는 직원만 찾아 사번·이름과 '미등록'으로 대체한 연락처를 표시하시오. 사번 오름차순으로 조회하시오.
-- [모범답안]
SELECT employee_id, first_name,
       COALESCE(phone_number, '미등록') AS 연락처
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;
-- 실행 결과 확인 · 총 7행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | 연락처
-- 108 | 준호 | 미등록
-- 117 | 소연 | 미등록
-- 126 | 은우 | 미등록

-- IS NULL로 미등록 직원을 찾고 COALESCE로 연락처에 '미등록'을 표시합니다.

-- [과제문제 08] NOT IN과 NULL을 함께 처리
-- 문제  40·50번 부서가 아닌 직원 및 부서 미배정 직원을 모두 조회하시오. 직원 사번·이름·부서 ID를 사번순으로 출력하고 NULL을 의도적으로 포함하도록 조건을
-- 작성하시오.
-- [모범답안]
SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id NOT IN (40, 50)
   OR department_id IS NULL
ORDER BY employee_id;
-- 실행 결과 확인 · 총 42행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | department_id
-- 100 | 민수 | 10
-- 101 | 서연 | 10
-- 102 | 지훈 | 20

-- 부서 미배정 직원은 OR department_id IS NULL 조건으로 포함합니다.

-- --------------------------------------------------------------------------
-- 소단원 04 | 중복 제거 · 정렬 · 페이징
-- --------------------------------------------------------------------------

-- [과제문제 09] DISTINCT 조합 추출
-- 문제  재직자에게 존재하는 부서 ID와 직무 코드의 조합을 중복 없이 표시하시오. NULL 부서는 제외하고 부서·직무 오름차순으로 조회하시오.
-- [모범답안]
SELECT DISTINCT department_id, job_id
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
ORDER BY department_id, job_id;
-- 실행 결과 확인 · 총 25행
-- 아래는 결과의 처음 3행입니다.
-- department_id | job_id
-- 10 | ADMIN
-- 10 | CEO
-- 10 | HR

-- 재직자의 부서와 직무 코드 쌍을 하나의 조합으로 보고 중복을 제거합니다.

-- [과제문제 10] 수수료율 정렬과 상위 N건
-- 문제  직원별 수수료율을 높은 순서로 정렬하여 상위 10명의 사번·이름·수수료율을 조회하시오. NULL은 가장 뒤에 두고 같은 값이면 사번 오름차순으로 정렬하시오.
-- [모범답안]
SELECT employee_id, first_name, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS LAST, employee_id ASC
LIMIT 10;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | commission_pct
-- 148 | 동현 | 0.10
-- 152 | 시윤 | 0.10
-- 155 | 다솜 | 0.10

-- NULLS LAST를 적용하고 수수료율 동점은 사번 기준으로 정렬합니다.

-- [과제문제 11] 페이지 처리: 3페이지 조회
-- 문제  사번 오름차순으로 직원 목록을 페이지당 10명씩 조회할 때 3페이지(21~30번째)의 사번·이름·부서를 조회하시오.
-- [모범답안]
SELECT employee_id, first_name, department_id
FROM employees
ORDER BY employee_id ASC
LIMIT 10 OFFSET 20;
-- 실행 결과 확인 · 총 10행
-- 아래는 결과의 처음 3행입니다.
-- employee_id | first_name | department_id
-- 120 | 재현 | 30
-- 121 | 예준 | 30
-- 122 | 지아 | 30

-- 사번순으로 앞의 20명을 건너뛰고 다음 10명을 표시합니다.

-- [과제문제 12] 종합: 부서별 평균 급여 상위 3개
-- 문제  부서가 배정된 재직 직원의 부서별 평균 급여와 인원을 조회하시오. 재직자가 5명 이상이고 평균 급여가 500만 원 이상인 부서만 표시한 뒤 평균 급여 내림차순,
-- 부서 ID 오름차순으로 상위 3개를 출력하시오.
-- [모범답안]
SELECT department_id, COUNT(*) AS active_count, AVG(salary) AS avg_salary
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
   AND AVG(salary) >= 5000000
ORDER BY avg_salary DESC, department_id ASC
LIMIT 3;
-- 실행 결과 확인 · 총 3행
-- department_id | active_count | avg_salary
-- 10 | 6 | 6133333.333333333333
-- 40 | 15 | 5766666.666666666667
-- 50 | 10 | 5400000.000000000000

-- HAVING에서 재직 인원과 평균 급여 기준을 함께 검사한 뒤 평균 급여 상위 3개 부서를 고릅니다.
