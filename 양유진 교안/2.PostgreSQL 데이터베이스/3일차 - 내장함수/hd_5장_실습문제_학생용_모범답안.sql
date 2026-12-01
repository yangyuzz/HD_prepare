-- PostgreSQL 5장 내장 함수 기초 | 실습문제 학생용 모범답안 | 39문항
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결하세요.
-- 먼저 문제를 푼 뒤 DBeaver에서 같은 번호의 SQL에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 샘플 결과와 행 수, 열의 값, 정렬을 비교하세요. 큰따옴표는 문자열 범위와 공백을 보여 주는 표시입니다.
-- SQL 없이 설명이 있는 문항은 답의 핵심을 비교하세요.

-- [실습 01] 대소문자 변환 · UPPER·LOWER·INITCAP
-- 조회 1
SELECT UPPER('hello world') AS 대문자,
       LOWER('HELLO WORLD') AS 소문자,
       INITCAP('hello world') AS 첫글자대문자;
-- 샘플 결과  1행
--   대문자 | 소문자 | 첫글자대문자
--   "HELLO WORLD" | "hello world" | "Hello World"

-- 조회 2
SELECT employee_id, email, UPPER(email) AS 대문자이메일
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 샘플 결과  5행 중 처음 2행
--   employee_id | email | 대문자이메일
--   100 | "employee100@hd-example.com" | "EMPLOYEE100@HD-EXAMPLE.COM"
--   101 | "employee101@hd-example.com" | "EMPLOYEE101@HD-EXAMPLE.COM"

-- [실습 02] 문자열 길이와 공백 제거
SELECT LENGTH('  M14860  ') AS 공백포함길이,
       TRIM('  M14860  ') AS 양쪽제거,
       LTRIM('  M14860  ') AS 왼쪽제거,
       RTRIM('  M14860  ') AS 오른쪽제거,
       LENGTH(TRIM('  M14860  ')) AS 양쪽제거후길이;
-- 샘플 결과  1행
--   공백포함길이 | 양쪽제거 | 왼쪽제거 | 오른쪽제거 | 양쪽제거후길이
--   10 | "M14860" | "M14860  " | "  M14860" | 6
-- 결과값의 큰따옴표 사이에서 남아 있는 공백의 위치를 확인하세요.

-- [실습 03] TRIM과 LENGTH
SELECT TRIM('  M14860  ') AS 정리된문자열,
       LENGTH(TRIM('  M14860  ')) AS 정리후길이;
-- 샘플 결과  1행
--   정리된문자열 | 정리후길이
--   "M14860" | 6
-- 두 빈칸 모두 TRIM입니다. 안쪽 TRIM이 처리된 후 LENGTH가 문자 수를 셉니다.

-- [실습 04] 문자 위치와 자르기 · SUBSTRING·LEFT·RIGHT
-- 조회 1
SELECT SUBSTRING('M14860', 1, 1) AS 첫글자,
       SUBSTRING('M14860', 2) AS 두번째부터,
       SUBSTRING('M14860', 2, 3) AS 가운데세글자,
       LEFT('M14860', 3) AS 왼쪽세글자,
       RIGHT('M14860', 3) AS 오른쪽세글자;
-- 샘플 결과  1행
--   첫글자 | 두번째부터 | 가운데세글자 | 왼쪽세글자 | 오른쪽세글자
--   "M" | "14860" | "148" | "M14" | "860"

-- 조회 2
SELECT employee_id, LEFT(email, 11) AS 이메일앞부분
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 샘플 결과  5행 중 처음 2행
--   employee_id | 이메일앞부분
--   100 | "employee100"
--   101 | "employee101"
-- SUBSTRING의 문자 위치는 1부터 셉니다.

-- [실습 05] REPLACE · 문자 치환
-- 조회 1
SELECT REPLACE('M14860', 'M', '설비-') AS 바뀐코드;
-- 샘플 결과  1행
--   바뀐코드
--   "설비-14860"

-- 조회 2
SELECT employee_id, email,
       REPLACE(email, '@hd-example.com', '@company.test') AS 변경예시
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 샘플 결과  5행 중 처음 2행
--   employee_id | email | 변경예시
--   100 | "employee100@hd-example.com" | "employee100@company.test"
--   101 | "employee101@hd-example.com" | "employee101@company.test"

