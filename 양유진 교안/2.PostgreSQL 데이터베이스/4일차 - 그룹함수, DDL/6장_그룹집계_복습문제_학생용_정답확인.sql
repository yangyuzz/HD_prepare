-- PostgreSQL 6장 그룹 집계 | 복습문제 학생용 정답 및 확인 | 14문항
-- DBeaver에서 수업용 hd 데이터베이스에 연결하세요.
-- 본인 쿼리를 먼저 실행한 뒤 같은 번호의 정답 SQL을 Ctrl+Enter로 실행하세요.
-- '결과 확인'의 행 수와 값, 문제에서 요구한 정렬 순서를 비교하세요.
-- 표의 값은 hd_sample_data.sql의 초기 데이터 기준입니다.
-- 결과의 숫자 구분 쉼표와 소수점 끝의 0은 화면 표시 설정에 따라 다를 수 있습니다.
-- 동률의 추가 정렬 기준을 문제에서 지정하지 않았다면 같은 값의 행 순서는 달라도 됩니다.

-- [복습 01] COUNT 반환 차이 설명
-- COUNT(*), COUNT(department_id), COUNT(DISTINCT department_id)가 각각 무엇을 세는지 설명하고
-- 실제 값도 작성한다.
-- 정답 확인
-- COUNT(*)는 모든 직원 행을 세어 69입니다.
-- COUNT(department_id)는 부서번호가 있는 행을 세어 67입니다.
-- COUNT(DISTINCT department_id)는 NULL을 제외한 부서번호 종류를 세어 8입니다.

-- [복습 02] 집계 종류 구분
-- SUM·AVG·MIN·MAX의 역할을 한 문장씩 쓰고 AVG가 NULL 값을 어떻게 처리하는지 설명한다.
-- 정답 확인
-- SUM은 합계, AVG는 평균, MIN은 최솟값, MAX는 최댓값을 구합니다.
-- AVG는 값이 NULL인 행을 합계와 분모에서 제외합니다.

-- [복습 03] 급여 평균과 최소·최대
-- employees에서 직원 수, 평균 급여(둘째 자리), 최저·최고 급여를 조회한다.
-- 결과 확인 | 1행
-- 직원수 | 평균급여 | 최저급여 | 최고급여
-- 69 | 5,110,144.93 | 2,200,000 | 13,300,000
SELECT COUNT(*) AS 직원수,
       ROUND(AVG(salary), 2) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees;

-- [복습 04] 0행과 NULL 처리 설명
-- 조건에 맞는 행이 0개일 때 COUNT/SUM/AVG/MIN/MAX 결과를 쓰고, SUM을 0으로 표시하는 방법을 설명한다.
-- 정답 확인
-- 조건에 맞는 행이 0개일 때 COUNT는 0, SUM·AVG·MIN·MAX는 NULL입니다.
-- COALESCE(SUM(salary), 0)은 합계가 NULL일 때 0으로 보여줍니다.

-- [복습 05] 안전한 비율 만들기
-- 전체 직원 중 재직 직원 비율을 ROUND(...,2)로 구한다. ::NUMERIC과 NULLIF를 반드시 사용한다.
-- 결과 확인 | 1행
-- 재직률_pct
-- 94.20
SELECT ROUND(
         COUNT(*) FILTER (WHERE employment_status = '재직')::NUMERIC
         / NULLIF(COUNT(*), 0) * 100, 2
       ) AS 재직률_pct
FROM public.employees;

-- [복습 06] ROUND 타입 오류 설명
-- ROUND(AVG(salary::DOUBLE PRECISION), 2)가 PostgreSQL에서 왜 오류인지, 어떤 형변환으로 해결하는지
-- 설명한다.
-- 정답 확인
-- PostgreSQL의 ROUND(값, 자릿수)는 첫 번째 인수로 NUMERIC을 받습니다.
-- AVG(salary::DOUBLE PRECISION)은 DOUBLE PRECISION이므로 다음처럼 변환합니다.
-- ROUND(AVG(salary::DOUBLE PRECISION)::NUMERIC, 2)

