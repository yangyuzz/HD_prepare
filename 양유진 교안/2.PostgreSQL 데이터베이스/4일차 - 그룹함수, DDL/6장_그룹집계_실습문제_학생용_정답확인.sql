-- PostgreSQL 6장 그룹 집계 | 실습문제 학생용 정답 및 확인 | 42문항
-- DBeaver에서 수업용 hd 데이터베이스에 연결하세요.
-- 본인 쿼리를 먼저 실행한 뒤 같은 번호의 정답 SQL을 Ctrl+Enter로 실행하세요.
-- '결과 확인'의 행 수와 값, 문제에서 요구한 정렬 순서를 비교하세요.
-- 표의 값은 hd_sample_data.sql의 초기 데이터 기준입니다.
-- 결과의 숫자 구분 쉼표와 소수점 끝의 0은 화면 표시 설정에 따라 다를 수 있습니다.
-- 동률의 추가 정렬 기준을 문제에서 지정하지 않았다면 같은 값의 행 순서는 달라도 됩니다.

-- [실습 01] 집계의 역할: 여러 행을 하나로
-- employees의 전체 직원 수를 한 행으로 집계한다. 조회 전 행 수와 결과 행 수를 비교한다.
-- 풀이 확인
-- employees의 원본 69행이 집계 결과 1행으로 요약됩니다.
-- 결과 확인 | 1행
-- 전체직원수
-- 69
SELECT COUNT(*) AS 전체직원수
FROM public.employees;

-- [실습 02] COUNT 세 가지 형태
-- 전체 직원 수, 부서번호가 NULL이 아닌 직원 수, 고유한 부서번호 개수를 한 행으로 비교한다.
-- 풀이 확인
-- COUNT(*)는 모든 행을, COUNT(department_id)는 부서가 있는 행을 셉니다.
-- COUNT(DISTINCT department_id)는 NULL을 제외한 서로 다른 부서번호 수를 셉니다.
-- 결과 확인 | 1행
-- 전체직원 | 부서배정 | 부서종류
-- 69 | 67 | 8
SELECT COUNT(*) AS 전체직원,
       COUNT(department_id) AS 부서배정,
       COUNT(DISTINCT department_id) AS 부서종류
FROM public.employees;

-- [실습 03] COUNT(*)와 COUNT(commission_pct)
-- 전체 직원 중 수수료율이 등록된 직원 수를 COUNT 두 방식으로 비교한다.
-- 풀이 확인
-- 수수료율이 없는 인원은 전체 직원 수에서 수수료율이 있는 직원 수를 빼면 됩니다.
-- 결과 확인 | 1행
-- 전체직원 | 수수료등록직원 | 미등록직원
-- 69 | 8 | 61
SELECT COUNT(*) AS 전체직원,
       COUNT(commission_pct) AS 수수료등록직원,
       COUNT(*) - COUNT(commission_pct) AS 미등록직원
FROM public.employees;

-- [실습 04] COUNT(DISTINCT) 직무 종류
-- 직원 수와 서로 다른 직무(job_id)의 종류 수를 비교한다.
-- 결과 확인 | 1행
-- 직원수 | 직무종류수
-- 69 | 11
SELECT COUNT(*) AS 직원수,
       COUNT(DISTINCT job_id) AS 직무종류수
FROM public.employees;

-- [실습 05] SUM: 월급여 합계
-- 전체 직원의 월급여 합계를 구한다.
-- 결과 확인 | 1행
-- 전체월급여
-- 352,600,000
SELECT SUM(salary) AS 전체월급여
FROM public.employees;

-- [실습 06] AVG: 월급여 평균
-- 전체 직원의 평균 월급여를 소수점 두 자리까지 구한다.
-- 결과 확인 | 1행
-- 평균월급여
-- 5,110,144.93
SELECT ROUND(AVG(salary), 2) AS 평균월급여
FROM public.employees;

