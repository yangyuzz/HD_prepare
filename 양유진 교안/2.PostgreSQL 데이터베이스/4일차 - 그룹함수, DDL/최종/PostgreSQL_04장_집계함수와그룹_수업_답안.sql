-- PostgreSQL 04장 | 집계 함수와 그룹 분석 | 수업 모범답안
-- 교안: PostgreSQL_04장_집계함수와그룹.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 10개는 SELECT부터 직접 작성하세요.
-- 빈칸 예제 32개 중 함께 채우기 12개를 먼저 풉니다. 선택 참고 20개는 필요한 경우 활용하세요.

-- -----------------------------------------------------------------------------

-- 교안 05쪽 | 집계의 역할
-- [예제 01] 집계의 역할: 여러 행을 하나로 | 함께 채우기
-- 수업 진행: 교안 05쪽
-- 교안 설명: 5~6쪽
-- 문제: employees의 전체 직원 수를 한 행으로 집계한다. 조회 전 행 수와 결과 행 수를 비교한다.

-- 빈칸 정답(위에서부터): COUNT

SELECT COUNT(*) AS 전체직원수
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체직원수
-- 69

-- -----------------------------------------------------------------------------

-- 교안 06쪽 | 0과 1을 집계하기
-- [예제 02] 0/1 값의 SUM과 AVG | 선택 참고
-- 수업 진행: 교안 06쪽
-- 교안 설명: 6, 31쪽
-- 문제: 재직이면 1, 그렇지 않으면 0인 표현식을 SUM과 AVG에 넣어 건수와 비율을 확인한다.

-- 빈칸 정답(위에서부터): CASE WHEN

SELECT SUM(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END) AS 재직직원수,
       ROUND(AVG(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END)::NUMERIC * 100, 2) AS 재직률_pct
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 재직직원수 | 재직률_pct
-- 65 | 94.20

-- -----------------------------------------------------------------------------

-- 교안 07쪽 | 수수료율과 NULL
-- [예제 03] NULL을 제외하는 AVG의 분모 | 함께 채우기
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7, 31쪽
-- 문제: 직원 100, 148, 149, 150번의 수수료율을 대상으로 COUNT(*)/COUNT(commission_pct)/SUM/AVG를
-- 비교한다.

-- 빈칸 정답(위에서부터): AVG

SELECT COUNT(*) AS 선택직원수,
       COUNT(commission_pct) AS 수수료입력건수,
       SUM(commission_pct) AS 수수료율합계,
       ROUND(AVG(commission_pct), 4) AS 수수료율평균
FROM public.employees
WHERE employee_id IN (100, 148, 149, 150);

-- 예상 실행 결과 | 총 1행
-- 선택직원수 | 수수료입력건수 | 수수료율합계 | 수수료율평균
-- 4 | 3 | 0.20 | 0.0667

-- -----------------------------------------------------------------------------

-- 교안 08쪽 | COUNT의 세 가지 형태
-- [핵심 실습 01] COUNT 세 가지 형태
-- 수업 진행: 교안 08쪽
-- 교안 설명: 7~9쪽
-- 문제: employees에서 전체 직원 수, 부서가 배정된 직원 수, 배정된 서로 다른 부서의 수를 한 행으로 조회하시오.

-- 모범답안

SELECT COUNT(*) AS 전체직원,
       COUNT(department_id) AS 부서배정,
       COUNT(DISTINCT department_id) AS 부서종류
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체직원 | 부서배정 | 부서종류
-- 69 | 67 | 8

-- -----------------------------------------------------------------------------

-- [예제 04] COUNT(*)와 COUNT(commission_pct) | 함께 채우기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 7~8쪽
-- 문제: 전체 직원 중 수수료율이 등록된 직원 수를 COUNT 두 방식으로 비교한다.

-- 빈칸 정답(위에서부터): commission_pct

