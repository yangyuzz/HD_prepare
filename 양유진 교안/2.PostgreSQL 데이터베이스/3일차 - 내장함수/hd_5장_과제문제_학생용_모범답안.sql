-- PostgreSQL 5장 내장 함수 기초 | 과제문제 학생용 모범답안 | 13문항
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결하세요.
-- 먼저 문제를 푼 뒤 DBeaver에서 같은 번호의 SQL에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 샘플 결과와 행 수, 열의 값, 정렬을 비교하세요. 큰따옴표는 문자열 범위와 공백을 보여 주는 표시입니다.
-- SQL 없이 설명이 있는 문항은 답의 핵심을 비교하세요.

-- [과제 01] 직원 이메일 도메인과 직원명 정리
SELECT employee_id,
       CONCAT(last_name, first_name) AS 전체이름,
       LOWER(email) AS 소문자이메일,
       LEFT(email, 11) AS 이메일앞11글자
FROM employees
ORDER BY employee_id
LIMIT 10;
-- 샘플 결과  10행 중 처음 2행
--   employee_id | 전체이름 | 소문자이메일 | 이메일앞11글자
--   100 | "박민수" | "employee100@hd-example.com" | "employee100"
--   101 | "임서연" | "employee101@hd-example.com" | "employee101"

-- [과제 02] 이름과 연락처를 NULL 안전하게 연결
SELECT employee_id,
       CONCAT(last_name, first_name) AS 성명,
       CONCAT(last_name, first_name) || ' / ' || COALESCE(phone_number, '미등록') AS 표시문자열
FROM employees
ORDER BY employee_id
LIMIT 12;
-- 샘플 결과  12행 중 3행 예시
--   employee_id | 성명 | 표시문자열
--   100 | "박민수" | "박민수 / 010-3400-5300"
--   101 | "임서연" | "임서연 / 010-3413-5343"
--   108 | "권준호" | "권준호 / 미등록"
-- COALESCE로 NULL 연락처를 미등록으로 바꾼 뒤 이름과 연결합니다.

-- [과제 03] 급여 단위 변환·보고서 숫자 표기
SELECT employee_id, salary,
       salary::NUMERIC / 10000 AS 급여만원,
       TO_CHAR(salary,'FM999,999,999') AS 급여표시
FROM employees
WHERE employee_id BETWEEN 100 AND 105
ORDER BY employee_id;
-- 샘플 결과  6행 중 처음 2행
--   employee_id | salary | 급여만원 | 급여표시
--   100 | 13300000 | 1330 | "13,300,000"
--   101 | 8200000 | 820 | "8,200,000"
-- 만원 단위는 NUMERIC 나눗셈으로 계산하고, 급여표시는 TO_CHAR로 만듭니다.

-- [과제 04] 급여 금액 반올림과 기준값 비교
SELECT employee_id, salary,
       ROUND(salary::NUMERIC / 10000, 1) AS 급여만원_소수1자리,
       GREATEST(salary, 5000000) AS 기준급여
FROM employees WHERE employee_id BETWEEN 123 AND 130
ORDER BY employee_id;
-- 샘플 결과  8행 중 3행 예시
--   employee_id | salary | 급여만원_소수1자리 | 기준급여
--   123 | 5900000 | 590.0 | 5900000
--   124 | 6800000 | 680.0 | 6800000
--   125 | 4800000 | 480.0 | 5000000
-- 만원 단위 급여는 소수 첫째 자리까지 표시합니다. GREATEST는 기준급여가 500만 원 이상이 되게 합니다.

-- [과제 05] 여러 행 최대 급여와 행 내 비교 차이
-- 조회 1
SELECT MIN(salary) AS 최저급여, MAX(salary) AS 최고급여
FROM employees;
-- 샘플 결과  1행
--   최저급여 | 최고급여
--   2200000 | 13300000

-- 조회 2
SELECT employee_id, salary, LEAST(salary,6000000) AS 제한급여
FROM employees
ORDER BY employee_id;
-- 샘플 결과  69행 중 3행 예시
--   employee_id | salary | 제한급여
--   100 | 13300000 | 6000000
--   101 | 8200000 | 6000000
--   109 | 3900000 | 3900000
-- 첫 번째 쿼리는 요약 1행, 두 번째 쿼리는 직원 한 명당 1행입니다.

-- [과제 06] 입사월별 인원 집계
SELECT DATE_TRUNC('month',hire_date)::DATE AS 입사월,
       COUNT(*) AS 입사인원
FROM employees
GROUP BY DATE_TRUNC('month',hire_date)::DATE
ORDER BY 입사월;
-- 샘플 결과  34행 중 처음 2행
--   입사월 | 입사인원
--   "2014-03-01" | 1
--   "2015-03-01" | 1
-- 월 번호만으로 묶으면 서로 다른 연도의 같은 달이 합쳐집니다. 날짜형 월초를 그룹 기준으로 씁니다.

-- [과제 07] 연도별·분기별 입사자 수
SELECT EXTRACT(YEAR FROM hire_date) AS 입사연도,
       EXTRACT(QUARTER FROM hire_date) AS 입사분기,
       COUNT(*) AS 입사인원
