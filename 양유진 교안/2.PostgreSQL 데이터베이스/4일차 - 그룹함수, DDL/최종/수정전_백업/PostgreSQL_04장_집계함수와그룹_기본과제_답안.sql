-- PostgreSQL 04장 | 집계 함수와 그룹 분석 | 기본과제 모범답안
-- 교안: PostgreSQL_04장_집계함수와그룹.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 09·11·12·13·14번은 선택 도전이며, 나머지 9문항을 기본 제출합니다.

-- -----------------------------------------------------------------------------

-- [기본과제 01] 전체 직원 급여 보고서
-- 교안 설명: 5~10쪽
-- 문제: 직원 수, 총급여, 평균급여(소수 2자리), 최저/최고 급여, 최초/최근 입사일을 한 행으로 보고하시오.

-- 모범답안

SELECT COUNT(*) AS 직원수,
       SUM(salary) AS 총급여,
       ROUND(AVG(salary), 2) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여,
       MIN(hire_date) AS 최초입사일,
       MAX(hire_date) AS 최근입사일
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 직원수 | 총급여 | 평균급여 | 최저급여 | 최고급여 | 최초입사일 | 최근입사일
-- 69 | 352600000 | 5110144.93 | 2200000 | 13300000 | 2014-03-02 | 2026-10-06

-- -----------------------------------------------------------------------------

-- [기본과제 02] 수수료율 NULL의 영향 비교
-- 교안 설명: 7~10쪽
-- 문제: 전체 직원의 commission_pct 대해 직원 수, 등록 인원, 등록된 직원의 평균 수수료율, NULL을 0으로 간주한 전체 평균을
-- 출력하시오.
-- 두 평균은 소수 넷째 자리까지 반올림하시오.

-- 모범답안

SELECT COUNT(*) AS 전체직원,
       COUNT(commission_pct) AS 등록직원,
       ROUND(AVG(commission_pct), 4) AS 등록직원평균,
       ROUND(AVG(COALESCE(commission_pct, 0)), 4) AS 전체직원평균_미등록0
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체직원 | 등록직원 | 등록직원평균 | 전체직원평균_미등록0
-- 69 | 8 | 0.0713 | 0.0083

-- -----------------------------------------------------------------------------

-- [기본과제 03] 부서 배정·미배정 인원과 부서 종류
-- 교안 설명: 7~9쪽
-- 문제: 부서 미배정 직원 수와 부서 배정 직원 수, 고유 부서번호 개수를 한 행으로 출력하시오.

-- 모범답안

SELECT COUNT(*) - COUNT(department_id) AS 부서미배정,
       COUNT(department_id) AS 부서배정,
       COUNT(DISTINCT department_id) AS 부서종류
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 부서미배정 | 부서배정 | 부서종류
-- 2 | 67 | 8

-- -----------------------------------------------------------------------------

-- [기본과제 04] 부서별 급여 현황 TOP 5
-- 교안 설명: 13~16쪽
-- 문제: 부서번호별 직원 수, 급여합계, 평균급여(반올림한 정수)를 계산하고 급여합계 상위 5개만 조회하시오. NULL 부서는 제외한다.
-- 급여합계 내림차순, 동점은 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id,
       COUNT(*) AS 직원수,
       SUM(salary) AS 급여합계,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 급여합계 DESC, department_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- department_id | 직원수 | 급여합계 | 평균급여
-- 40 | 16 | 91900000 | 5743750
-- 50 | 11 | 59200000 | 5381818
-- 60 | 9 | 44000000 | 4888889
-- 10 | 6 | 36800000 | 6133333
-- 70 | 7 | 35700000 | 5100000

-- -----------------------------------------------------------------------------

-- [기본과제 05] 직무별 평균 급여와 직원 수
-- 교안 설명: 15~16쪽
-- 문제: 직무별 직원 수·평균급여(만원 단위 소수 1자리)·최저급여를 조회하시오. 직원 수 내림차순, 직무코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id,
       COUNT(*) AS 직원수,
       ROUND(AVG(salary)::NUMERIC / 10000, 1) AS 평균급여_만원,
       MIN(salary) AS 최저급여