SELECT COUNT(*) AS 전체직원,
       COUNT(commission_pct) AS 수수료등록직원,
       COUNT(*) - COUNT(commission_pct) AS 미등록직원
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체직원 | 수수료등록직원 | 미등록직원
-- 69 | 8 | 61

-- -----------------------------------------------------------------------------

-- 교안 09쪽 | 고유값 개수
-- [예제 05] COUNT(DISTINCT) 직무 종류 | 함께 채우기
-- 수업 진행: 교안 09쪽
-- 교안 설명: 8~9쪽
-- 문제: 직원 수와 서로 다른 직무(job_id)의 종류 수를 비교한다.

-- 빈칸 정답(위에서부터): DISTINCT

SELECT COUNT(*) AS 직원수,
       COUNT(DISTINCT job_id) AS 직무종류수
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 직원수 | 직무종류수
-- 69 | 11

-- -----------------------------------------------------------------------------

-- 교안 10쪽 | 합계·평균·최솟값·최댓값
-- [핵심 실습 02] SUM·AVG·MIN·MAX로 월급여 요약
-- 수업 진행: 교안 10쪽
-- 교안 설명: 7, 10쪽
-- 문제: employees에서 직원 전체의 월급여 합계, 평균, 최저, 최고를 한 행으로 조회하시오. 평균은 소수 둘째 자리까지 반올림하시오.

-- 모범답안

SELECT SUM(salary) AS 월급여합계,
       ROUND(AVG(salary), 2) AS 평균월급여,
       MIN(salary) AS 최저월급여,
       MAX(salary) AS 최고월급여
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 월급여합계 | 평균월급여 | 최저월급여 | 최고월급여
-- 352600000 | 5110144.93 | 2200000 | 13300000

-- -----------------------------------------------------------------------------

-- [예제 06] AVG: 월급여 평균 | 선택 참고
-- 수업 진행: 교안 10쪽
-- 교안 설명: 7, 10쪽
-- 문제: 전체 직원의 평균 월급여를 소수점 두 자리까지 구한다.

-- 빈칸 정답(위에서부터): AVG

SELECT ROUND(AVG(salary), 2) AS 평균월급여
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 평균월급여
-- 5110144.93

-- -----------------------------------------------------------------------------

-- [예제 07] MIN·MAX는 날짜에도 적용 가능 | 선택 참고
-- 수업 진행: 교안 10쪽
-- 교안 설명: 7, 10쪽
-- 문제: 최저·최고 월급여와 가장 빠른·최근 입사일을 동시에 조회한다.

-- 빈칸 정답(위에서부터): MIN / MAX

SELECT MIN(salary) AS 최저월급여,
       MAX(salary) AS 최고월급여,
       MIN(hire_date) AS 가장빠른입사일,
       MAX(hire_date) AS 가장최근입사일
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 최저월급여 | 최고월급여 | 가장빠른입사일 | 가장최근입사일
-- 2200000 | 13300000 | 2014-03-02 | 2026-10-06

-- -----------------------------------------------------------------------------

-- [예제 08] ROUND와 DOUBLE PRECISION 오류 | 선택 참고
-- 수업 진행: 교안 10쪽
-- 교안 설명: 10, 31쪽
-- 문제: AVG(salary::DOUBLE PRECISION)를 자릿수 지정 ROUND에 넣었을 때의 오류를 확인하고 ::NUMERIC으로 고친다.
-- 오류 예시는 주석으로 보관한다.

-- 빈칸 정답(위에서부터): NUMERIC

SELECT ROUND(AVG(salary::DOUBLE PRECISION)::NUMERIC, 2) AS 평균급여
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 평균급여
-- 5110144.93

-- AVG의 입력이 DOUBLE PRECISION이면 자릿수를 받는 ROUND에 쓰기 전에 NUMERIC으로 변환합니다.

-- -----------------------------------------------------------------------------