FROM employees
GROUP BY EXTRACT(YEAR FROM hire_date), EXTRACT(QUARTER FROM hire_date)
ORDER BY 입사연도, 입사분기;
-- 샘플 결과  27행 중 처음 2행
--   입사연도 | 입사분기 | 입사인원
--   2014 | 1 | 1
--   2015 | 1 | 1
-- 같은 분기라도 연도가 다르면 별도 행입니다.

-- [과제 08] 근무기간과 입사 1주년 날짜
SELECT employee_id, hire_date,
       (hire_date + INTERVAL '1 year')::DATE AS 입사일주년,
       CURRENT_DATE - hire_date AS 근무일수,
       AGE(CURRENT_DATE, hire_date) AS 근무기간
FROM employees
WHERE employee_id BETWEEN 100 AND 108
ORDER BY employee_id;
-- 샘플 결과  9행 중 처음 2행 · 고정값 열만 표시
--   employee_id | hire_date | 입사일주년
--   100 | "2014-03-02" | "2015-03-02"
--   101 | "2015-03-11" | "2016-03-11"
-- 근무일수와 근무기간은 실행 날짜에 따라 달라집니다.

-- [과제 09] 급여 구간과 재직 상태 동시 분류
SELECT employee_id, salary, employment_status,
       CASE
           WHEN salary < 3000000 THEN '초급'
           WHEN salary < 5000000 THEN '일반'
           WHEN salary < 7000000 THEN '고급'
           ELSE '관리급'
       END AS 급여구간,
       CASE employment_status
           WHEN '재직' THEN '정상 근무'
           WHEN '휴직' THEN '휴직 중'
           WHEN '퇴사' THEN '퇴사자'
           ELSE '확인 필요'
       END AS 상태설명
FROM employees
WHERE employee_id BETWEEN 120 AND 128
ORDER BY employee_id;
-- 샘플 결과  9행 중 3행 예시
--   employee_id | salary | employment_status | 급여구간 | 상태설명
--   120 | 3900000 | "휴직" | "일반" | "휴직 중"
--   121 | 4100000 | "재직" | "일반" | "정상 근무"
--   122 | 4100000 | "재직" | "일반" | "정상 근무"
-- 첫 CASE는 급여 조건, 둘째 CASE는 재직 상태 값에 따라 문구를 고릅니다.

-- [과제 10] NULLIF와 COALESCE를 결합한 상태 표시
SELECT employee_id, employment_status,
       COALESCE(NULLIF(employment_status, '재직'), '정상 재직') AS 상태표시
FROM employees
ORDER BY employee_id;
-- 샘플 결과  69행 중 3행 예시
--   employee_id | employment_status | 상태표시
--   100 | "재직" | "정상 재직"
--   101 | "재직" | "정상 재직"
--   131 | "퇴사" | "퇴사"
-- 재직은 정상 재직으로 표시됩니다. 휴직과 퇴사는 원래 상태로 표시됩니다.

-- [과제 11] NULLIF 안전 나눗셈과 NUMERIC
SELECT COUNT(*) AS 전체직원,
       SUM(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END) AS 재직직원,
       ROUND(SUM(CASE WHEN employment_status = '재직' THEN 1 ELSE 0 END)::NUMERIC
             / NULLIF(COUNT(*), 0), 4) AS 재직비율
FROM employees;
-- 샘플 결과  1행
--   전체직원 | 재직직원 | 재직비율
--   69 | 65 | 0.9420
-- 분자를 NUMERIC으로 바꾸고 전체 직원 수가 0이면 NULLIF로 나눗셈 오류를 막습니다.
-- 0.9420은 비율이며 백분율로 표시하면 94.20%입니다.

-- [과제 12] 보고서용 날짜와 숫자, 문자형 출력
SELECT employee_id, CONCAT(last_name, first_name) AS 직원명,
       TO_CHAR(hire_date, 'YYYY년 MM월 DD일') AS 입사일표시,
       TO_CHAR(salary, 'FM999,999,999') AS 급여표시
FROM employees WHERE employee_id BETWEEN 101 AND 108
ORDER BY employee_id;
-- 샘플 결과  8행 중 처음 2행
--   employee_id | 직원명 | 입사일표시 | 급여표시
--   101 | "임서연" | "2015년 03월 11일" | "8,200,000"
--   102 | "안지훈" | "2015년 04월 12일" | "8,000,000"
-- 저장된 날짜와 금액의 형식은 유지되고 조회 결과에 표시용 문자열이 만들어집니다.

-- [과제 13] 문자 날짜 처리와 날짜 범위 비교
-- 조회 1
SELECT TO_DATE('15/03/2025', 'DD/MM/YYYY') AS 텍스트변환,
       '2025-03-15'::DATE AS 표준형변환;
-- 샘플 결과  1행
--   텍스트변환 | 표준형변환
--   "2025-03-15" | "2025-03-15"

-- 조회 2
SELECT employee_id, hire_date
FROM employees
WHERE hire_date >= DATE '2025-01-01'
  AND hire_date < DATE '2026-01-01'
ORDER BY hire_date, employee_id;
-- 샘플 결과  2행
--   employee_id | hire_date
--   113 | "2025-04-06"
--   116 | "2025-04-12"
-- 2025년 입사자는 2025-01-01 이상, 2026-01-01 미만으로 필터링합니다.
