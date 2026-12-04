-- PostgreSQL 04장 | 집계 함수와 그룹 분석 | 실습 모범답안
-- 교안: PostgreSQL_04장_집계함수와그룹.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- SQL 작성 9문항과 개념 확인 5문항입니다.

-- -----------------------------------------------------------------------------

-- [실습 01] 세 가지 COUNT 결과 조회
-- 교안 설명: 7~9, 31쪽
-- 문제: employees에서 COUNT(*), COUNT(department_id), COUNT(DISTINCT department_id)의 결과를 한 행으로 조회하시오.
-- 세 값이 다른 이유도 주석으로 적으시오.

-- 모범답안

SELECT COUNT(*) AS 전체직원,
       COUNT(department_id) AS 부서배정,
       COUNT(DISTINCT department_id) AS 부서종류
FROM public.employees;

-- COUNT(*)는 모든 직원 행을 세어 69입니다.
-- COUNT(department_id)는 부서번호가 있는 행을 세어 67입니다.
-- COUNT(DISTINCT department_id)는 NULL을 제외한 부서번호 종류를 세어 8입니다.

-- 예상 실행 결과 | 총 1행
-- 전체직원 | 부서배정 | 부서종류
-- 69 | 67 | 8

-- -----------------------------------------------------------------------------

-- [실습 02] 집계 종류 구분 | 개념 확인
-- 교안 설명: 7, 10쪽
-- 문제: SUM·AVG·MIN·MAX의 역할을 한 문장씩 쓰고 AVG가 NULL 값을 어떻게 처리하는지 설명한다.

-- 모범답안

-- SUM은 합계, AVG는 평균, MIN은 최솟값, MAX는 최댓값을 구합니다.
-- AVG는 값이 NULL인 행을 합계와 분모에서 제외합니다.

-- -----------------------------------------------------------------------------

-- [실습 03] 급여 평균과 최소·최대
-- 교안 설명: 10쪽
-- 문제: employees에서 직원 수, 평균 급여(둘째 자리), 최저·최고 급여를 조회한다.

-- 모범답안

SELECT COUNT(*) AS 직원수,
       ROUND(AVG(salary), 2) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 직원수 | 평균급여 | 최저급여 | 최고급여
-- 69 | 5110144.93 | 2200000 | 13300000

-- -----------------------------------------------------------------------------

-- [실습 04] 대상 행이 0개일 때 결과 확인
-- 교안 설명: 11, 31쪽
-- 문제: employees에서 직무 코드가 'NO_JOB'인 직원을 대상으로 직원 수, 급여 합계, 평균, 최저, 최고를 조회하시오.
-- 급여 합계가 NULL이면 0으로 표시한 값도 같은 행에 추가하시오.

-- 모범답안

SELECT COUNT(*) AS 직원수,
       SUM(salary) AS 급여합계,
       AVG(salary) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여,
       COALESCE(SUM(salary), 0) AS 급여합계_0
FROM public.employees
WHERE job_id = 'NO_JOB';

-- 조건에 맞는 행이 0개일 때 COUNT는 0, SUM·AVG·MIN·MAX는 NULL입니다.
-- COALESCE(SUM(salary), 0)은 합계가 NULL일 때 0으로 보여줍니다.

-- 예상 실행 결과 | 총 1행
-- 직원수 | 급여합계 | 평균급여 | 최저급여 | 최고급여 | 급여합계_0
-- 0 | NULL | NULL | NULL | NULL | 0

-- -----------------------------------------------------------------------------

-- [실습 05] 안전한 비율 만들기
-- 교안 설명: 6, 26, 31~32쪽
-- 문제: 전체 직원 중 재직 직원 비율을 ROUND(...,2)로 구한다. ::NUMERIC과 NULLIF를 반드시 사용한다.
-- 결과는 백분율(%)로 표시하시오.

-- 모범답안

SELECT ROUND(
         COUNT(*) FILTER (WHERE employment_status = '재직')::NUMERIC
         / NULLIF(COUNT(*), 0) * 100, 2
       ) AS 재직률_pct
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 재직률_pct
-- 94.20

-- -----------------------------------------------------------------------------

-- [실습 06] ROUND 타입 오류 설명 | 개념 확인
-- 교안 설명: 10, 31쪽
-- 문제: ROUND(AVG(salary::DOUBLE PRECISION), 2)가 PostgreSQL에서 왜 오류인지, 어떤 형변환으로
-- 해결하는지 설명한다.

-- 모범답안

-- PostgreSQL의 ROUND(값, 자릿수)는 첫 번째 인수로 NUMERIC을 받습니다.
-- AVG(salary::DOUBLE PRECISION)은 DOUBLE PRECISION이므로 다음처럼 변환합니다.
-- ROUND(AVG(salary::DOUBLE PRECISION)::NUMERIC, 2)

-- -----------------------------------------------------------------------------

-- [실습 07] 직무별 직원 수 조회
-- 교안 설명: 15~16쪽
-- 문제: job_id별 직원 수를 집계하고 인원이 많은 순서로 정렬한다.
-- 인원이 같으면 직무 코드 오름차순으로 정렬하시오.

