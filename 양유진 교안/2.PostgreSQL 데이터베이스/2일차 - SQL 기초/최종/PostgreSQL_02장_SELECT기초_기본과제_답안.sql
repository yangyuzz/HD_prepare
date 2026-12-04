-- PostgreSQL 02장 | SELECT 기초 | 기본과제 | 모범답안 (12문항)
-- 실행 환경: PostgreSQL / DBeaver, UTF-8
-- 준비: hd에 연결하고 hd_sample_data.sql이 적재되었는지 확인하세요.
-- 예상 결과는 초기 샘플 기준입니다. 화면에 표시되는 행 수와 값으로 답을 확인하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 도구에 따라 TRUE/FALSE는 t/f로 보일 수 있습니다.
-- 02·08·12번은 선택 도전입니다. 나머지 9문항은 기본 제출 범위입니다.
-- 문항별로 작성한 SQL을 답안 작성 영역에 넣어 제출하세요.

-- -----------------------------------------------------------------------------

-- 소단원 01 | SQL 분류 · 논리적 처리 · 그룹화

-- [기본과제 01] 조건별 직원 조회 보고서
-- ------------------------------------------------------------------------------
-- 문제: 재직 중인 직원 중 급여 600만 원 이상인 직원의 사번·이름·급여를 각각 사번·이름·급여라는 별칭으로 출력하시오. 급여 내림차순, 동점 사번 오름차순, 상위 10명만 표시하시오.
-- 학습 요소: SELECT · WHERE · AS · ORDER BY · LIMIT

-- 모범답안

SELECT employee_id AS 사번, first_name AS 이름, salary AS 급여
FROM employees
WHERE employment_status = '재직'
  AND salary >= 6000000
ORDER BY 급여 DESC, 사번 ASC
LIMIT 10;

-- 예상 실행 결과 | 총 10행
-- 사번 | 이름 | 급여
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

-- [기본과제 02] 재직 직원 부서별 집계 | 선택 도전
-- ------------------------------------------------------------------------------
-- 문제: 부서가 배정된 재직 직원만 대상으로 부서별 인원을 세시오. 재직자 5명 이상인 부서만 남기고 인원 내림차순, 부서 ID 오름차순으로 조회하시오.
-- 학습 요소: GROUP BY · HAVING

-- 모범답안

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

-- 소단원 02 | SELECT · WHERE · 조건 검색

-- [기본과제 03] 논리 연산자와 괄호
-- ------------------------------------------------------------------------------
-- 문제: 재직 중이며 부서가 40 또는 50에 속한 직원의 사번·부서·상태를 사번 순으로 조회하시오. AND와 OR, 괄호를 반드시 사용하시오.
-- 학습 요소: AND · OR · 괄호

-- 모범답안

SELECT employee_id, department_id, employment_status
FROM employees
WHERE employment_status = '재직'
  AND (department_id = 40 OR department_id = 50)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 25행 (처음 5행만 표시)
-- employee_id | department_id | employment_status
-- 104 | 40 | 재직
-- 105 | 50 | 재직
-- 123 | 40 | 재직
-- 124 | 40 | 재직
-- 125 | 40 | 재직

-- -----------------------------------------------------------------------------

-- [기본과제 04] IN + BETWEEN 동시 사용
-- ------------------------------------------------------------------------------
-- 문제: 부서가 40·50·60 중 하나이며 급여가 450만~650만 원(경계 포함)인 직원의 사번·부서·급여를 부서 오름차순, 급여 내림차순으로 조회하시오.
-- 학습 요소: IN · BETWEEN
-- 부서와 급여가 같으면 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, department_id, salary
FROM employees
WHERE department_id IN (40, 50, 60)
  AND salary BETWEEN 4500000 AND 6500000
ORDER BY department_id, salary DESC, employee_id;

-- 예상 실행 결과 | 총 24행 (처음 5행만 표시)
-- employee_id | department_id | salary
-- 130 | 40 | 6500000
-- 127 | 40 | 6300000
-- 126 | 40 | 6000000
-- 123 | 40 | 5900000
-- 136 | 40 | 5900000

-- -----------------------------------------------------------------------------

-- [기본과제 05] 문자 패턴 복합 검색
-- ------------------------------------------------------------------------------
-- 문제: 이름이 '지'로 시작하거나 이메일에 'EMPLOYEE15'가 포함되는 직원을 조회하시오. 이메일 검색은 대소문자를 무시하고, 사번·이름·이메일을 사번 순으로 표시하시오.
-- 학습 요소: LIKE · ILIKE · OR

-- 모범답안

SELECT employee_id, first_name, email
FROM employees
WHERE first_name LIKE '지%'
   OR email ILIKE '%EMPLOYEE15%'
ORDER BY employee_id;

-- 예상 실행 결과 | 총 17행 (처음 5행만 표시)
-- employee_id | first_name | email
-- 102 | 지훈 | employee102@hd-example.com
-- 105 | 지은 | employee105@hd-example.com
-- 114 | 지민 | employee114@hd-example.com
-- 122 | 지아 | employee122@hd-example.com
-- 127 | 지원 | employee127@hd-example.com

-- -----------------------------------------------------------------------------

-- [기본과제 06] 2024년 입사자 검색
-- ------------------------------------------------------------------------------
-- 문제: 2024년 1월 1일부터 12월 31일까지 입사한 직원의 사번·이름·입사일을 입사일 오름차순, 사번 오름차순으로 조회하시오.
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

-- 소단원 03 | NULL과 대체 함수

