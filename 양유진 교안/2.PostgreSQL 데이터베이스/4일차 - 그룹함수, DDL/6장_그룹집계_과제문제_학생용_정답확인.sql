-- PostgreSQL 6장 그룹 집계 | 과제문제 학생용 정답 및 확인 | 14문항
-- DBeaver에서 수업용 hd 데이터베이스에 연결하세요.
-- 본인 쿼리를 먼저 실행한 뒤 같은 번호의 정답 SQL을 Ctrl+Enter로 실행하세요.
-- '결과 확인'의 행 수와 값, 문제에서 요구한 정렬 순서를 비교하세요.
-- 표의 값은 hd_sample_data.sql의 초기 데이터 기준입니다.
-- 결과의 숫자 구분 쉼표와 소수점 끝의 0은 화면 표시 설정에 따라 다를 수 있습니다.
-- 동률의 추가 정렬 기준을 문제에서 지정하지 않았다면 같은 값의 행 순서는 달라도 됩니다.

-- [과제 01] 전체 직원 급여 보고서
-- 직원 수, 총급여, 평균급여(소수 2자리), 최저/최고 급여, 최초/최근 입사일을 한 행으로 보고하시오.
-- 결과 확인 | 1행
-- 직원수 | 총급여 | 평균급여 | 최저급여 | 최고급여 | 최초입사일 | 최근입사일
-- 69 | 352,600,000 | 5,110,144.93 | 2,200,000 | 13,300,000 | 2014-03-02 | 2026-10-06
SELECT COUNT(*) AS 직원수,
       SUM(salary) AS 총급여,
       ROUND(AVG(salary), 2) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여,
       MIN(hire_date) AS 최초입사일,
       MAX(hire_date) AS 최근입사일
FROM public.employees;

-- [과제 02] 수수료율 NULL의 영향 비교
-- 전체 직원의 commission_pct 대해 직원 수, 등록 인원, 등록된 직원의 평균 수수료율, NULL을 0으로 간주한 전체 평균을
-- 출력하시오.
-- 풀이 확인
-- 수수료율 NULL을 제외한 평균은 8명이 분모입니다. NULL을 0으로 바꾼 평균은 69명이 분모입니다.
-- 결과 확인 | 1행
-- 전체직원 | 등록직원 | 등록직원평균 | 전체직원평균_미등록0
-- 69 | 8 | 0.0713 | 0.0083
SELECT COUNT(*) AS 전체직원,
       COUNT(commission_pct) AS 등록직원,
       ROUND(AVG(commission_pct), 4) AS 등록직원평균,
       ROUND(AVG(COALESCE(commission_pct, 0)), 4) AS 전체직원평균_미등록0
FROM public.employees;

-- [과제 03] 미등록 데이터가 없는지 확인
-- 부서 미배정 직원 수와 부서 배정 직원 수, 고유 부서번호 개수를 한 행으로 출력하시오.
-- 결과 확인 | 1행
-- 부서미배정 | 부서배정 | 부서종류
-- 2 | 67 | 8
SELECT COUNT(*) - COUNT(department_id) AS 부서미배정,
       COUNT(department_id) AS 부서배정,
       COUNT(DISTINCT department_id) AS 부서종류
FROM public.employees;

-- [과제 04] 부서별 급여 현황 TOP 5
-- 부서번호별 직원 수, 급여합계, 평균급여(반올림한 정수)를 계산하고 급여합계 상위 5개만 조회하시오. NULL 부서는 제외한다.
-- 결과 확인 | 5행
-- department_id | 직원수 | 급여합계 | 평균급여
-- 40 | 16 | 91,900,000 | 5,743,750
-- 50 | 11 | 59,200,000 | 5,381,818
-- 60 | 9 | 44,000,000 | 4,888,889
-- 10 | 6 | 36,800,000 | 6,133,333
-- 70 | 7 | 35,700,000 | 5,100,000
SELECT department_id,
       COUNT(*) AS 직원수,
       SUM(salary) AS 급여합계,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 급여합계 DESC, department_id
LIMIT 5;