-- [실습 07] MIN·MAX는 날짜에도 적용 가능
-- 최저·최고 월급여와 가장 빠른·최근 입사일을 동시에 조회한다.
-- 결과 확인 | 1행
-- 최저월급여 | 최고월급여 | 가장빠른입사일 | 가장최근입사일
-- 2,200,000 | 13,300,000 | 2014-03-02 | 2026-10-06
SELECT MIN(salary) AS 최저월급여,
       MAX(salary) AS 최고월급여,
       MIN(hire_date) AS 가장빠른입사일,
       MAX(hire_date) AS 가장최근입사일
FROM public.employees;

-- [실습 08] NULL을 제외하는 AVG의 분모
-- 직원 100, 148, 149, 150번의 수수료율을 대상으로 COUNT(*)/COUNT(commission_pct)/SUM/AVG를
-- 비교한다.
-- 풀이 확인
-- 선택한 직원은 4명이지만 수수료율이 있는 사람은 3명입니다. 평균의 분모는 3입니다.
-- 결과 확인 | 1행
-- 선택직원수 | 수수료입력건수 | 수수료율합계 | 수수료율평균
-- 4 | 3 | 0.20 | 0.0667
SELECT COUNT(*) AS 선택직원수,
       COUNT(commission_pct) AS 수수료입력건수,
       SUM(commission_pct) AS 수수료율합계,
       ROUND(AVG(commission_pct), 4) AS 수수료율평균
FROM public.employees
WHERE employee_id IN (100, 148, 149, 150);

-- [실습 09] 0/1 값의 SUM과 AVG
-- 재직이면 1, 그렇지 않으면 0인 표현식을 SUM과 AVG에 넣어 건수와 비율을 확인한다.
-- 풀이 확인
-- 재직이면 1, 그 외에는 0입니다. 합계는 재직 인원이고 평균에 100을 곱하면 재직률입니다.
-- 결과 확인 | 1행
-- 재직직원수 | 재직률_pct
-- 65 | 94.20
SELECT SUM(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END) AS 재직직원수,
       ROUND(AVG(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END)::NUMERIC * 100, 2) AS 재직률_pct
FROM public.employees;

-- [실습 10] 대상 행 0개일 때 집계 반환
-- 존재하지 않는 직무 NO_JOB을 검색해 COUNT/SUM/AVG/MIN/MAX 반환값을 비교한다.
-- 풀이 확인
-- 조건에 맞는 직원이 없어도 그룹을 지정하지 않은 집계는 1행을 반환합니다.
-- 결과 확인 | 1행
-- 직원수 | 급여합계 | 평균급여 | 최저급여 | 최고급여
-- 0 | NULL | NULL | NULL | NULL
SELECT COUNT(*) AS 직원수,
       SUM(salary) AS 급여합계,
       AVG(salary) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees
WHERE job_id = 'NO_JOB';

-- [실습 11] COALESCE로 NULL 합계 0 표시
-- 대상 행이 0개인 직원 급여 합계가 NULL 대신 0으로 보이도록 수정한다.
-- 풀이 확인
-- COALESCE는 급여 합계가 NULL이면 0으로 표시합니다.
-- 결과 확인 | 1행
-- 급여합계_0
-- 0
SELECT COALESCE(SUM(salary), 0) AS 급여합계_0
FROM public.employees
WHERE job_id = 'NO_JOB';

-- [실습 12] ROUND와 DOUBLE PRECISION 오류
-- AVG(salary::DOUBLE PRECISION)를 자릿수 지정 ROUND에 넣었을 때의 오류를 확인하고 ::NUMERIC으로 고친다.
-- 오류 예시는 주석으로 보관한다.
-- 풀이 확인
-- 자릿수를 받는 ROUND를 쓰려면 DOUBLE PRECISION 평균을 NUMERIC으로 변환합니다.
-- 결과 확인 | 1행
-- 평균급여
-- 5,110,144.93
-- 오류 예제 | 읽고 비교
-- SELECT ROUND(AVG(salary::DOUBLE PRECISION), 2) FROM public.employees;
SELECT ROUND(AVG(salary::DOUBLE PRECISION)::NUMERIC, 2) AS 평균급여
FROM public.employees;