-- [실습 06] 문자열 연결 · CONCAT·
-- 조회 1
SELECT CONCAT('설비-', 'M14860') AS 함수연결,
       '설비-' || 'M14860' AS 연산자연결,
       CONCAT_WS('-', '설비', 'M14860', 'H') AS 구분자연결;
-- 샘플 결과  1행
--   함수연결 | 연산자연결 | 구분자연결
--   "설비-M14860" | "설비-M14860" | "설비-M14860-H"

-- 조회 2
SELECT employee_id, CONCAT(last_name, first_name) AS 직원명,
       CONCAT_WS(' / ', last_name || first_name, job_id) AS 직원과직무
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 샘플 결과  5행 중 처음 2행
--   employee_id | 직원명 | 직원과직무
--   100 | "박민수" | "박민수 / CEO"
--   101 | "임서연" | "임서연 / MANAGER"
-- CONCAT_WS의 첫 번째 인수는 값 사이에 넣을 구분자입니다.

-- [실습 07] CONCAT과
SELECT CONCAT('A', NULL, 'B') AS CONCAT결과,
       'A' || NULL || 'B' AS 파이프결과,
       'A' || COALESCE(NULL, '') || 'B' AS 안전한연결;
-- 샘플 결과  1행
--   concat결과 | 파이프결과 | 안전한연결
--   "AB" | NULL | "AB"
-- CONCAT은 NULL을 건너뜁니다. ||로 이어 붙일 때는 NULL을 빈 문자열로 먼저 바꿉니다.

-- [실습 08] 직원 연락처 문자열 만들기
SELECT employee_id,
       CONCAT(last_name, first_name) AS 직원명,
       CONCAT(last_name, first_name) || ' / ' || COALESCE(phone_number, '미등록') AS 연락처표시
FROM employees
ORDER BY employee_id
LIMIT 12;
-- 샘플 결과  12행 중 3행 예시
--   employee_id | 직원명 | 연락처표시
--   100 | "박민수" | "박민수 / 010-3400-5300"
--   101 | "임서연" | "임서연 / 010-3413-5343"
--   108 | "권준호" | "권준호 / 미등록"
-- 전화번호가 NULL이면 이름 옆에 미등록이 표시됩니다.

-- [실습 09] CAST와 : · 형변환 비교
-- 조회 1
SELECT CAST('2015-01-01' AS DATE) AS CAST날짜,
       '2015-01-01'::DATE AS 간단날짜;
-- 샘플 결과  1행
--   cast날짜 | 간단날짜
--   "2015-01-01" | "2015-01-01"

-- 조회 2
SELECT CAST(42 AS VARCHAR) AS CAST문자,
       42::VARCHAR AS 간단문자;
-- 샘플 결과  1행
--   cast문자 | 간단문자
--   "42" | "42"

-- 조회 3
SELECT CAST(3.7 AS INTEGER) AS CAST정수,
       3.7::INTEGER AS 간단정수;
-- 샘플 결과  1행
--   cast정수 | 간단정수
--   4 | 4
-- CAST(값 AS 타입)과 값::타입은 같은 값을 반환합니다.

-- [실습 10] INTEGER 형변환과 TRUNC 차이
SELECT 3.2::INTEGER AS 양수32,
       3.7::INTEGER AS 양수37,
       3.5::INTEGER AS 양수35,
       (-3.7)::INTEGER AS 음수37,
       TRUNC(3.7) AS 버림37;
-- 샘플 결과  1행
--   양수32 | 양수37 | 양수35 | 음수37 | 버림37
--   3 | 4 | 4 | -4 | 3
-- 정수형으로 바꾸면 반올림됩니다. 소수부를 버리려면 TRUNC를 씁니다.

-- [실습 11] 정수 나눗셈과 NUMERIC
SELECT 1 / 3 AS 정수나눗셈,
       1::NUMERIC / 3 AS 소수나눗셈,
       (1 / 3)::NUMERIC AS 이미손실된계산;
-- 샘플 결과  1행
--   정수나눗셈 | 소수나눗셈 | 이미손실된계산
--   0 | 약 0.3333 | 0
-- 빈칸은 NUMERIC입니다. 분자를 먼저 변환해야 소수부가 남습니다.