-- [복습 07] 직무별 직원 수 조회
-- job_id별 직원 수를 집계하고 인원이 많은 순서로 정렬한다.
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

-- [복습 08] GROUP BY 오류 판단
-- SELECT department_id, first_name, COUNT(*) FROM employees GROUP BY
-- department_id 문장이 오류인 이유와 수정법을 설명한다.
-- 정답 확인
-- 같은 department_id에 여러 first_name이 있을 수 있어 그룹별 이름이 정해지지 않습니다.
-- 부서별 인원이 목적이면 SELECT에서 first_name을 뺍니다.
-- 부서와 이름 조합별 인원이 필요하면 first_name도 GROUP BY에 넣습니다.

-- [복습 09] WHERE와 HAVING 비교
-- 재직 직원만 집계한 후 재직 인원이 8명 이상인 부서번호와 인원을 조회한다. 부서번호 NULL은 제외한다.
-- 풀이 확인
-- WHERE로 재직자와 배정된 부서만 남긴 다음 HAVING으로 8명 이상인 부서를 고릅니다.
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

-- [복습 10] SQL 논리적 처리 순서
-- SELECT·FROM·WHERE·GROUP BY·HAVING·ORDER BY·LIMIT을 작성 순서와 처리 순서로 각각 나열한다.
-- 정답 확인
-- 작성 순서 | SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY → LIMIT
-- 논리적 처리 순서 | FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT

-- [복습 11] 재직·휴직·퇴사 FILTER 작성
-- COUNT(*) FILTER를 사용해 전체 인원과 재직·휴직·퇴사 인원을 한 행으로 조회한다.
-- 결과 확인 | 1행
-- 전체 | 재직 | 휴직 | 퇴사
-- 69 | 65 | 2 | 2
SELECT COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status = '퇴사') AS 퇴사
FROM public.employees;

-- [복습 12] CASE WHEN과 FILTER 비교
-- 조건부 COUNT를 CASE WHEN과 FILTER로 작성하는 원리 차이와 일반 WHERE와 FILTER의 차이를 설명한다.
-- 정답 확인
-- COUNT(CASE WHEN 조건 THEN 1 END)는 조건이 참이면 1을 세고, 그 외 NULL은 제외합니다.
-- COUNT(*) FILTER (WHERE 조건)은 해당 집계에 조건을 만족하는 행만 사용합니다.
-- 일반 WHERE는 그룹화와 집계 전에 쿼리 전체의 입력 행을 줄입니다.

-- [복습 13] 부서별 직원 현황표
-- 부서번호별 전체·재직·휴직 직원을 집계한다. 부서번호 NULL은 제외한다.
-- 결과 확인 | 8행
-- department_id | 전체 | 재직 | 휴직
-- 10 | 6 | 6 | 0
-- 20 | 6 | 6 | 0
-- 30 | 6 | 5 | 1
-- 40 | 16 | 15 | 0
-- 50 | 11 | 10 | 1
-- 60 | 9 | 9 | 0
-- 70 | 7 | 6 | 0
-- 80 | 6 | 6 | 0
SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY department_id;

-- [복습 14] 별칭 사용 가능 절
-- SELECT 별칭 cnt를 GROUP BY·ORDER BY·WHERE·HAVING에서 각각 사용할 수 있는지 설명하고, 이름 충돌 위험도
-- 서술한다.
-- 정답 확인
-- GROUP BY와 ORDER BY는 SELECT 출력 별칭을 참조할 수 있고, WHERE와 HAVING은 참조할 수 없습니다.
-- 다만 COUNT(*)에 붙인 cnt는 집계 결과이므로 GROUP BY cnt의 그룹 기준으로 사용할 수 없습니다.
-- 별칭과 원본 열 이름이 겹치면 이름만 쓴 GROUP BY는 원본 열, ORDER BY는 출력 별칭을 우선합니다.