-- [실습 13] NULLIF로 0 나누기 방지
-- 값이 0인 분모를 NULL로 바꾸면 나눗셈 오류 대신 NULL 결과를 얻는지 확인한다.
-- 풀이 확인
-- NULLIF(분모, 0)은 분모가 0일 때 NULL을 반환하므로 0으로 나누는 오류를 피합니다.
-- 결과 확인 | 1행
-- 분모0처리 | 안전한계산 | 정상계산
-- NULL | NULL | 5
SELECT NULLIF(0, 0) AS 분모0처리,
       10::NUMERIC / NULLIF(0, 0) AS 안전한계산,
       10::NUMERIC / NULLIF(2, 0) AS 정상계산;

-- [실습 14] 비율 공식: NUMERIC과 NULLIF
-- 재직 직원 수 / 전체 직원 수 × 100을 안전하게 계산하고 둘째 자리까지 반올림한다.
-- 풀이 확인
-- NUMERIC으로 정수 나눗셈을 피하고 NULLIF로 분모가 0인 경우를 처리합니다.
-- 결과 확인 | 1행
-- 재직률_pct
-- 94.20
SELECT ROUND(
           COUNT(*) FILTER (WHERE employment_status = '재직')::NUMERIC
           / NULLIF(COUNT(*), 0) * 100, 2
       ) AS 재직률_pct
FROM public.employees;

-- [실습 15] 6명으로 GROUP BY 그룹 형성
-- 사번 101, 102, 104, 113, 123, 124만 조회해 부서 10/20/40의 묶음이 1/2/3명인지 확인한다.
-- 결과 확인 | 3행
-- department_id | 직원수
-- 10 | 1
-- 20 | 2
-- 40 | 3
SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE employee_id IN (101, 102, 104, 113, 123, 124)
GROUP BY department_id
ORDER BY department_id;

-- [실습 16] 부서별 인원과 NULL 그룹
-- NULL 부서번호를 포함하여 부서번호별 직원 수를 집계한다. 왜 결과가 9그룹인지 설명한다.
-- 풀이 확인
-- 부서번호 8개에 NULL 부서 그룹 1개가 더해집니다. NULL 부서 그룹에는 2명이 있습니다.
-- 결과 확인 | 9행
-- department_id | 직원수
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6
-- NULL | 2
SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

-- [실습 17] 직원 수가 많은 부서 상위 3개
-- 부서번호가 있는 직원만 그룹화하고, 직원 수 내림차순으로 상위 3개 부서를 조회한다.
-- 결과 확인 | 3행
-- department_id | 직원수
-- 40 | 16
-- 50 | 11
-- 60 | 9
SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 직원수 DESC, department_id
LIMIT 3;

-- [실습 18] 직무별 직원 수
-- job_id별 직원 수를 조회하고 인원이 많은 순서로 정렬한다.
-- 결과 확인 | 11행
-- job_id | 직원수
-- DEV | 14
-- DATA | 9
-- MANAGER | 8
-- SALES | 8
-- MKT | 6
-- ADMIN | 5
-- CS | 5
-- INTERN | 5
-- FIN | 4
-- HR | 4
-- CEO | 1
SELECT job_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY job_id
ORDER BY 직원수 DESC, job_id;

-- [실습 19] 근무 상태별 직원 수
-- employment_status별 인원을 집계한다.
-- 결과 확인 | 3행
-- employment_status | 직원수
-- 재직 | 65
-- 퇴사 | 2
-- 휴직 | 2
SELECT employment_status, COUNT(*) AS 직원수
FROM public.employees
GROUP BY employment_status
ORDER BY 직원수 DESC, employment_status;

-- [실습 20] 부서별 급여 합계
-- 부서별 월급여 합계를 구하고 합계가 높은 순서로 정렬한다. NULL 부서번호는 제외한다.
-- 결과 확인 | 8행
-- department_id | 월급여합계
-- 40 | 91,900,000
-- 50 | 59,200,000
-- 60 | 44,000,000
-- 10 | 36,800,000
-- 70 | 35,700,000
-- 30 | 29,200,000
-- 20 | 26,100,000
-- 80 | 25,300,000
SELECT department_id, SUM(salary) AS 월급여합계
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 월급여합계 DESC;