-- [실습 12] 날짜·숫자·문자 변환 활용
-- 조회 1
SELECT '2015-01-01'::DATE + INTERVAL '1 month' AS 한달뒤,
       42::TEXT || '번 설비' AS 문자연결;
-- 샘플 결과  1행
--   한달뒤 | 문자연결
--   "2015-02-01 00:00:00" | "42번 설비"

-- 조회 2
SELECT employee_id, salary::NUMERIC / 10000 AS 급여_만원
FROM employees
ORDER BY employee_id
LIMIT 5;
-- 샘플 결과  5행 중 처음 2행
--   employee_id | 급여_만원
--   100 | 1330
--   101 | 820

-- [실습 13] ROUND·CEIL·FLOOR·TRUNC
SELECT ROUND(3.7) AS 반올림,
       CEIL(3.2) AS 올림,
       FLOOR(3.9) AS 내림,
       TRUNC(3.9) AS 버림;
-- 샘플 결과  1행
--   반올림 | 올림 | 내림 | 버림
--   4 | 4 | 3 | 3
-- 빈칸 순서  ROUND, CEIL, FLOOR, TRUNC

-- [실습 14] 음수에서 FLOOR와 TRUNC 차이
SELECT FLOOR(3.9) AS FLOOR양수,
       TRUNC(3.9) AS TRUNC양수,
       FLOOR(-3.5) AS FLOOR음수,
       TRUNC(-3.5) AS TRUNC음수,
       CEIL(3.2) AS CEIL양수;
-- 샘플 결과  1행
--   floor양수 | trunc양수 | floor음수 | trunc음수 | ceil양수
--   3 | 3 | -4 | -3 | 4
-- FLOOR는 값 이하의 가장 큰 정수를, TRUNC는 소수부를 버린 값을 반환합니다.

-- [실습 15] ROUND 자릿수 양수·음수
SELECT ROUND(3.14159::NUMERIC, 2) AS 소수2자리,
       ROUND(3.14159::NUMERIC, 4) AS 소수4자리,
       ROUND(12345.678::NUMERIC, -2) AS 백단위반올림;
-- 샘플 결과  1행
--   소수2자리 | 소수4자리 | 백단위반올림
--   3.14 | 3.1416 | 12300
-- ROUND의 두 번째 인수가 -2이면 백 단위로 반올림합니다.

-- [실습 16] 한 행의 GREATEST·LEAST vs 여러 행의 MAX·MIN
-- 조회 1
SELECT employee_id, salary,
       GREATEST(salary, 5000000) AS 하한적용급여,
       LEAST(salary, 5000000) AS 상한적용급여
FROM employees
ORDER BY employee_id
LIMIT 7;
-- 샘플 결과  7행 중 처음 2행
--   employee_id | salary | 하한적용급여 | 상한적용급여
--   100 | 13300000 | 13300000 | 5000000
--   101 | 8200000 | 8200000 | 5000000

-- 조회 2
SELECT MAX(salary) AS 전체최고급여,
       MIN(salary) AS 전체최저급여
FROM employees;
-- 샘플 결과  1행
--   전체최고급여 | 전체최저급여
--   13300000 | 2200000
-- GREATEST로 최저 기준을 적용하고 LEAST로 최고 기준을 적용합니다.
-- MAX와 MIN은 전체 직원 행을 집계합니다.

-- [실습 17] ABS·MOD·POWER·SQRT
SELECT ABS(-42) AS 절댓값,
       MOD(10, 3) AS 나머지,
       POWER(2, 10) AS 거듭제곱,
       SQRT(16) AS 제곱근;
-- 샘플 결과  1행
--   절댓값 | 나머지 | 거듭제곱 | 제곱근
--   42 | 1 | 1024 | 4

-- [실습 18] 현재 날짜·시간 함수와 LOCALTIMESTAMP
SELECT CURRENT_DATE AS 오늘날짜,
       CURRENT_TIME AS 현재시간,
       CURRENT_TIMESTAMP AS 현재일시,
       NOW() AS NOW결과,
       LOCALTIMESTAMP AS 시간대없는일시;
-- 확인  1행. 날짜와 시각은 실행 시점과 세션 시간대에 따라 달라질 수 있습니다.
-- 같은 실행에서 NOW()와 CURRENT_TIMESTAMP는 같은 일시입니다.
-- CURRENT_TIME에는 시간대 오프셋이 붙고 LOCALTIMESTAMP는 시간대 표시 없이 일시를 반환합니다.