-- 교안 11쪽 | 대상 행 0개와 NULL
-- [예제 09] 대상 행 0개일 때 집계 반환 | 함께 채우기
-- 수업 진행: 교안 11쪽
-- 교안 설명: 11, 31쪽
-- 문제: 존재하지 않는 직무 NO_JOB을 검색해 COUNT/SUM/AVG/MIN/MAX 반환값을 비교한다.

-- 빈칸 정답(위에서부터): SUM

SELECT COUNT(*) AS 직원수,
       SUM(salary) AS 급여합계,
       AVG(salary) AS 평균급여,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees
WHERE job_id = 'NO_JOB';

-- 예상 실행 결과 | 총 1행
-- 직원수 | 급여합계 | 평균급여 | 최저급여 | 최고급여
-- 0 | NULL | NULL | NULL | NULL

-- -----------------------------------------------------------------------------

-- [예제 10] COALESCE로 NULL 합계 0 표시 | 함께 채우기
-- 수업 진행: 교안 11쪽
-- 교안 설명: 11, 31쪽
-- 문제: 대상 행이 0개인 직원 급여 합계가 NULL 대신 0으로 보이도록 수정한다.

-- 빈칸 정답(위에서부터): COALESCE

SELECT COALESCE(SUM(salary), 0) AS 급여합계_0
FROM public.employees
WHERE job_id = 'NO_JOB';

-- 예상 실행 결과 | 총 1행
-- 급여합계_0
-- 0

-- -----------------------------------------------------------------------------

-- 교안 13쪽 | 부서별 그룹 집계
-- [핵심 실습 03] 부서별 인원과 NULL 그룹
-- 수업 진행: 교안 13쪽
-- 교안 설명: 13~15쪽
-- 문제: employees에서 부서번호별 직원 수를 조회하시오. 부서가 배정되지 않은 직원은 NULL 그룹으로 포함하고, 부서번호 오름차순으로 정렬하되 NULL을 마지막에 표시하시오.

-- 모범답안

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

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

-- [예제 11] 직원 수가 많은 부서 상위 3개 | 선택 참고
-- 수업 진행: 교안 13쪽
-- 교안 설명: 13~15쪽
-- 문제: 부서번호가 있는 직원만 그룹화하고, 직원 수 내림차순으로 상위 3개 부서를 조회한다.

-- 빈칸 정답(위에서부터): LIMIT

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 직원수 DESC, department_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- department_id | 직원수
-- 40 | 16
-- 50 | 11
-- 60 | 9

-- -----------------------------------------------------------------------------

-- 교안 14쪽 | GROUP BY로 묶기
-- [예제 12] 6명으로 GROUP BY 그룹 형성 | 함께 채우기
-- 수업 진행: 교안 14쪽
-- 교안 설명: 13~14쪽
-- 문제: 사번 101, 102, 104, 113, 123, 124만 조회해 부서 10/20/40의 묶음이 1/2/3명인지 확인한다.

-- 빈칸 정답(위에서부터): GROUP BY

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE employee_id IN (101, 102, 104, 113, 123, 124)
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | 직원수
-- 10 | 1
-- 20 | 2
-- 40 | 3

-- -----------------------------------------------------------------------------

-- 교안 15쪽 | 부서·직무·근무 상태별 그룹
-- [예제 13] 직무별 직원 수 | 선택 참고
-- 수업 진행: 교안 15쪽
-- 교안 설명: 15쪽
-- 문제: job_id별 직원 수를 조회하고 인원이 많은 순서로 정렬한다.

-- 빈칸 정답(위에서부터): GROUP BY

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

-- [핵심 실습 04] 근무 상태별 직원 수
-- 수업 진행: 교안 15쪽
-- 교안 설명: 15쪽
-- 문제: employees에서 근무 상태별 직원 수를 조회하시오. 직원 수가 많은 순서로 정렬하고, 수가 같으면 근무 상태 오름차순으로 정렬하시오.

-- 모범답안

SELECT employment_status, COUNT(*) AS 직원수
FROM public.employees
GROUP BY employment_status
ORDER BY 직원수 DESC, employment_status;