-- [실습 21] 부서별 평균 급여
-- 부서별 평균 급여를 정수로 반올림하여 출력한다.
-- 결과 확인 | 8행
-- department_id | 평균월급여
-- 10 | 6,133,333
-- 40 | 5,743,750
-- 50 | 5,381,818
-- 70 | 5,100,000
-- 60 | 4,888,889
-- 30 | 4,866,667
-- 20 | 4,350,000
-- 80 | 4,216,667
SELECT department_id,
       ROUND(AVG(salary), 0) AS 평균월급여
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 평균월급여 DESC;

-- [실습 22] 직무별 급여 범위
-- 직무별 인원, 최저 급여, 최고 급여를 한 번에 분석한다.
-- 결과 확인 | 11행
-- job_id | 인원 | 최저급여 | 최고급여
-- ADMIN | 5 | 3,400,000 | 4,100,000
-- CEO | 1 | 13,300,000 | 13,300,000
-- CS | 5 | 3,100,000 | 4,000,000
-- DATA | 9 | 4,500,000 | 6,300,000
-- DEV | 14 | 4,800,000 | 6,800,000
-- FIN | 4 | 3,900,000 | 4,700,000
-- HR | 4 | 3,800,000 | 4,200,000
-- INTERN | 5 | 2,200,000 | 2,400,000
-- MANAGER | 8 | 7,600,000 | 8,200,000
-- MKT | 6 | 4,300,000 | 5,200,000
-- SALES | 8 | 3,700,000 | 5,200,000
SELECT job_id,
       COUNT(*) AS 인원,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees
GROUP BY job_id
ORDER BY job_id;

-- [실습 23] 두 컬럼으로 그룹화
-- 부서와 근무 상태 조합마다 직원 수를 구한다. 직원 수 총합이 67인지 확인한다.
-- 풀이 확인
-- 같은 부서와 근무 상태에 속한 직원을 묶습니다. 두 번째 결과로 그룹별 합계 67명을 확인하세요.
-- 결과 확인 | 쿼리 1 · 12행
-- department_id | employment_status | 직원수
-- 10 | 재직 | 6
-- 20 | 재직 | 6
-- 30 | 재직 | 5
-- 30 | 휴직 | 1
-- 40 | 재직 | 15
-- 40 | 퇴사 | 1
-- 50 | 재직 | 10
-- 50 | 휴직 | 1
-- 60 | 재직 | 9
-- 70 | 재직 | 6
-- 70 | 퇴사 | 1
-- 80 | 재직 | 6
-- 결과 확인 | 쿼리 2 · 1행
-- 집계인원합계
-- 67
SELECT department_id, employment_status, COUNT(*) AS 직원수
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id, employment_status
ORDER BY department_id, employment_status;

SELECT SUM(직원수) AS 집계인원합계
FROM (
    SELECT COUNT(*) AS 직원수
    FROM public.employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id, employment_status
) AS 부서_상태별;

-- [실습 24] GROUP BY 규칙 오류 고치기
-- 한 부서에 여러 이름이 존재하는데 first_name을 SELECT에 넣고 department_id만 그룹화하면 왜 오류인지 확인하고 올바른
-- SQL을 실행한다.
-- 풀이 확인
-- 한 부서에는 여러 first_name 값이 있으므로 부서마다 어떤 이름을 보여줄지 정할 수 없습니다.
-- 부서별 인원을 유지하려면 first_name을 SELECT에서 빼세요.
-- 결과 확인 | 9행
-- department_id | 직원수
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6
-- NULL | 2
-- 오류 예제 | 읽고 비교
-- SELECT department_id, first_name, COUNT(*)
-- FROM public.employees
-- GROUP BY department_id;
SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

-- [실습 25] 그룹화 기준 vs 출력 별칭
-- GROUP BY에 사용할 별칭 dept와 집계 결과 별칭 cnt를 생성하고 정렬에 사용한다.
-- 풀이 확인
-- GROUP BY dept는 부서를 묶고, ORDER BY cnt DESC는 집계한 인원이 많은 순으로 정렬합니다.
-- 결과 확인 | 8행
-- dept | cnt
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6
SELECT department_id AS dept,
       COUNT(*) AS cnt
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY dept
ORDER BY cnt DESC, dept;