-- [실습 19] 날짜·시간 반환 데이터 타입 확인
SELECT pg_typeof(CURRENT_DATE) AS 날짜타입,
       pg_typeof(CURRENT_TIME) AS 시간이있는타입,
       pg_typeof(CURRENT_TIMESTAMP) AS 현재일시타입,
       pg_typeof(NOW()) AS NOW타입,
       pg_typeof(LOCALTIMESTAMP) AS 시간대없는타입;
-- 샘플 결과  1행
--   날짜타입 = "date"
--   시간이있는타입 = "time with time zone"
--   현재일시타입 = "timestamp with time zone"
--   now타입 = "timestamp with time zone"
--   시간대없는타입 = "timestamp without time zone"

-- [실습 20] DATE_TRUNC 사용
SELECT DATE_TRUNC('hour', TIMESTAMP '2025-03-15 14:30:45') AS 시간,
       DATE_TRUNC('day', TIMESTAMP '2025-03-15 14:30:45') AS 일,
       DATE_TRUNC('week', TIMESTAMP '2025-03-15 14:30:45') AS 주,
       DATE_TRUNC('month', TIMESTAMP '2025-03-15 14:30:45') AS 월,
       DATE_TRUNC('quarter', TIMESTAMP '2025-03-15 14:30:45') AS 분기,
       DATE_TRUNC('year', TIMESTAMP '2025-03-15 14:30:45') AS 연도;
-- 샘플 결과  1행
--   시간 = "2025-03-15 14:00:00"
--   일 = "2025-03-15 00:00:00"
--   주 = "2025-03-10 00:00:00"
--   월 = "2025-03-01 00:00:00"
--   분기 = "2025-01-01 00:00:00"
--   연도 = "2025-01-01 00:00:00"
-- 빈칸은 DATE_TRUNC입니다. week를 지정하면 그 주의 월요일 00:00:00이 나옵니다.

-- [실습 21] EXTRACT · YEAR~DOY
SELECT EXTRACT(YEAR FROM DATE '2025-03-15') AS 연도,
       EXTRACT(MONTH FROM DATE '2025-03-15') AS 월,
       EXTRACT(DAY FROM DATE '2025-03-15') AS 일,
       EXTRACT(QUARTER FROM DATE '2025-03-15') AS 분기,
       EXTRACT(WEEK FROM DATE '2025-03-15') AS 주차,
       EXTRACT(DOW FROM DATE '2025-03-15') AS 요일번호,
       EXTRACT(DOY FROM DATE '2025-03-15') AS 연중일자;
-- 샘플 결과  1행
--   연도 | 월 | 일 | 분기 | 주차 | 요일번호 | 연중일자
--   2025 | 3 | 15 | 1 | 11 | 6 | 74

-- [실습 22] DOW 0~6과 DATE_TRUNC vs EXTRACT
-- 조회 1
SELECT EXTRACT(DOW FROM DATE '2025-03-16') AS 일요일_0,
       EXTRACT(DOW FROM DATE '2025-03-15') AS 토요일_6;
-- 샘플 결과  1행
--   일요일_0 | 토요일_6
--   0 | 6

-- 조회 2
SELECT DATE_TRUNC('month', TIMESTAMP '2025-03-15 14:30:45') AS 월시작일시,
       EXTRACT(MONTH FROM DATE '2025-03-15') AS 월번호,
       pg_typeof(DATE_TRUNC('month', TIMESTAMP '2025-03-15 14:30:45')) AS TRUNC타입,
       pg_typeof(EXTRACT(MONTH FROM DATE '2025-03-15')) AS EXTRACT타입;
-- 샘플 결과  1행
--   월시작일시 | 월번호 | trunc타입 | extract타입
--   "2025-03-01 00:00:00" | 3 | "timestamp without time zone" | "numeric"
-- DATE_TRUNC는 해당 월의 시작 시각을, EXTRACT는 월 번호를 반환합니다.