-- 예상 실행 결과 | 총 3행
-- employment_status | 직원수
-- 재직 | 65
-- 퇴사 | 2
-- 휴직 | 2

-- -----------------------------------------------------------------------------

-- [핵심 실습 05] 부서별 급여 합계
-- 수업 진행: 교안 15쪽
-- 교안 설명: 15, 20쪽
-- 문제: employees에서 부서가 배정된 직원만 포함해 부서별 월급여 합계를 구하시오. 합계가 높은 순서로 정렬하고, 같으면 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id, SUM(salary) AS 월급여합계
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 월급여합계 DESC, department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 월급여합계
-- 40 | 91900000
-- 50 | 59200000
-- 60 | 44000000
-- 10 | 36800000
-- 70 | 35700000
-- 30 | 29200000
-- 20 | 26100000
-- 80 | 25300000

-- -----------------------------------------------------------------------------

-- [예제 14] 부서별 평균 급여 | 선택 참고
-- 수업 진행: 교안 15쪽
-- 교안 설명: 15쪽
-- 문제: 부서별 평균 급여를 정수로 반올림하여 출력한다.

-- 빈칸 정답(위에서부터): AVG

SELECT department_id,
       ROUND(AVG(salary), 0) AS 평균월급여
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
ORDER BY 평균월급여 DESC;

-- 예상 실행 결과 | 총 8행
-- department_id | 평균월급여
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818
-- 70 | 5100000
-- 60 | 4888889
-- 30 | 4866667
-- 20 | 4350000
-- 80 | 4216667

-- -----------------------------------------------------------------------------

-- [예제 15] 직무별 급여 범위 | 선택 참고
-- 수업 진행: 교안 15쪽
-- 교안 설명: 10, 15쪽
-- 문제: 직무별 인원, 최저 급여, 최고 급여를 한 번에 분석한다.

-- 빈칸 정답(위에서부터): MIN / MAX

SELECT job_id,
       COUNT(*) AS 인원,
       MIN(salary) AS 최저급여,
       MAX(salary) AS 최고급여
FROM public.employees
GROUP BY job_id
ORDER BY job_id;

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_id | 인원 | 최저급여 | 최고급여
-- ADMIN | 5 | 3400000 | 4100000
-- CEO | 1 | 13300000 | 13300000
-- CS | 5 | 3100000 | 4000000
-- DATA | 9 | 4500000 | 6300000
-- DEV | 14 | 4800000 | 6800000
-- FIN | 4 | 3900000 | 4700000

-- -----------------------------------------------------------------------------

-- 교안 16쪽 | GROUP BY 규칙
-- [예제 16] 두 컬럼으로 그룹화 | 선택 참고
-- 수업 진행: 교안 16쪽
-- 교안 설명: 15~16쪽
-- 문제: 부서와 근무 상태 조합마다 직원 수를 구한다. 직원 수 총합이 67인지 확인한다.

-- 빈칸 정답(위에서부터): GROUP BY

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

-- 예상 실행 결과 1 | 총 12행 (처음 6행 표시)
-- department_id | employment_status | 직원수
-- 10 | 재직 | 6
-- 20 | 재직 | 6
-- 30 | 재직 | 5
-- 30 | 휴직 | 1
-- 40 | 재직 | 15
-- 40 | 퇴사 | 1

-- 예상 실행 결과 2 | 총 1행
-- 집계인원합계
-- 67

-- 모든 그룹의 직원 수를 더하면 집계 대상이 된 직원 수와 같습니다.

-- -----------------------------------------------------------------------------

-- [예제 17] GROUP BY 규칙 오류 고치기 | 함께 채우기
-- 수업 진행: 교안 16쪽
-- 교안 설명: 16쪽
-- 문제: 한 부서에 여러 이름이 존재하는데 first_name을 SELECT에 넣고 department_id만 그룹화하면 왜 오류인지 확인하고 올바른
-- SQL을 실행한다.