-- [기본과제 07] NULL인 연락처를 표시용 값으로 변환
-- ------------------------------------------------------------------------------
-- 문제: 전화번호가 NULL인 직원만 찾아 사번·이름과 '미등록'으로 대체한 연락처를 표시하시오. 사번 오름차순으로 조회하시오.
-- 학습 요소: IS NULL · COALESCE

-- 모범답안

SELECT employee_id, first_name,
       COALESCE(phone_number, '미등록') AS 연락처
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id;

-- 예상 실행 결과 | 총 7행
-- employee_id | first_name | 연락처
-- 108 | 준호 | 미등록
-- 117 | 소연 | 미등록
-- 126 | 은우 | 미등록
-- 135 | 혜진 | 미등록
-- 144 | 서준 | 미등록
-- 153 | 다인 | 미등록
-- 162 | 준영 | 미등록

-- -----------------------------------------------------------------------------

-- [기본과제 08] NOT IN과 NULL을 함께 처리 | 선택 도전
-- ------------------------------------------------------------------------------
-- 문제: 40·50번 부서가 아닌 직원 및 부서 미배정 직원을 모두 조회하시오. 직원 사번·이름·부서 ID를 사번순으로 출력하고 NULL을 의도적으로 포함하도록 조건을 작성하시오.
-- 학습 요소: NOT IN · IS NULL

-- 모범답안

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id NOT IN (40, 50)
   OR department_id IS NULL
ORDER BY employee_id;

-- 예상 실행 결과 | 총 42행 (처음 5행만 표시)
-- employee_id | first_name | department_id
-- 100 | 민수 | 10
-- 101 | 서연 | 10
-- 102 | 지훈 | 20
-- 103 | 수빈 | 30
-- 106 | 도윤 | 60

-- -----------------------------------------------------------------------------

-- 소단원 04 | 중복 제거 · 정렬 · 페이징

-- [기본과제 09] DISTINCT 조합 추출
-- ------------------------------------------------------------------------------
-- 문제: 재직자에게 존재하는 부서 ID와 직무 코드의 조합을 중복 없이 표시하시오. NULL 부서는 제외하고 부서·직무 오름차순으로 조회하시오.
-- 학습 요소: DISTINCT · WHERE · ORDER BY

-- 모범답안

SELECT DISTINCT department_id, job_id
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
ORDER BY department_id, job_id;

-- 예상 실행 결과 | 총 25행 (처음 5행만 표시)
-- department_id | job_id
-- 10 | ADMIN
-- 10 | CEO
-- 10 | HR
-- 10 | MANAGER
-- 20 | ADMIN

-- -----------------------------------------------------------------------------

-- [기본과제 10] 수수료율 정렬과 상위 N건
-- ------------------------------------------------------------------------------
-- 문제: 직원별 수수료율을 높은 순서로 정렬하여 상위 10명의 사번·이름·수수료율을 조회하시오. NULL은 가장 뒤에 두고 같은 값이면 사번 오름차순으로 정렬하시오.
-- 학습 요소: ORDER BY · NULLS LAST · LIMIT

-- 모범답안

SELECT employee_id, first_name, commission_pct
FROM employees
ORDER BY commission_pct DESC NULLS LAST, employee_id ASC
LIMIT 10;

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | commission_pct
-- 148 | 동현 | 0.10
-- 152 | 시윤 | 0.10
-- 155 | 다솜 | 0.10
-- 150 | 민재 | 0.07
-- 154 | 성준 | 0.07
-- 151 | 유림 | 0.05
-- 153 | 다인 | 0.05
-- 149 | 서아 | 0.03
-- 100 | 민수 | NULL
-- 101 | 서연 | NULL

-- -----------------------------------------------------------------------------

-- [기본과제 11] 페이지 처리: 3페이지 조회
-- ------------------------------------------------------------------------------
-- 문제: 사번 오름차순으로 직원 목록을 페이지당 10명씩 조회할 때 3페이지(21~30번째)의 사번·이름·부서를 조회하시오.
-- 학습 요소: LIMIT · OFFSET

-- 모범답안

SELECT employee_id, first_name, department_id
FROM employees
ORDER BY employee_id ASC
LIMIT 10 OFFSET 20;

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | department_id
-- 120 | 재현 | 30
-- 121 | 예준 | 30
-- 122 | 지아 | 30
-- 123 | 시우 | 40
-- 124 | 민지 | 40
-- 125 | 윤서 | 40
-- 126 | 은우 | 40
-- 127 | 지원 | 40
-- 128 | 정우 | 40
-- 129 | 채원 | 40

-- -----------------------------------------------------------------------------

-- [기본과제 12] 종합: 부서별 평균 급여 상위 3개 | 선택 도전
-- ------------------------------------------------------------------------------
-- 문제: 부서가 배정된 재직 직원의 부서별 평균 급여와 인원을 조회하시오. 재직자가 5명 이상이고 평균 급여가 500만 원 이상인 부서만 표시한 뒤 평균 급여 내림차순, 부서 ID 오름차순으로 상위 최대 3개를 출력하시오.
-- 학습 요소: GROUP BY · HAVING · AVG · LIMIT
-- 출력 열 순서는 부서번호, 재직 인원, 평균 급여이다.

-- 모범답안

SELECT department_id, COUNT(*) AS active_count, AVG(salary) AS avg_salary
FROM employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
   AND AVG(salary) >= 5000000
ORDER BY avg_salary DESC, department_id ASC
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id | active_count | avg_salary
-- 10 | 6 | 6133333.333333333333
-- 40 | 15 | 5766666.666666666667
-- 50 | 10 | 5400000.000000000000

-- 문서 끝