-- [실습 23] INTERVAL 날짜 계산과 반환 타입
SELECT DATE '2025-03-15' + INTERVAL '7 days' AS 일주일후,
       DATE '2025-03-15' - INTERVAL '1 month' AS 한달전,
       DATE '2025-03-15' + INTERVAL '1 year' AS 일년후,
       pg_typeof(DATE '2025-03-15' + INTERVAL '7 days') AS 결과타입;
-- 샘플 결과  1행
--   일주일후 | 한달전 | 일년후 | 결과타입
--   "2025-03-22 00:00:00" | "2025-02-15 00:00:00" | "2026-03-15 00:00:00" | "timestamp without time zone"
-- DATE에 INTERVAL을 더하거나 빼면 시간대 없는 TIMESTAMP를 얻습니다.

-- [실습 24] AGE와 날짜 뺄셈
SELECT AGE(DATE '2015-12-31', DATE '2015-01-01') AS 기간차이,
       DATE '2015-12-31' - DATE '2015-01-01' AS 일수차이;
-- 샘플 결과  1행
--   기간차이 | 일수차이
--   "11 mons 30 days" | 364
-- 빈칸은 AGE입니다. AGE는 달력 기준 기간, 날짜 뺄셈은 일수입니다.

-- [실습 25] employees의 입사월·입사 연도·근무일수
SELECT employee_id, hire_date,
       DATE_TRUNC('month', hire_date)::DATE AS 입사월초,
       EXTRACT(YEAR FROM hire_date) AS 입사연도,
       CURRENT_DATE - hire_date AS 근무일수,
       AGE(CURRENT_DATE, hire_date) AS 근무기간
FROM employees
ORDER BY employee_id
LIMIT 8;
-- 샘플 결과  8행 중 처음 2행 · 고정값 열만 표시
--   employee_id | hire_date | 입사월초 | 입사연도
--   100 | "2014-03-02" | "2014-03-01" | 2014
--   101 | "2015-03-11" | "2015-03-01" | 2015
-- 근무일수와 근무기간은 실행 날짜에 따라 달라집니다.

-- [실습 26] 단순 CASE 문법과 ELSE
SELECT employee_id, job_id,
       CASE job_id
           WHEN 'DEV' THEN '개발'
           WHEN 'DATA' THEN '데이터 분석'
           WHEN 'HR' THEN '인사'
           ELSE '기타'
       END AS 직무분류
FROM employees
WHERE employee_id IN (100, 113, 123, 138)
ORDER BY employee_id;
-- 샘플 결과  4행
--   employee_id | job_id | 직무분류
--   100 | "CEO" | "기타"
--   113 | "HR" | "인사"
--   123 | "DEV" | "개발"
--   138 | "DATA" | "데이터 분석"
-- job_id가 어느 WHEN과도 일치하지 않으면 ELSE의 '기타'가 표시됩니다.

-- [실습 27] 검색 CASE
SELECT employee_id, salary,
       CASE
           WHEN salary < 3000000 THEN '초급'
           WHEN salary < 5000000 THEN '일반'
           WHEN salary < 7000000 THEN '고급'
           ELSE '관리급'
       END AS 급여구간
FROM employees
ORDER BY salary DESC, employee_id
LIMIT 10;
-- 샘플 결과  10행 중 3행 예시
--   employee_id | salary | 급여구간
--   100 | 13300000 | "관리급"
--   101 | 8200000 | "관리급"
--   124 | 6800000 | "고급"
-- 급여 기준은 300만, 500만, 700만 원 순서로 검사합니다.

-- [실습 28] CASE의 첫 참 조건 우선
SELECT salary,
       CASE
           WHEN salary < 3000000 THEN '초급'
           WHEN salary < 5000000 THEN '일반'
           WHEN salary < 7000000 THEN '고급'
           ELSE '관리급'
       END AS 급여구간
FROM (VALUES (2800000), (6200000)) AS samples(salary);
-- 샘플 결과  2행
--   salary | 급여구간
--   2800000 | "초급"
--   6200000 | "고급"
-- CASE는 위에서부터 확인해 처음 참인 조건의 결과를 반환합니다.

-- [실습 29] COALESCE
SELECT employee_id, phone_number,
       COALESCE(phone_number, '미등록') AS 연락처표시,
       COALESCE(commission_pct, 0) AS 수수료율표시