-- [실습 26] GROUP BY 뒤의 집계 결과 행 수
-- 전체 직원 69행에서 직무별 그룹 결과는 몇 행인지 확인한다. 개수만 별도 GROUP BY 쿼리로 확인한다.
-- 풀이 확인
-- 직무가 11종이므로 첫 번째 쿼리는 11행을 반환합니다. 두 번째 쿼리로 그룹 개수를 셉니다.
-- 결과 확인 | 쿼리 1 · 11행
-- job_id | 인원
-- ADMIN | 5
-- CEO | 1
-- CS | 5
-- DATA | 9
-- DEV | 14
-- FIN | 4
-- HR | 4
-- INTERN | 5
-- MANAGER | 8
-- MKT | 6
-- SALES | 8
-- 결과 확인 | 쿼리 2 · 1행
-- 직무그룹수
-- 11
SELECT job_id, COUNT(*) AS 인원
FROM public.employees
GROUP BY job_id
ORDER BY job_id;

SELECT COUNT(*) AS 직무그룹수
FROM (
    SELECT job_id
    FROM public.employees
    GROUP BY job_id
) AS 직무별;

-- [실습 27] WHERE→GROUP BY→HAVING 순서
-- 재직 중이면서 부서가 있는 직원만 고른 후, 부서별 인원이 8명 이상인 부서만 남긴다.
-- 풀이 확인
-- WHERE로 재직 중이고 부서가 있는 직원만 추린 다음 HAVING으로 8명 이상인 그룹을 남깁니다.
-- 결과 확인 | 3행
-- department_id | 재직인원
-- 40 | 15
-- 50 | 10
-- 60 | 9
SELECT department_id, COUNT(*) AS 재직인원
FROM public.employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 8
ORDER BY department_id;

-- [실습 28] HAVING COUNT 기준
-- 전체 직원 기준으로 인원이 10명 이상인 부서만 조회한다.
-- 결과 확인 | 2행
-- department_id | 인원
-- 40 | 16
-- 50 | 11
SELECT department_id, COUNT(*) AS 인원
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 10
ORDER BY 인원 DESC;

-- [실습 29] HAVING SUM 기준
-- 부서별 월급여 합계가 5천만 원 이상인 부서를 집계하고 큰 순서로 정렬한다.
-- 결과 확인 | 2행
-- department_id | 급여합계
-- 40 | 91,900,000
-- 50 | 59,200,000
SELECT department_id, SUM(salary) AS 급여합계
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING SUM(salary) >= 50000000
ORDER BY 급여합계 DESC;

-- [실습 30] WHERE에 집계 함수를 쓰면 오류
-- WHERE COUNT(*) 오류를 확인하고 HAVING COUNT(*) >= 5로 수정해 조회한다.
-- 풀이 확인
-- WHERE는 그룹을 만들기 전의 행 조건에 쓰고, HAVING은 집계 결과 조건에 씁니다.
-- 결과 확인 | 8행
-- department_id | 직원수
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6
-- 오류 예제 | 읽고 비교
-- SELECT department_id, COUNT(*)
-- FROM public.employees
-- WHERE COUNT(*) >= 5
-- GROUP BY department_id;
SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY department_id;

-- [실습 31] 직무별 평균 급여 HAVING
-- 직원 수가 2명 이상인 직무 중 평균 월급여가 500만원 이상인 직무를 구한다.
-- 풀이 확인
-- 표시하는 평균급여는 반올림합니다. 500만 원 기준은 반올림하기 전의 평균으로 판정합니다.
-- 결과 확인 | 3행
-- job_id | 인원 | 평균급여
-- MANAGER | 8 | 7,900,000
-- DEV | 14 | 5,892,857
-- DATA | 9 | 5,355,556
SELECT job_id, COUNT(*) AS 인원,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
GROUP BY job_id
HAVING COUNT(*) >= 2 AND AVG(salary) >= 5000000
ORDER BY 평균급여 DESC;