-- 빈칸 정답(위에서부터): department_id

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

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

-- 부서번호별로 한 행을 만들면 한 부서에 속한 여러 직원 중 어느 이름을 보여 줄지 결정할 수 없습니다.

-- -----------------------------------------------------------------------------

-- 교안 17쪽 | 작성 순서와 처리 순서
-- [예제 18] GROUP BY 뒤의 집계 결과 행 수 | 선택 참고
-- 수업 진행: 교안 17쪽
-- 교안 설명: 15~18쪽
-- 문제: 전체 직원 69행에서 직무별 그룹 결과는 몇 행인지 확인한다. 개수만 별도 GROUP BY 쿼리로 확인한다.

-- 빈칸 정답(위에서부터): GROUP BY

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

-- 예상 실행 결과 1 | 총 11행 (처음 6행 표시)
-- job_id | 인원
-- ADMIN | 5
-- CEO | 1
-- CS | 5
-- DATA | 9
-- DEV | 14
-- FIN | 4

-- 예상 실행 결과 2 | 총 1행
-- 직무그룹수
-- 11

-- 두 번째 쿼리는 첫 번째처럼 직무별로 묶은 결과의 행 수를 다시 셉니다.

-- -----------------------------------------------------------------------------

-- 교안 18쪽 | 집계 전후의 조건
-- [핵심 실습 06] WHERE→GROUP BY→HAVING 순서
-- 수업 진행: 교안 18쪽
-- 교안 설명: 17~18, 21쪽
-- 문제: employees에서 재직('재직') 중이고 부서가 배정된 직원만 대상으로 부서별 재직 인원을 집계하시오. 재직 인원이 8명 이상인 부서만 부서번호 오름차순으로 조회하시오.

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

-- 교안 20쪽 | HAVING으로 그룹 선택
-- [예제 19] HAVING COUNT 기준 | 함께 채우기
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20~22쪽
-- 문제: 전체 직원 기준으로 인원이 10명 이상인 부서만 조회한다.

-- 빈칸 정답(위에서부터): HAVING

SELECT department_id, COUNT(*) AS 인원
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 10
ORDER BY 인원 DESC;

-- 예상 실행 결과 | 총 2행
-- department_id | 인원
-- 40 | 16
-- 50 | 11

-- -----------------------------------------------------------------------------

-- [핵심 실습 07] HAVING SUM 기준
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20~22쪽
-- 문제: employees에서 부서 미배정 직원을 제외하고, 부서별 월급여 합계가 5천만 원 이상인 부서를 조회하시오. 합계 내림차순, 동점은 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id, SUM(salary) AS 급여합계
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING SUM(salary) >= 50000000
ORDER BY 급여합계 DESC, department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | 급여합계
-- 40 | 91900000
-- 50 | 59200000

-- -----------------------------------------------------------------------------

-- [예제 20] 직무별 평균 급여 HAVING | 선택 참고
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20~22쪽
-- 문제: 직원 수가 2명 이상인 직무 중 평균 월급여가 500만원 이상인 직무를 구한다.

-- 빈칸 정답(위에서부터): AVG

SELECT job_id, COUNT(*) AS 인원,
       ROUND(AVG(salary), 0) AS 평균급여
FROM public.employees
GROUP BY job_id
HAVING COUNT(*) >= 2 AND AVG(salary) >= 5000000
ORDER BY 평균급여 DESC;

-- 예상 실행 결과 | 총 3행
-- job_id | 인원 | 평균급여
-- MANAGER | 8 | 7900000
-- DEV | 14 | 5892857
-- DATA | 9 | 5355556

-- -----------------------------------------------------------------------------

-- 교안 22쪽 | 집계 조건 오류 고치기
-- [예제 21] WHERE에 집계 함수를 쓰면 오류 | 선택 참고
-- 수업 진행: 교안 22쪽
-- 교안 설명: 21~22쪽
-- 문제: WHERE COUNT(*) 오류를 확인하고 HAVING COUNT(*) >= 5로 수정해 조회한다.