-- 모범답안

SELECT job_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY job_id
ORDER BY 직원수 DESC, job_id;

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_id | 직원수
-- DEV | 14
-- DATA | 9
-- MANAGER | 8
-- SALES | 8
-- MKT | 6
-- ADMIN | 5

-- -----------------------------------------------------------------------------

-- [실습 08] 부서별 직원 수 쿼리의 GROUP BY 오류 고치기
-- 교안 설명: 16~17쪽
-- 문제: 다음 쿼리를 부서별 직원 수를 조회하는 SQL로 고치고, first_name이 문제인 이유를 주석으로 적으시오.
-- 결과에는 부서번호와 인원 수만 표시하고, 부서번호 오름차순으로 정렬하되 NULL을 마지막에 두시오.
-- 수정 전 SQL: SELECT department_id, first_name, COUNT(*) FROM employees GROUP BY department_id;

-- 모범답안

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

-- 같은 department_id에 여러 first_name이 있을 수 있어 그룹별 이름이 정해지지 않습니다.
-- 부서별 인원이 목적이면 SELECT에서 first_name을 뺍니다.
-- 부서와 이름 조합별 인원이 필요하면 first_name도 GROUP BY에 넣습니다.

-- 예상 실행 결과 | 총 9행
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

-- -----------------------------------------------------------------------------

-- [실습 09] WHERE와 HAVING 비교
-- 교안 설명: 17~22쪽
-- 문제: 재직 직원만 집계한 후 재직 인원이 8명 이상인 부서번호와 인원을 조회한다. 부서번호 NULL은 제외한다.
-- 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id, COUNT(*) AS 재직인원
FROM public.employees
WHERE employment_status = '재직'
  AND department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 8
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | 재직인원
-- 40 | 15
-- 50 | 10
-- 60 | 9

-- -----------------------------------------------------------------------------

-- [실습 10] SQL 논리적 처리 순서 | 개념 확인
-- 교안 설명: 17~22쪽
-- 문제: SELECT·FROM·WHERE·GROUP BY·HAVING·ORDER BY·LIMIT을 작성 순서와 처리 순서로 각각 나열한다.

-- 모범답안

-- 작성 순서 | SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT
-- 논리적 처리 순서 | FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT

-- -----------------------------------------------------------------------------

-- [실습 11] 재직·휴직·퇴사 FILTER 작성
-- 교안 설명: 24~29쪽
-- 문제: COUNT(*) FILTER를 사용해 전체 인원과 재직·휴직·퇴사 인원을 한 행으로 조회한다.

-- 모범답안

SELECT COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status = '퇴사') AS 퇴사
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체 | 재직 | 휴직 | 퇴사
-- 69 | 65 | 2 | 2

-- -----------------------------------------------------------------------------

-- [실습 12] CASE WHEN과 FILTER 비교 | 개념 확인
-- 교안 설명: 24~29쪽
-- 문제: 조건부 COUNT를 CASE WHEN과 FILTER로 작성하는 원리 차이와 일반 WHERE와 FILTER의 차이를 설명한다.

-- 모범답안

-- COUNT(CASE WHEN 조건 THEN 1 END)는 조건이 참이면 1을 세고, 그 외 NULL은 제외합니다.
-- COUNT(*) FILTER (WHERE 조건)은 해당 집계에 조건을 만족하는 행만 사용합니다.
-- 일반 WHERE는 그룹화와 집계 전에 쿼리 전체의 입력 행을 줄입니다.

-- -----------------------------------------------------------------------------

-- [실습 13] 부서별 직원 현황표
-- 교안 설명: 26~29쪽
-- 문제: 부서번호별 전체·재직·휴직 직원을 집계한다. 부서번호 NULL은 제외한다.
-- 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 전체 | 재직 | 휴직
-- 10 | 6 | 6 | 0
-- 20 | 6 | 6 | 0
-- 30 | 6 | 5 | 1
-- 40 | 16 | 15 | 0
-- 50 | 11 | 10 | 1
-- 60 | 9 | 9 | 0
-- 70 | 7 | 6 | 0
-- 80 | 6 | 6 | 0

-- -----------------------------------------------------------------------------

-- [실습 14] 별칭 사용 가능 절 | 개념 확인
-- 교안 설명: 30, 32쪽
-- 문제: SELECT 별칭 cnt를 GROUP BY·ORDER BY·WHERE·HAVING에서 각각 사용할 수 있는지 설명하고, 이름 충돌
-- 위험도 서술한다.

-- 모범답안

-- GROUP BY와 ORDER BY는 SELECT 출력 별칭을 참조할 수 있고, WHERE와 HAVING은 참조할 수 없습니다.
-- 다만 COUNT(*)에 붙인 cnt는 집계 결과이므로 GROUP BY cnt의 그룹 기준으로 사용할 수 없습니다.
-- 별칭과 원본 열 이름이 겹치면 이름만 쓴 GROUP BY는 원본 열, ORDER BY는 출력 별칭을 우선합니다.
