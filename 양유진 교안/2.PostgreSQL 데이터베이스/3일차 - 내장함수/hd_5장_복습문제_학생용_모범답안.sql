-- PostgreSQL 5장 내장 함수 기초 | 복습문제 학생용 모범답안 | 13문항
-- hd_sample_data.sql을 적재한 hd 데이터베이스에 연결하세요.
-- 먼저 문제를 푼 뒤 DBeaver에서 같은 번호의 SQL에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 샘플 결과와 행 수, 열의 값, 정렬을 비교하세요. 큰따옴표는 문자열 범위와 공백을 보여 주는 표시입니다.
-- SQL 없이 설명이 있는 문항은 답의 핵심을 비교하세요.

-- [복습 01] 문자열 함수 선택
-- UPPER      영문자를 대문자로 바꿉니다.
-- LOWER      영문자를 소문자로 바꿉니다.
-- INITCAP    영문 단어의 첫 글자를 대문자로 바꿉니다.
-- LENGTH     공백을 포함한 문자 수를 셉니다.
-- TRIM       기본 형태에서는 양끝 공백을 제거합니다.
-- SUBSTRING  지정한 위치부터 문자열 일부를 가져옵니다. 첫 위치는 1입니다.
-- LEFT       왼쪽에서 N글자를 가져옵니다.
-- RIGHT      오른쪽에서 N글자를 가져옵니다.

-- [복습 02] CONCAT과
SELECT CONCAT('A', NULL, 'B') AS 함수결과,
       'A' || NULL || 'B' AS 연산자결과,
       'A' || COALESCE(NULL, '') || 'B' AS 안전연결;
-- 샘플 결과  1행
--   함수결과 | 연산자결과 | 안전연결
--   "AB" | NULL | "AB"
-- CONCAT은 NULL을 건너뛰므로 AB입니다. ||의 피연산자에 NULL이 있으면 결과가 NULL입니다.
-- COALESCE로 NULL을 빈 문자열로 바꾼 뒤 ||를 쓰면 AB가 됩니다.

-- [복습 03] 형변환과 정수 나눗셈
SELECT 1 / 3 AS 정수나눗셈, 1::NUMERIC / 3 AS 실수계산,
       3.7::INTEGER AS 반올림, TRUNC(3.7) AS 버림;
-- 샘플 결과  1행
--   정수나눗셈 | 실수계산 | 반올림 | 버림
--   0 | 약 0.3333 | 4 | 3
-- 정수끼리 나누면 소수부가 버려집니다. 분자를 NUMERIC으로 바꾸고 나누면 약 0.3333입니다.
-- 3.7::INTEGER는 4로 반올림하고 TRUNC(3.7)은 소수부를 버려 3을 반환합니다.

-- [복습 04] FLOOR·TRUNC·CEIL
SELECT FLOOR(-3.5) AS FLOOR결과, TRUNC(-3.5) AS TRUNC결과, CEIL(3.2) AS CEIL결과;
-- 샘플 결과  1행
--   floor결과 | trunc결과 | ceil결과
--   -4 | -3 | 4
-- FLOOR는 -3.5 이하의 가장 큰 정수 -4입니다. TRUNC는 소수부를 버려 -3입니다.
-- CEIL은 3.2 이상의 가장 작은 정수 4입니다.

-- [복습 05] MAX/MIN과 GREATEST/LEAST
-- MAX(salary)는 여러 직원 행의 급여 중 최댓값을 반환합니다.
-- GREATEST(salary, 5000000)은 직원 한 명의 급여와 500만 원을 비교해 그 행에서 더 큰 값을 반환합니다.

-- [복습 06] 숫자 함수와 자릿수
SELECT ROUND(3.14159::NUMERIC, 2) AS 소수2자리,
       ROUND(12345.678::NUMERIC,-2) AS 백단위,
       ABS(-42) AS 절댓값, MOD(10,3) AS 나머지,
       POWER(2,10) AS 제곱, SQRT(16) AS 제곱근;
-- 샘플 결과  1행
--   소수2자리 | 백단위 | 절댓값 | 나머지 | 제곱 | 제곱근
--   3.14 | 12300 | 42 | 1 | 1024 | 4
-- ABS는 절댓값, MOD는 나머지, POWER는 거듭제곱, SQRT는 제곱근을 구합니다.
-- ROUND(..., 2)는 소수 둘째 자리까지, ROUND(..., -2)는 백 단위까지 남깁니다.