FROM employees
ORDER BY employee_id
LIMIT 15;
-- 샘플 결과  15행 중 3행 예시
--   employee_id | phone_number | 연락처표시 | 수수료율표시
--   100 | "010-3400-5300" | "010-3400-5300" | 0
--   101 | "010-3413-5343" | "010-3413-5343" | 0
--   108 | NULL | "미등록" | 0
-- 빈칸은 COALESCE입니다. 전화번호는 '미등록', 수수료율은 숫자 0으로 대체합니다.

-- [실습 30] NULLIF의 기본 동작 · 같으면 NULL
-- 조회 1
SELECT NULLIF(10, 10) AS 같으면NULL,
       NULLIF(10, 20) AS 다르면첫값,
       NULLIF('재직', '재직') AS 문자열도NULL;
-- 샘플 결과  1행
--   같으면null | 다르면첫값 | 문자열도null
--   NULL | 10 | NULL

-- 조회 2
SELECT employee_id, employment_status,
       NULLIF(employment_status, '재직') AS 재직이면NULL
FROM employees
ORDER BY employee_id
LIMIT 15;
-- 샘플 결과  15행 중 처음 2행
--   employee_id | employment_status | 재직이면null
--   100 | "재직" | NULL
--   101 | "재직" | NULL
-- NULLIF의 두 인수가 같으면 NULL, 다르면 첫 번째 인수가 반환됩니다.

-- [실습 31] NULLIF로 0 나누기 방지
SELECT 10 / NULLIF(0, 0) AS 안전한_0나눗셈,
       10 / NULLIF(2, 0) AS 정상나눗셈,
       COALESCE(10 / NULLIF(0, 0), -1) AS NULL대체;
-- 샘플 결과  1행
--   안전한_0나눗셈 | 정상나눗셈 | null대체
--   NULL | 5 | -1
-- 빈칸은 NULLIF입니다. 분모 0을 NULL로 바꾸면 계산 결과도 NULL이 됩니다.

-- [실습 32] COALESCE와 NULLIF를 함께 사용하기
SELECT employee_id, employment_status,
       NULLIF(employment_status, '재직') AS 재직여부NULL처리,
       COALESCE(NULLIF(employment_status, '재직'), '정상 재직') AS 상태표시
FROM employees
ORDER BY employee_id
LIMIT 20;
-- 샘플 결과  20행 중 2행 예시
--   employee_id | employment_status | 재직여부null처리 | 상태표시
--   100 | "재직" | NULL | "정상 재직"
--   101 | "재직" | NULL | "정상 재직"
-- 안쪽 NULLIF에 의해 재직이 NULL이 되고, COALESCE가 '정상 재직'을 표시합니다.

-- [실습 33] TO_CHAR 날짜 서식과 NOW
SELECT TO_CHAR(NOW(), 'YYYY-MM-DD') AS 날짜만,
       TO_CHAR(NOW(), 'YYYY년 MM월 DD일') AS 한글형식,
       TO_CHAR(NOW(), 'YYYY-MM') AS 년월,
       TO_CHAR(NOW(), 'HH24:MI:SS') AS 시간만,
       TO_CHAR(NOW(), 'YYYY-MM-DD HH24:MI') AS 날짜시간;
-- 확인  1행. 날짜와 시각은 실행 시점과 세션 시간대에 따라 달라질 수 있습니다.
-- 값은 실행할 때마다 달라질 수 있습니다. 각 열의 날짜·시간 표기 형식을 비교하세요.

-- [실습 34] 날짜 형식 문자 전체 탐색
SELECT TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','YYYY') AS 연도4,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','YY') AS 연도2,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','MM') AS 월2,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','DD') AS 일2,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','HH24') AS 시24,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','HH12') AS 시12,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','MI') AS 분,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','SS') AS 초,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','Day') AS 요일전체,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','FMDay') AS 요일공백제거,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','Dy') AS 요일축약,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','Q') AS 분기,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','Month') AS 월이름,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45','FMMonth') AS 월이름공백제거;
-- 샘플 결과  1행
--   연도4 = "2026"
--   연도2 = "26"
--   월2 = "07"
--   일2 = "25"
--   시24 = "14"
--   시12 = "02"
--   분 = "30"
--   초 = "45"
--   요일전체 = "Saturday "
--   요일공백제거 = "Saturday"
--   요일축약 = "Sat"
--   분기 = "3"
--   월이름 = "July     "
--   월이름공백제거 = "July"
-- Day와 Month는 끝에 공백이 붙을 수 있습니다. FMDay와 FMMonth는 그 공백을 제거합니다.