-- [과제 05] 직무별 평균 급여와 직원 수
-- 직무별 직원 수·평균급여(만원 단위 소수 1자리)·최저급여를 조회하시오. 직원 수 내림차순, 직무코드 오름차순으로 정렬하시오.
-- 결과 확인 | 11행
-- job_id | 직원수 | 평균급여_만원 | 최저급여
-- DEV | 14 | 589.3 | 4,800,000
-- DATA | 9 | 535.6 | 4,500,000
-- MANAGER | 8 | 790.0 | 7,600,000
-- SALES | 8 | 451.3 | 3,700,000
-- MKT | 6 | 468.3 | 4,300,000
-- ADMIN | 5 | 378.0 | 3,400,000
-- CS | 5 | 348.0 | 3,100,000
-- INTERN | 5 | 228.0 | 2,200,000
-- FIN | 4 | 432.5 | 3,900,000
-- HR | 4 | 405.0 | 3,800,000
-- CEO | 1 | 1330.0 | 13,300,000
SELECT job_id,
       COUNT(*) AS 직원수,
       ROUND(AVG(salary)::NUMERIC / 10000, 1) AS 평균급여_만원,
       MIN(salary) AS 최저급여
FROM public.employees
GROUP BY job_id
ORDER BY 직원수 DESC, job_id;

-- [과제 06] 부서별 재직/휴직/퇴사 분포
-- 부서별 전체 인원, 재직 인원, 휴직 인원, 퇴사 인원을 한 행으로 조회하시오. NULL 부서는 제외한다.
-- 풀이 확인
-- 각 부서에서 전체 인원은 재직·휴직·퇴사 인원을 더한 값입니다.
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
       COUNT(*) FILTER (WHERE employment_status='재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status='휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status='퇴사') AS 퇴사
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- [과제 07] 재직 인원 5명 이상인 부서
-- 재직 직원만 대상으로 부서별 인원을 집계하고, 재직 인원이 5명 이상인 부서만 조회하시오. 큰 순서로 정렬하시오.
-- 풀이 확인
-- 재직 직원만 집계합니다. 인원이 5명인 부서도 결과에 포함됩니다.
-- 결과 확인 | 8행
-- department_id | 재직인원
-- 40 | 15
-- 50 | 10
-- 60 | 9
-- 10 | 6
-- 20 | 6
-- 70 | 6
-- 80 | 6
-- 30 | 5
SELECT department_id, COUNT(*) AS 재직인원
FROM public.employees
WHERE employment_status='재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY 재직인원 DESC, department_id;

-- [과제 08] 직무별 급여 규모가 큰 그룹
-- 직무별 월급여 총액이 3천만 원 이상이고 해당 직무 직원이 3명 이상인 그룹만 출력하시오. 급여 총액 순으로 정렬하시오.
-- 결과 확인 | 4행
-- job_id | 인원 | 급여합계
-- DEV | 14 | 82,500,000
-- MANAGER | 8 | 63,200,000
-- DATA | 9 | 48,200,000
-- SALES | 8 | 36,100,000
SELECT job_id,
       COUNT(*) AS 인원,
       SUM(salary) AS 급여합계
FROM public.employees
GROUP BY job_id
HAVING SUM(salary) >= 30000000
   AND COUNT(*) >= 3
ORDER BY 급여합계 DESC;

-- [과제 09] 평균 급여가 높은 직무군 분석
-- 재직 직원만 대상으로 직무별 인원과 평균 급여를 계산하고, 재직 직원 3명 이상·평균 급여 500만원 이상인 직무만 조회하시오.
-- 풀이 확인
-- 인원과 평균 모두 재직 직원 기준입니다. 500만 원 조건은 반올림하기 전 값으로 판단합니다.
-- 결과 확인 | 3행
-- job_id | 재직직원수 | 평균급여
-- MANAGER | 8 | 7,900,000
-- DEV | 13 | 5,930,769
-- DATA | 8 | 5,375,000
SELECT job_id,
       COUNT(*) AS 재직직원수,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
WHERE employment_status='재직'
GROUP BY job_id
HAVING COUNT(*) >= 3
   AND AVG(salary) >= 5000000
ORDER BY 평균급여 DESC;

-- [과제 10] 전체 직원 상태/부서 스냅샷
-- 전체 직원 수, 재직/휴직/퇴사 인원, 개발팀·데이터분석팀 인원을 한 번의 SELECT로 조회하시오. FILTER를 사용하시오.
-- 결과 확인 | 1행
-- 전체인원 | 재직 | 휴직 | 퇴사 | 개발팀 | 데이터분석팀
-- 69 | 65 | 2 | 2 | 16 | 11
SELECT COUNT(*) AS 전체인원,
       COUNT(*) FILTER (WHERE employment_status='재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status='휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status='퇴사') AS 퇴사,
       COUNT(*) FILTER (WHERE department_id=40) AS 개발팀,
       COUNT(*) FILTER (WHERE department_id=50) AS 데이터분석팀
FROM public.employees;

