-- PostgreSQL 04장 | 집계 함수와 그룹 분석 | 선택심화과제 모범답안
-- 교안: PostgreSQL_04장_집계함수와그룹.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 실습과 기본과제를 마친 뒤 더 연습하고 싶은 학생이 골라서 푸는 선택심화과제입니다.
-- SQL 작성 5문항과 개념 확인 3문항입니다. 형변환 오류, 조건부 집계 비교, 0분모 비율, 별칭 규칙처럼 한 단계 더 나아간 내용을 다룹니다.
-- "원래 위치"는 이 문항이 원래 들어 있던 실습·기본과제 번호입니다(수정 전 파일 기준).

-- -----------------------------------------------------------------------------

-- [선택심화 01] ROUND 타입 오류 설명 | 개념 확인
-- 원래 위치: 실습 06
-- 교안 설명: 10, 31쪽
-- 문제: ROUND(AVG(salary::DOUBLE PRECISION), 2)가 PostgreSQL에서 왜 오류인지, 어떤 형변환으로
-- 해결하는지 설명한다.

-- 모범답안

-- PostgreSQL의 ROUND(값, 자릿수)는 첫 번째 인수로 NUMERIC을 받습니다.
-- AVG(salary::DOUBLE PRECISION)은 DOUBLE PRECISION이므로 다음처럼 변환합니다.
-- ROUND(AVG(salary::DOUBLE PRECISION)::NUMERIC, 2)

-- -----------------------------------------------------------------------------

-- [선택심화 02] 평균 급여가 높은 직무군 분석
-- 원래 위치: 기본과제 09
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

-- [선택심화 03] CASE WHEN과 FILTER 비교 | 개념 확인
-- 원래 위치: 실습 12
-- 교안 설명: 24~29쪽
-- 문제: 조건부 COUNT를 CASE WHEN과 FILTER로 작성하는 원리 차이와 일반 WHERE와 FILTER의 차이를 설명한다.

-- 모범답안

-- COUNT(CASE WHEN 조건 THEN 1 END)는 조건이 참이면 1을 세고, 그 외 NULL은 제외합니다.
-- COUNT(*) FILTER (WHERE 조건)은 해당 집계에 조건을 만족하는 행만 사용합니다.
-- 일반 WHERE는 그룹화와 집계 전에 쿼리 전체의 입력 행을 줄입니다.

-- -----------------------------------------------------------------------------

-- [선택심화 04] CASE WHEN와 FILTER 동일성 검증
-- 원래 위치: 기본과제 13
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

-- [선택심화 05] 직무별 재직률 계산
-- 원래 위치: 기본과제 11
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

-- [선택심화 06] 팀별 부재율 0분모 안전 처리
-- 원래 위치: 기본과제 12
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

-- [선택심화 07] 프로젝트 예산 보고서: 그룹·집계·FILTER
-- 원래 위치: 기본과제 14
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

-- -----------------------------------------------------------------------------

-- [선택심화 08] 별칭 사용 가능 절 | 개념 확인
-- 원래 위치: 실습 14
-- 교안 설명: 30, 32쪽
-- 문제: SELECT 별칭 cnt를 GROUP BY·ORDER BY·WHERE·HAVING에서 각각 사용할 수 있는지 설명하고, 이름 충돌
-- 위험도 서술한다.

-- 모범답안

-- GROUP BY와 ORDER BY는 SELECT 출력 별칭을 참조할 수 있고, WHERE와 HAVING은 참조할 수 없습니다.
-- 다만 COUNT(*)에 붙인 cnt는 집계 결과이므로 GROUP BY cnt의 그룹 기준으로 사용할 수 없습니다.
-- 별칭과 원본 열 이름이 겹치면 이름만 쓴 GROUP BY는 원본 열, ORDER BY는 출력 별칭을 우선합니다.