FROM public.employees
GROUP BY job_id
ORDER BY 직원수 DESC, job_id;

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_id | 직원수 | 평균급여_만원 | 최저급여
-- DEV | 14 | 589.3 | 4800000
-- DATA | 9 | 535.6 | 4500000
-- MANAGER | 8 | 790.0 | 7600000
-- SALES | 8 | 451.3 | 3700000
-- MKT | 6 | 468.3 | 4300000
-- ADMIN | 5 | 378.0 | 3400000

-- -----------------------------------------------------------------------------

-- [기본과제 06] 부서별 재직/휴직/퇴사 분포
-- 교안 설명: 15, 26~29쪽
-- 문제: 부서별 전체 인원, 재직 인원, 휴직 인원, 퇴사 인원을 조회하시오. NULL 부서는 제외한다.
-- 부서마다 한 행을 출력하고 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status='재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status='휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status='퇴사') AS 퇴사
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 전체 | 재직 | 휴직 | 퇴사
-- 10 | 6 | 6 | 0 | 0
-- 20 | 6 | 6 | 0 | 0
-- 30 | 6 | 5 | 1 | 0
-- 40 | 16 | 15 | 0 | 1
-- 50 | 11 | 10 | 1 | 0
-- 60 | 9 | 9 | 0 | 0
-- 70 | 7 | 6 | 0 | 1
-- 80 | 6 | 6 | 0 | 0

-- -----------------------------------------------------------------------------

-- [기본과제 07] 재직 인원 5명 이상인 부서
-- 교안 설명: 17~22쪽
-- 문제: 재직 직원만 대상으로 부서별 인원을 집계하고, 재직 인원이 5명 이상인 부서만 조회하시오. 재직 인원이 많은 순서로 정렬하시오.
-- 부서 미배정 직원은 제외하고, 인원이 같으면 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id, COUNT(*) AS 재직인원
FROM public.employees
WHERE employment_status='재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY 재직인원 DESC, department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 재직인원
-- 40 | 15
-- 50 | 10
-- 60 | 9
-- 10 | 6
-- 20 | 6
-- 70 | 6
-- 80 | 6
-- 30 | 5

-- -----------------------------------------------------------------------------

-- [기본과제 08] 직무별 급여 규모가 큰 그룹
-- 교안 설명: 15, 20~22쪽
-- 문제: 직무별 월급여 총액이 3천만 원 이상이고 해당 직무 직원이 3명 이상인 그룹만 출력하시오.
-- 급여합계가 큰 순서로 정렬하고, 동점은 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id,
       COUNT(*) AS 인원,
       SUM(salary) AS 급여합계
FROM public.employees
GROUP BY job_id
HAVING SUM(salary) >= 30000000
   AND COUNT(*) >= 3
ORDER BY 급여합계 DESC, job_id;

-- 예상 실행 결과 | 총 4행
-- job_id | 인원 | 급여합계
-- DEV | 14 | 82500000
-- MANAGER | 8 | 63200000
-- DATA | 9 | 48200000
-- SALES | 8 | 36100000

-- -----------------------------------------------------------------------------

-- [기본과제 09] 평균 급여가 높은 직무군 분석 | 선택 도전
-- 교안 설명: 15, 20~22쪽
-- 문제: 재직 직원만 대상으로 직무별 인원과 평균 급여를 계산하고, 재직 직원 3명 이상·평균 급여 500만원 이상인 직무만 조회하시오.
-- 평균급여는 정수로 반올림해 표시하고, 표시한 평균급여 내림차순으로 정렬하시오. 동점은 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id,
       COUNT(*) AS 재직직원수,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
WHERE employment_status='재직'
GROUP BY job_id
HAVING COUNT(*) >= 3
   AND AVG(salary) >= 5000000
ORDER BY 평균급여 DESC, job_id;

-- 예상 실행 결과 | 총 3행
-- job_id | 재직직원수 | 평균급여
-- MANAGER | 8 | 7900000
-- DEV | 13 | 5930769
-- DATA | 8 | 5375000

-- -----------------------------------------------------------------------------

-- [기본과제 10] 전체 직원 상태/부서 스냅샷
-- 교안 설명: 24~29쪽
-- 문제: 전체 직원 수, 재직/휴직/퇴사 인원, 개발팀·데이터분석팀 인원을 한 번의 SELECT로 조회하시오. FILTER를 사용하시오.

-- 모범답안