-- [복습 07] 현재 날짜·시각 반환 타입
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
-- CURRENT_DATE는 date, CURRENT_TIME은 time with time zone을 반환합니다.
-- CURRENT_TIMESTAMP와 NOW()는 같은 트랜잭션 시작 시각을 timestamp with time zone으로 반환합니다.
-- LOCALTIMESTAMP는 timestamp without time zone을 반환합니다.

-- [복습 08] DATE_TRUNC와 EXTRACT
SELECT DATE_TRUNC('month', TIMESTAMP '2025-03-15 00:00:00') AS 월초,
       EXTRACT(MONTH FROM DATE '2025-03-15') AS 월번호,
       EXTRACT(DOW FROM DATE '2025-03-16') AS 일요일번호,
       EXTRACT(DOW FROM DATE '2025-03-15') AS 토요일번호;
-- 샘플 결과  1행
--   월초 | 월번호 | 일요일번호 | 토요일번호
--   "2025-03-01 00:00:00" | 3 | 0 | 6
-- 월별로 묶으려면 DATE_TRUNC('month', 날짜)로 월초를 구합니다.
-- EXTRACT(MONTH FROM 날짜)는 월 번호를 반환합니다. DOW의 일요일은 0, 토요일은 6입니다.

-- [복습 09] INTERVAL과 AGE
-- DATE + INTERVAL의 결과는 timestamp without time zone입니다.
-- AGE(A, B)는 달력 기준의 연·월·일 차이를 interval로 반환합니다.
-- DATE 타입의 A - B는 경과 일수를 integer로 반환합니다.

-- [복습 10] 단순 CASE와 검색 CASE
-- 단순 CASE는 기준값을 각각의 WHEN 값과 비교합니다. 검색 CASE는 WHEN마다 조건식을 검사합니다.
-- 위에서부터 검사하고 처음 일치하거나 참인 WHEN의 THEN을 반환합니다.
-- 모두 해당하지 않으면 ELSE를 반환합니다. ELSE를 생략하면 NULL입니다.

-- [복습 11] COALESCE와 NULLIF
SELECT COALESCE(NULL::TEXT, '미등록') AS 대체,
       NULLIF(10,10) AS 같음,
       NULLIF(10,20) AS 다름,
       10 / NULLIF(0,0) AS 안전한나눗셈;
-- 샘플 결과  1행
--   대체 | 같음 | 다름 | 안전한나눗셈
--   "미등록" | NULL | 10 | NULL
-- COALESCE는 첫 번째 NULL 아닌 값을 반환합니다. NULLIF는 두 값이 같으면 NULL을 반환합니다.
-- 분모에 NULLIF(값, 0)을 쓰면 값이 0일 때 나눗셈 결과가 NULL입니다.

-- [복습 12] TO_CHAR·DATE_TRUNC·TO_DATE
SELECT DATE_TRUNC('month', TIMESTAMP '2025-03-15 00:00:00') AS 계산기준,
       TO_CHAR(DATE '2025-03-15','YYYY년 MM월 DD일') AS 출력문자,
       TO_DATE('15/03/2025','DD/MM/YYYY') AS 읽어온날짜;
-- 샘플 결과  1행
--   계산기준 | 출력문자 | 읽어온날짜
--   "2025-03-01 00:00:00" | "2025년 03월 15일" | "2025-03-15"
-- DATE_TRUNC로 월초 기준을 구하고 TO_CHAR로 표시용 문자열을 만듭니다.
-- TO_DATE는 '15/03/2025'를 DD/MM/YYYY 순서로 읽어 DATE 값으로 바꿉니다.

-- [복습 13] TO_CHAR 형식 문자
-- YYYY·YY는 네 자리·두 자리 연도, MM은 월, DD는 월의 일자입니다.
-- HH24·HH12는 24시간제·12시간제 시각의 시, MI는 분, SS는 초입니다.
-- Day는 요일 전체 이름, FMDay는 뒤 공백을 뺀 전체 이름, Dy는 요일 약자, Q는 분기입니다.
-- 숫자 서식의 9는 선택 자리, 0은 값이 없는 자리를 0으로 채우는 필수 자리입니다.
-- FM은 채움용 공백을 없앱니다. 숫자 서식에서는 생략 가능한 뒤쪽 0도 줄일 수 있습니다.