-- 빈칸 정답(위에서부터): HAVING

SELECT department_id, COUNT(*) AS 직원수
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | 직원수
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 80 | 6

-- WHERE는 집계 전의 직원 행을 거르고, HAVING은 직원 수가 집계된 그룹을 거릅니다.

-- -----------------------------------------------------------------------------

-- 교안 24쪽 | CASE WHEN 조건부 집계
-- [예제 22] CASE WHEN 방식의 조건부 COUNT | 함께 채우기
-- 수업 진행: 교안 24쪽
-- 교안 설명: 24, 28쪽
-- 문제: 하나의 쿼리로 재직/휴직/퇴사 인원을 CASE WHEN과 COUNT로 나란히 집계한다.

-- 빈칸 정답(위에서부터): CASE WHEN

SELECT
  COUNT(CASE WHEN employment_status = '재직' THEN 1 END) AS 재직,
  COUNT(CASE WHEN employment_status = '휴직' THEN 1 END) AS 휴직,
  COUNT(CASE WHEN employment_status = '퇴사' THEN 1 END) AS 퇴사
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 재직 | 휴직 | 퇴사
-- 65 | 2 | 2

-- -----------------------------------------------------------------------------

-- 교안 25쪽 | FILTER 문법
-- [핵심 실습 08] FILTER 기본 문법
-- 수업 진행: 교안 25쪽
-- 교안 설명: 25~26쪽
-- 문제: employees에서 전체·재직·휴직·퇴사 인원을 한 행으로 조회하시오. 상태별 인원은 COUNT(*) FILTER를 사용하시오.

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

-- [예제 23] FILTER와 일반 WHERE 차이 | 함께 채우기
-- 수업 진행: 교안 25쪽
-- 교안 설명: 25~27쪽
-- 문제: 전체직원/재직자 수를 한 쿼리에서 구한 후, 일반 WHERE를 쓴 쿼리의 COUNT(*)와 결과를 비교한다.

-- 빈칸 정답(위에서부터): FILTER / WHERE

SELECT COUNT(*) AS 전체인원,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직인원
FROM public.employees;

SELECT COUNT(*) AS 필터링후행수
FROM public.employees
WHERE employment_status = '재직';

-- 예상 실행 결과 1 | 총 1행
-- 전체인원 | 재직인원
-- 69 | 65

-- 예상 실행 결과 2 | 총 1행
-- 필터링후행수
-- 65

-- -----------------------------------------------------------------------------

-- 교안 26쪽 | 조건부 집계 응용
-- [예제 24] 비율 공식: NUMERIC과 NULLIF | 선택 참고
-- 수업 진행: 교안 26쪽
-- 교안 설명: 26, 31~32쪽
-- 문제: 재직 직원 수 / 전체 직원 수 × 100을 안전하게 계산하고 둘째 자리까지 반올림한다.

-- 빈칸 정답(위에서부터): NULLIF

SELECT ROUND(
           COUNT(*) FILTER (WHERE employment_status = '재직')::NUMERIC
           / NULLIF(COUNT(*), 0) * 100, 2
       ) AS 재직률_pct
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 재직률_pct
-- 94.20

-- -----------------------------------------------------------------------------

-- [예제 25] 여러 부서 조건부 집계 | 선택 참고
-- 수업 진행: 교안 26쪽
-- 교안 설명: 26~27쪽
-- 문제: 개발팀(40), 데이터분석팀(50), 영업팀(60)의 전체 인원을 한 행에서 비교한다.

-- 빈칸 정답(위에서부터): FILTER

SELECT COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE department_id = 40) AS 개발,
       COUNT(*) FILTER (WHERE department_id = 50) AS 분석,
       COUNT(*) FILTER (WHERE department_id = 60) AS 영업
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 전체 | 개발 | 분석 | 영업
-- 69 | 16 | 11 | 9