-- [실습 32] CASE WHEN 방식의 조건부 COUNT
-- 하나의 쿼리로 재직/휴직/퇴사 인원을 CASE WHEN과 COUNT로 나란히 집계한다.
-- 풀이 확인
-- 조건을 만족하지 않으면 CASE가 NULL을 반환하고, COUNT는 그 값을 세지 않습니다.
-- 결과 확인 | 1행
-- 재직 | 휴직 | 퇴사
-- 65 | 2 | 2
SELECT
  COUNT(CASE WHEN employment_status = '재직' THEN 1 END) AS 재직,
  COUNT(CASE WHEN employment_status = '휴직' THEN 1 END) AS 휴직,
  COUNT(CASE WHEN employment_status = '퇴사' THEN 1 END) AS 퇴사
FROM public.employees;

-- [실습 33] FILTER 기본 문법
-- CASE WHEN 대신 FILTER를 이용해 상태별 인원을 구한다.
-- 결과 확인 | 1행
-- 전체 | 재직 | 휴직 | 퇴사
-- 69 | 65 | 2 | 2
SELECT COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status = '퇴사') AS 퇴사
FROM public.employees;

-- [실습 34] FILTER와 일반 WHERE 차이
-- 전체직원/재직자 수를 한 쿼리에서 구한 후, 일반 WHERE를 쓴 쿼리의 COUNT(*)와 결과를 비교한다.
-- 풀이 확인
-- 첫 쿼리의 FILTER는 해당 집계에만 적용됩니다. 둘째 쿼리의 WHERE는 집계 전 행 전체를 제한합니다.
-- 결과 확인 | 쿼리 1 · 1행
-- 전체인원 | 재직인원
-- 69 | 65
-- 결과 확인 | 쿼리 2 · 1행
-- 필터링후행수
-- 65
SELECT COUNT(*) AS 전체인원,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직인원
FROM public.employees;
SELECT COUNT(*) AS 필터링후행수
FROM public.employees
WHERE employment_status = '재직';

-- [실습 35] 여러 부서 조건부 집계
-- 개발팀(40), 데이터분석팀(50), 영업팀(60)의 전체 인원을 한 행에서 비교한다.
-- 결과 확인 | 1행
-- 전체 | 개발 | 분석 | 영업
-- 69 | 16 | 11 | 9
SELECT COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE department_id = 40) AS 개발,
       COUNT(*) FILTER (WHERE department_id = 50) AS 분석,
       COUNT(*) FILTER (WHERE department_id = 60) AS 영업
FROM public.employees;

-- [실습 36] 조건부 합계
-- 재직 직원 급여 합계와 휴직 직원 급여 합계를 각각 FILTER로 구한다.
-- 결과 확인 | 1행
-- 재직급여합계 | 휴직급여합계 | 전체급여합계
-- 333,100,000 | 9,100,000 | 352,600,000
SELECT SUM(salary) FILTER (WHERE employment_status = '재직') AS 재직급여합계,
       SUM(salary) FILTER (WHERE employment_status = '휴직') AS 휴직급여합계,
       SUM(salary) AS 전체급여합계
FROM public.employees;