SELECT COUNT(*) AS 전체인원,
       COUNT(*) FILTER (WHERE employment_status='재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status='휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status='퇴사') AS 퇴사,
       COUNT(*) FILTER (WHERE department_id=40) AS 개발팀,
       COUNT(*) FILTER (WHERE department_id=50) AS 데이터분석팀
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체인원 | 재직 | 휴직 | 퇴사 | 개발팀 | 데이터분석팀
-- 69 | 65 | 2 | 2 | 16 | 11

-- -----------------------------------------------------------------------------

-- [기본과제 11] 직무별 재직률 계산 | 선택 도전
-- 교안 설명: 26, 29~32쪽
-- 문제: 직무별 전체 인원, 재직 인원과 재직률(%, 소수 2자리)을 구하시오. 0분모 안전 처리를 포함하고 재직률 오름차순으로 정렬하시오.
-- 재직률이 같으면 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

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

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_id | 전체 | 재직 | 재직률_pct
-- FIN | 4 | 3 | 75.00
-- MKT | 6 | 5 | 83.33
-- DATA | 9 | 8 | 88.89
-- DEV | 14 | 13 | 92.86
-- ADMIN | 5 | 5 | 100.00
-- CEO | 1 | 1 | 100.00

-- -----------------------------------------------------------------------------

-- [기본과제 12] 팀별 부재율 0분모 안전 처리 | 선택 도전
-- 교안 설명: 26, 29~32쪽
-- 문제: 부서별 휴직·퇴사 인원을 부재자로 정의하고, 부재율(%, 소수 1자리)을 계산하시오. 전체 인원과 부재 인원을 함께 출력하고 부재율이 높은
-- 순서로 정렬하시오.
-- 부서 미배정 직원은 제외하고, 부재율이 같으면 부서번호 오름차순으로 정렬하시오.

-- 모범답안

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

-- 예상 실행 결과 | 총 8행
-- department_id | 전체 | 부재인원 | 부재율_pct
-- 30 | 6 | 1 | 16.7
-- 70 | 7 | 1 | 14.3
-- 50 | 11 | 1 | 9.1
-- 40 | 16 | 1 | 6.3
-- 10 | 6 | 0 | 0.0
-- 20 | 6 | 0 | 0.0
-- 60 | 9 | 0 | 0.0
-- 80 | 6 | 0 | 0.0

-- -----------------------------------------------------------------------------

-- [기본과제 13] CASE WHEN와 FILTER 동일성 검증 | 선택 도전
-- 교안 설명: 24~29쪽
-- 문제: 재직 직원 수를 CASE WHEN 및 FILTER로 각각 계산하고 두 값이 일치하는지 비교하는 결과 컬럼도 출력하시오.

-- 모범답안

SELECT COUNT(CASE WHEN employment_status='재직' THEN 1 END) AS CASE집계,
       COUNT(*) FILTER (WHERE employment_status='재직') AS FILTER집계,
       COUNT(CASE WHEN employment_status='재직' THEN 1 END)
         = COUNT(*) FILTER (WHERE employment_status='재직') AS 일치여부
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- case집계 | filter집계 | 일치여부
-- 65 | 65 | t

-- -----------------------------------------------------------------------------

-- [기본과제 14] 프로젝트 예산 보고서: 그룹·집계·FILTER | 선택 도전
-- 교안 설명: 15, 20, 25~29쪽
-- 문제: 기존 projects에서 프로젝트 상태별 개수, 예산 합계, 평균 예산, 3억 이상 프로젝트 개수를 구하시오. 프로젝트 수가 2개 이상인
-- 상태만 출력하시오.
-- 평균 예산은 정수로 반올림하고, 프로젝트 수 내림차순과 프로젝트 상태 오름차순으로 정렬하시오.

-- 모범답안

SELECT project_status,
       COUNT(*) AS 프로젝트수,
       SUM(budget) AS 예산합계,
       ROUND(AVG(budget), 0) AS 평균예산,
       COUNT(*) FILTER (WHERE budget >= 300000000) AS 고예산프로젝트
FROM public.projects
GROUP BY project_status
HAVING COUNT(*) >= 2
ORDER BY 프로젝트수 DESC, project_status;

-- 예상 실행 결과 | 총 3행
-- project_status | 프로젝트수 | 예산합계 | 평균예산 | 고예산프로젝트
-- 진행 | 8 | 2990000000 | 373750000 | 5
-- 완료 | 5 | 2030000000 | 406000000 | 3
-- 계획 | 2 | 355000000 | 177500000 | 0