-- -----------------------------------------------------------------------------

-- 교안 28쪽 | CASE WHEN과 FILTER 비교
-- [예제 26] CASE WHEN과 FILTER 결과 검증 | 선택 참고
-- 수업 진행: 교안 28쪽
-- 교안 설명: 24~29쪽
-- 문제: 두 방식으로 재직 인원을 계산해 같은 값이 나오는지 검사한다.

-- 빈칸 정답(위에서부터): FILTER

SELECT COUNT(CASE WHEN employment_status = '재직' THEN 1 END) AS CASE방식,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS FILTER방식,
       COUNT(CASE WHEN employment_status = '재직' THEN 1 END)
       = COUNT(*) FILTER (WHERE employment_status = '재직') AS 결과일치
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- case방식 | filter방식 | 결과일치
-- 65 | 65 | t

-- -----------------------------------------------------------------------------

-- 교안 29쪽 | 부서별 조건부 집계
-- [예제 27] 조건부 합계 | 선택 참고
-- 수업 진행: 교안 29쪽
-- 교안 설명: 25~29쪽
-- 문제: 재직 직원 급여 합계와 휴직 직원 급여 합계를 각각 FILTER로 구한다.

-- 빈칸 정답(위에서부터): SUM

SELECT SUM(salary) FILTER (WHERE employment_status = '재직') AS 재직급여합계,
       SUM(salary) FILTER (WHERE employment_status = '휴직') AS 휴직급여합계,
       SUM(salary) AS 전체급여합계
FROM public.employees;

-- 예상 실행 결과 | 총 1행
-- 재직급여합계 | 휴직급여합계 | 전체급여합계
-- 333100000 | 9100000 | 352600000

-- -----------------------------------------------------------------------------

-- [핵심 실습 09] 부서별 재직·휴직·퇴사
-- 수업 진행: 교안 29쪽
-- 교안 설명: 29쪽
-- 문제: employees에서 부서가 배정된 직원만 포함해 부서별 전체·재직·휴직·퇴사 인원을 구하시오. 상태별 집계에는 FILTER를 사용하고 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id,
       COUNT(*) AS 전체,
       COUNT(*) FILTER (WHERE employment_status = '재직') AS 재직,
       COUNT(*) FILTER (WHERE employment_status = '휴직') AS 휴직,
       COUNT(*) FILTER (WHERE employment_status = '퇴사') AS 퇴사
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

-- [핵심 실습 10] 부서별 재직률과 분모 보호
-- 수업 진행: 교안 29쪽
-- 교안 설명: 26, 29, 31~32쪽
-- 문제: employees에서 부서가 배정된 직원만 포함해 부서별 전체 인원, 재직 인원, 재직률(%)을 구하시오.
-- 재직률은 소수 첫째 자리까지 반올림하고 정수 나눗셈과 0으로 나누기를 방지하시오. 부서번호 오름차순으로 정렬하시오.

-- 모범답안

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

-- 예상 실행 결과 | 총 8행
-- department_id | 전체 | 재직 | 재직률_pct
-- 10 | 6 | 6 | 100.0
-- 20 | 6 | 6 | 100.0
-- 30 | 6 | 5 | 83.3
-- 40 | 16 | 15 | 93.8
-- 50 | 11 | 10 | 90.9
-- 60 | 9 | 9 | 100.0
-- 70 | 7 | 6 | 85.7
-- 80 | 6 | 6 | 100.0

-- -----------------------------------------------------------------------------

-- [예제 28] 프로젝트 상태별 그룹 집계 응용 | 선택 참고
-- 수업 진행: 교안 29쪽
-- 교안 설명: 15, 25~29쪽
-- 문제: 기존 hd.projects에서 상태별 프로젝트 수와 고예산(5억 원 이상) 프로젝트 수를 집계한다. JOIN은 사용하지 않는다.

-- 빈칸 정답(위에서부터): FILTER