-- [실습 37] 부서별 재직·휴직·퇴사
-- 부서별 인원과 상태별 인원을 하나의 행에 출력한다.
-- 풀이 확인
-- 각 부서의 전체 인원은 재직·휴직·퇴사 인원을 더한 값입니다.
-- 결과 확인 | 8행
-- department_id | 전체 | 재직 | 휴직 | 퇴사
-- 10 | 6 | 6 | 0 | 0
-- 20 | 6 | 6 | 0 | 0
-- 30 | 6 | 5 | 1 | 0
-- 40 | 16 | 15 | 0 | 1
-- 50 | 11 | 10 | 1 | 0
-- 60 | 9 | 9 | 0 | 0
-- 70 | 7 | 6 | 0 | 1
-- 80 | 6 | 6 | 0 | 0
SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status = '퇴사') AS 퇴사
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- [실습 38] 부서별 재직률과 분모 보호
-- 부서별 재직 인원 / 전체 인원 * 100을 구한다. 정수 나눗셈 방지와 0분모 처리까지 함께 사용한다.
-- 풀이 확인
-- 재직 인원을 부서별 전체 인원으로 나누고 100을 곱합니다. 결과는 소수 첫째 자리까지 비교하세요.
-- 결과 확인 | 8행
-- department_id | 전체 | 재직 | 재직률_pct
-- 10 | 6 | 6 | 100.0
-- 20 | 6 | 6 | 100.0
-- 30 | 6 | 5 | 83.3
-- 40 | 16 | 15 | 93.8
-- 50 | 11 | 10 | 90.9
-- 60 | 9 | 9 | 100.0
-- 70 | 7 | 6 | 85.7
-- 80 | 6 | 6 | 100.0
SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       ROUND(
         COUNT(*) FILTER (WHERE employment_status = '재직')::NUMERIC
         / NULLIF(COUNT(*), 0) * 100, 1
       ) AS 재직률_pct
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- [실습 39] CASE WHEN과 FILTER 결과 검증
-- 두 방식으로 재직 인원을 계산해 같은 값이 나오는지 검사한다.
-- 풀이 확인
-- 두 집계 값이 같으면 일치여부에 true가 표시됩니다.
-- 결과 확인 | 1행
-- case방식 | filter방식 | 결과일치
-- 65 | 65 | true
SELECT COUNT(CASE WHEN employment_status = '재직' THEN 1 END) AS CASE방식,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS FILTER방식,
       COUNT(CASE WHEN employment_status = '재직' THEN 1 END)
       = COUNT(*) FILTER (WHERE employment_status = '재직') AS 결과일치
FROM public.employees;

-- [실습 40] 집계 별칭: ORDER BY는 가능, HAVING은 불가
-- GROUP BY 집계에 새로운 별칭 cnt를 사용해 ORDER BY를 실행한다. HAVING에서 cnt를 사용하는 오류 쿼리는 주석으로만
-- 보관한다.
-- 풀이 확인
-- ORDER BY에서는 cnt를 쓸 수 있습니다. HAVING에서는 COUNT(*)를 직접 씁니다.
-- 결과 확인 | 8행
-- department_id | cnt
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6
-- 오류 예제 | 읽고 비교
-- SELECT department_id, COUNT(*) AS cnt
-- FROM public.employees
-- GROUP BY department_id
-- HAVING cnt >= 5;
SELECT department_id, COUNT(*) AS cnt
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY cnt DESC, department_id;

-- [실습 41] 별칭과 원본 컬럼 이름 충돌 방지
-- GROUP BY/ORDER BY에서 기존 컬럼명과 다른 별칭을 사용해 부서별 직원 수를 정렬한다.
-- 풀이 확인
-- GROUP BY가 원본 열로 해석하는 이름 충돌을 피하려면 원본 열과 다른 별칭을 쓰세요.
-- 결과 확인 | 8행
-- dept | employee_count
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6
SELECT department_id AS dept,
       COUNT(*) AS employee_count
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY dept
ORDER BY employee_count DESC, dept;

-- [실습 42] 프로젝트 상태별 그룹 집계 응용
-- 기존 hd.projects에서 상태별 프로젝트 수와 고예산(5억 원 이상) 프로젝트 수를 집계한다. JOIN은 사용하지 않는다.
-- 풀이 확인
-- 고예산 기준은 5억 원 이상입니다. 프로젝트 상태별로 집계합니다.
-- 결과 확인 | 3행
-- project_status | 프로젝트수 | 고예산프로젝트수 | 총예산
-- 계획 | 2 | 0 | 355,000,000
-- 완료 | 5 | 2 | 2,030,000,000
-- 진행 | 8 | 1 | 2,990,000,000
SELECT project_status,
       COUNT(*) AS 프로젝트수,
       COUNT(*) FILTER (WHERE budget >= 500000000) AS 고예산프로젝트수,
       SUM(budget) AS 총예산
FROM public.projects
GROUP BY project_status
ORDER BY project_status;