-- [과제 11] 직무별 재직률 계산
-- 직무별 전체 인원, 재직 인원과 재직률(%, 소수 2자리)을 구하시오. 0분모 안전 처리를 포함하고 재직률 오름차순으로 정렬하시오.
-- 풀이 확인
-- 재직률은 재직 인원 ÷ 전체 인원 × 100입니다. 소수 둘째 자리까지 확인하세요.
-- 결과 확인 | 11행
-- job_id | 전체 | 재직 | 재직률_pct
-- FIN | 4 | 3 | 75.00
-- MKT | 6 | 5 | 83.33
-- DATA | 9 | 8 | 88.89
-- DEV | 14 | 13 | 92.86
-- ADMIN | 5 | 5 | 100.00
-- CEO | 1 | 1 | 100.00
-- CS | 5 | 5 | 100.00
-- HR | 4 | 4 | 100.00
-- INTERN | 5 | 5 | 100.00
-- MANAGER | 8 | 8 | 100.00
-- SALES | 8 | 8 | 100.00
SELECT job_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status='재직') AS 재직,
       ROUND(
         COUNT(*) FILTER (WHERE employment_status='재직')::NUMERIC
         / NULLIF(COUNT(*),0) * 100, 2
       ) AS 재직률_pct
FROM public.employees
GROUP BY job_id
ORDER BY 재직률_pct, job_id;

-- [과제 12] 팀별 부재율 0분모 안전 처리
-- 부서별 휴직·퇴사 인원을 부재자로 정의하고, 부재율(%, 소수 1자리)을 계산하시오. 전체 인원과 부재 인원을 함께 출력하고 부재율이 높은
-- 순서로 정렬하시오.
-- 풀이 확인
-- 부서는 부서번호가 있는 직원만 집계합니다. 부재 인원에는 휴직과 퇴사가 모두 포함됩니다.
-- 결과 확인 | 8행
-- department_id | 전체 | 부재인원 | 부재율_pct
-- 30 | 6 | 1 | 16.7
-- 70 | 7 | 1 | 14.3
-- 50 | 11 | 1 | 9.1
-- 40 | 16 | 1 | 6.3
-- 10 | 6 | 0 | 0
-- 20 | 6 | 0 | 0
-- 60 | 9 | 0 | 0
-- 80 | 6 | 0 | 0
SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status IN ('휴직','퇴사')) AS 부재인원,
       ROUND(
         COUNT(*) FILTER (WHERE employment_status IN ('휴직','퇴사'))::NUMERIC
         / NULLIF(COUNT(*),0) * 100, 1
       ) AS 부재율_pct
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 부재율_pct DESC, department_id;

-- [과제 13] CASE WHEN와 FILTER 동일성 검증
-- 재직 직원 수를 CASE WHEN 및 FILTER로 각각 계산하고 두 값이 일치하는지 비교하는 결과 컬럼도 출력하시오.
-- 결과 확인 | 1행
-- case집계 | filter집계 | 일치여부
-- 65 | 65 | true
SELECT COUNT(CASE WHEN employment_status='재직' THEN 1 END) AS CASE집계,
       COUNT(*) FILTER (WHERE employment_status='재직') AS FILTER집계,
       COUNT(CASE WHEN employment_status='재직' THEN 1 END)
         = COUNT(*) FILTER (WHERE employment_status='재직') AS 일치여부
FROM public.employees;

-- [과제 14] 프로젝트 예산 보고서: 그룹·집계·FILTER
-- 기존 projects에서 프로젝트 상태별 개수, 예산 합계, 평균 예산, 3억 이상 프로젝트 개수를 구하시오. 프로젝트 수가 2개 이상인
-- 상태만 출력하시오.
-- 풀이 확인
-- 과제의 고예산 기준은 3억 원 이상입니다. 프로젝트 수가 2개 이상인 상태만 나옵니다.
-- 결과 확인 | 3행
-- project_status | 프로젝트수 | 예산합계 | 평균예산 | 고예산프로젝트
-- 진행 | 8 | 2,990,000,000 | 373,750,000 | 5
-- 완료 | 5 | 2,030,000,000 | 406,000,000 | 3
-- 계획 | 2 | 355,000,000 | 177,500,000 | 0
SELECT project_status,
       COUNT(*) AS 프로젝트수,
       SUM(budget) AS 예산합계,
       ROUND(AVG(budget), 0) AS 평균예산,
       COUNT(*) FILTER (WHERE budget >= 300000000) AS 고예산프로젝트
FROM public.projects
GROUP BY project_status
HAVING COUNT(*) >= 2
ORDER BY 프로젝트수 DESC, project_status;