SELECT project_status,
       COUNT(*) AS 프로젝트수,
       COUNT(*) FILTER (WHERE budget >= 500000000) AS 고예산프로젝트수,
       SUM(budget) AS 총예산
FROM public.projects
GROUP BY project_status
ORDER BY project_status;

-- 예상 실행 결과 | 총 3행
-- project_status | 프로젝트수 | 고예산프로젝트수 | 총예산
-- 계획 | 2 | 0 | 355000000
-- 완료 | 5 | 2 | 2030000000
-- 진행 | 8 | 1 | 2990000000

-- -----------------------------------------------------------------------------

-- 교안 30쪽 | 집계와 별칭
-- [예제 29] 그룹화 기준 vs 출력 별칭 | 선택 참고
-- 수업 진행: 교안 30쪽
-- 교안 설명: 30~32쪽
-- 문제: GROUP BY에 사용할 별칭 dept와 집계 결과 별칭 cnt를 생성하고 정렬에 사용한다.

-- 빈칸 정답(위에서부터): dept

SELECT department_id AS dept,
       COUNT(*) AS cnt
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY dept
ORDER BY cnt DESC, dept;

-- 예상 실행 결과 | 총 8행
-- dept | cnt
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6

-- -----------------------------------------------------------------------------

-- [예제 30] 집계 별칭: ORDER BY는 가능, HAVING은 불가 | 선택 참고
-- 수업 진행: 교안 30쪽
-- 교안 설명: 30~32쪽
-- 문제: GROUP BY 집계에 새로운 별칭 cnt를 사용해 ORDER BY를 실행한다. HAVING에서 cnt를 사용하는 오류 쿼리는 주석으로만
-- 보관한다.

-- 빈칸 정답(위에서부터): cnt

SELECT department_id, COUNT(*) AS cnt
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 5
ORDER BY cnt DESC, department_id;

-- 예상 실행 결과 | 총 8행
-- department_id | cnt
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6

-- ORDER BY에서는 출력 별칭 cnt로 정렬할 수 있습니다. HAVING에서는 COUNT(*)로 조건을 씁니다.

-- -----------------------------------------------------------------------------

-- [예제 31] 별칭과 원본 컬럼 이름 충돌 방지 | 선택 참고
-- 수업 진행: 교안 30쪽
-- 교안 설명: 30~32쪽
-- 문제: GROUP BY/ORDER BY에서 기존 컬럼명과 다른 별칭을 사용해 부서별 직원 수를 정렬한다.

-- 빈칸 정답(위에서부터): dept

SELECT department_id AS dept,
       COUNT(*) AS employee_count
FROM public.employees
WHERE department_id IS NOT NULL
GROUP BY dept
ORDER BY employee_count DESC, dept;

-- 예상 실행 결과 | 총 8행
-- dept | employee_count
-- 40 | 16
-- 50 | 11
-- 60 | 9
-- 70 | 7
-- 10 | 6
-- 20 | 6
-- 30 | 6
-- 80 | 6

-- 입력 열 이름과 같은 별칭을 피하면 GROUP BY에서 어떤 열을 가리키는지 쉽게 확인할 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 31쪽 | NULLIF와 0 나누기
-- [예제 32] NULLIF로 0 나누기 방지 | 함께 채우기
-- 수업 진행: 교안 31쪽
-- 교안 설명: 31~32쪽
-- 문제: 값이 0인 분모를 NULL로 바꾸면 나눗셈 오류 대신 NULL 결과를 얻는지 확인한다.

-- 빈칸 정답(위에서부터): NULLIF

SELECT NULLIF(0, 0) AS 분모0처리,
       10::NUMERIC / NULLIF(0, 0) AS 안전한계산,
       10::NUMERIC / NULLIF(2, 0) AS 정상계산;

-- 예상 실행 결과 | 총 1행
-- 분모0처리 | 안전한계산 | 정상계산
-- NULL | NULL | 5.0000000000000000