-- [실습 35] TO_CHAR 날짜 형식 문자열 치환 과정
SELECT TIMESTAMP '2026-07-25 14:30:45' AS 원본시간,
       TO_CHAR(TIMESTAMP '2026-07-25 14:30:45', 'YYYY년 MM월 DD일') AS 한글날짜,
       pg_typeof(TO_CHAR(TIMESTAMP '2026-07-25 14:30:45', 'YYYY-MM-DD')) AS 결과타입;
-- 샘플 결과  1행
--   원본시간 | 한글날짜 | 결과타입
--   "2026-07-25 14:30:45" | "2026년 07월 25일" | "text"

-- [실습 36] DATE_TRUNC와 TO_CHAR 반환 타입 비교
SELECT DATE_TRUNC('month', TIMESTAMP '2015-03-15 14:30:00') AS 날짜형월,
       TO_CHAR(TIMESTAMP '2015-03-15 14:30:00', 'YYYY-MM') AS 문자형월,
       DATE_TRUNC('month', TIMESTAMP '2015-03-15 14:30:00')::DATE AS 날짜만,
       pg_typeof(DATE_TRUNC('month', TIMESTAMP '2015-03-15 14:30:00')) AS 날짜타입,
       pg_typeof(TO_CHAR(TIMESTAMP '2015-03-15 14:30:00', 'YYYY-MM')) AS 문자타입;
-- 샘플 결과  1행
--   날짜형월 | 문자형월 | 날짜만 | 날짜타입 | 문자타입
--   "2015-03-01 00:00:00" | "2015-03" | "2015-03-01" | "timestamp without time zone" | "text"
-- 월 단위 계산에는 DATE_TRUNC의 결과를, 보고서 표시에는 TO_CHAR의 문자열을 사용합니다.

-- [실습 37] TO_CHAR 숫자 포맷 문자 9·0·,·.·FM
-- 조회 1
SELECT TO_CHAR(1234567, 'FM999,999,999') AS 천단위구분,
       TO_CHAR(1234.5678, 'FM9999.99') AS 소수2자리,
       TO_CHAR(0.15, 'FM990.99') AS 앞자리0표시;
-- 샘플 결과  1행
--   천단위구분 | 소수2자리 | 앞자리0표시
--   "1,234,567" | "1234.57" | "0.15"

-- 조회 2
SELECT TO_CHAR(42, '9999') AS 선택자리,
       TO_CHAR(42, '0000') AS 필수자리,
       TO_CHAR(42, 'FM9999') AS 여백제거;
-- 샘플 결과  1행
--   선택자리 | 필수자리 | 여백제거
--   "   42" | " 0042" | "42"
-- 같은 숫자 42에 적용한 두 번째 조회에서 빈 자리, 앞의 0, 채움 공백을 비교하세요.

-- [실습 38] TO_DATE와 간단 CAST
SELECT TO_DATE('2025-03-15', 'YYYY-MM-DD') AS 표준날짜변환,
       TO_DATE('15/03/2025', 'DD/MM/YYYY') AS 사용자형식변환,
       '2025-03-15'::DATE AS 단순형변환;
-- 샘플 결과  1행
--   표준날짜변환 | 사용자형식변환 | 단순형변환
--   "2025-03-15" | "2025-03-15" | "2025-03-15"
-- 빈칸 순서  TO_DATE, DD/MM/YYYY

-- [실습 39] 직원 급여와 입사일 표시 보고서
SELECT employee_id, CONCAT(last_name, first_name) AS 직원명,
       TO_CHAR(salary, 'FM999,999,999') AS 급여표시,
       TO_CHAR(hire_date, 'YYYY년 MM월 DD일') AS 입사일표시
FROM employees
ORDER BY employee_id
LIMIT 8;
-- 샘플 결과  8행 중 처음 2행
--   employee_id | 직원명 | 급여표시 | 입사일표시
--   100 | "박민수" | "13,300,000" | "2014년 03월 02일"
--   101 | "임서연" | "8,200,000" | "2015년 03월 11일"
-- TO_CHAR로 만든 급여와 입사일 표시값은 문자열입니다.
