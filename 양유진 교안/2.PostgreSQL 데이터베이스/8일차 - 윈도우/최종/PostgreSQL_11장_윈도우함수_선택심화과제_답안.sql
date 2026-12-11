-- PostgreSQL 11장 | Window Function | 선택심화과제 모범답안
-- 교안: PostgreSQL_11장_윈도우함수.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 모든 SQL은 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 직원 관련 계산은 재직자 65명(employment_status = '재직') 기준입니다. 단위: 급여 / 10000 = 만원, 예산 / 1000000 = 백만원
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- 실습과 기본과제를 마친 뒤 더 연습하고 싶은 학생이 골라서 푸는 선택심화과제 4문항입니다.
-- 이동평균(프레임 지정)과 누적합 응용을 다룹니다.
-- "원래 위치"는 이 문항이 원래 들어 있던 실습·기본과제 번호입니다(수정 전 파일 기준).
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 65 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 WHERE(재직 조건) → PARTITION BY → OVER 안 ORDER BY → 프레임 순서로 다시 확인합니다.
-- 5) 윈도우 함수는 오류 없이 실행되어도 값이 틀릴 수 있습니다. 행 수뿐 아니라 값도 꼭 비교하세요.
-- 6) WITH 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [선택심화 01] 최근 2행 이동평균
-- 원래 위치: 실습 13
-- 교안 설명: 27, 29쪽
-- 문제: 모든 프로젝트를 시작일 순(같으면 번호 순)으로 놓고, 현재 행과 직전 1행의 예산 평균(백만원, 소수 첫째 자리)을 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg_m
FROM public.projects
ORDER BY start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | start_date | budget_m | moving_avg_m 순서인지 확인하세요.
-- ② 15행이 나오고 처음 3행이 550.0 → 485.0 → 335.0이면 맞습니다.
-- ③ "최근 2행"이므로 1 PRECEDING입니다. 2 PRECEDING이면 최근 3행이 됩니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | start_date | budget_m | moving_avg_m
-- 1 | 2024-02-01 | 550 | 550.0
-- 2 | 2025-01-10 | 420 | 485.0
-- 9 | 2025-03-01 | 250 | 335.0
-- 3 | 2025-04-01 | 360 | 305.0
-- 4 | 2025-07-01 | 650 | 505.0
-- 8 | 2025-10-01 | 220 | 435.0

-- -----------------------------------------------------------------------------

-- [선택심화 02] 2026년 이후 시작한 프로젝트의 이동평균
-- 원래 위치: 기본과제 07
-- 교안 설명: 27, 29쪽
-- 문제: 2026년 1월 1일 이후에 시작한 프로젝트만 대상으로, 시작일 순(같으면 번호 순) 최근 3행 예산 평균(백만원, 소수 첫째 자리)을 구하는 SQL을 작성하시오.
--       프로젝트 번호·시작일·예산(백만원)·이동평균을 함께 조회하시오.

-- 모범답안

SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg_m
FROM public.projects
WHERE start_date >= '2026-01-01'
ORDER BY start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지, 열이 project_id | start_date | budget_m | moving_avg_m 순서인지 확인하세요.
-- ② 9행(2026~2027년 시작 프로젝트)이 나오고, 첫 행 11번의 이동평균이 160.0이면 맞습니다.
-- ③ WHERE가 윈도우 계산보다 먼저 실행되므로 2025년 이전 프로젝트는 평균에 들어가지 않습니다.

-- 예상 실행 결과 | 총 9행
-- project_id | start_date | budget_m | moving_avg_m
-- 11 | 2026-01-01 | 160 | 160.0
-- 6 | 2026-01-15 | 170 | 165.0
-- 5 | 2026-02-01 | 310 | 213.3
-- 7 | 2026-03-01 | 390 | 290.0
-- 10 | 2026-04-01 | 900 | 533.3
-- 12 | 2026-05-01 | 190 | 493.3
-- 13 | 2026-06-01 | 450 | 513.3
-- 14 | 2027-01-01 | 280 | 306.7
-- 15 | 2027-02-01 | 75 | 268.3

-- -----------------------------------------------------------------------------

-- [선택심화 03] 누적 예산 비율
-- 원래 위치: 기본과제 09
-- 교안 설명: 28쪽
-- 문제: 모든 프로젝트를 시작일 순(같으면 번호 순)으로 놓고, 누적 예산(백만원)과 전체 예산 대비 누적 비율(%, 소수 첫째 자리)을 구하는 SQL을 작성하시오.
--       (힌트: 전체 합계는 SUM(...) OVER ()로 구할 수 있습니다.)

-- 모범답안

SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_m,
       ROUND(100.0 * SUM(budget) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) / SUM(budget) OVER (), 1) AS running_pct
FROM public.projects
ORDER BY start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | start_date | budget_m | running_m | running_pct 순서인지 확인하세요.
-- ② 15행이 나오고 마지막 행의 running_pct가 100.0이면 맞습니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | start_date | budget_m | running_m | running_pct
-- 1 | 2024-02-01 | 550 | 550 | 10.2
-- 2 | 2025-01-10 | 420 | 970 | 18.0
-- 9 | 2025-03-01 | 250 | 1220 | 22.7
-- 3 | 2025-04-01 | 360 | 1580 | 29.4
-- 4 | 2025-07-01 | 650 | 2230 | 41.5
-- 8 | 2025-10-01 | 220 | 2450 | 45.6

-- -----------------------------------------------------------------------------

-- [선택심화 04] 연도별 입사자 수와 누적 입사자 수
-- 원래 위치: 기본과제 10
-- 교안 설명: 28, 35쪽
-- 문제: 재직 직원의 입사 연도별 입사자 수를 GROUP BY로 구한 뒤(WITH 사용),
--       그 결과에 연도 순 누적 입사자 수를 윈도우 함수로 붙이는 SQL을 작성하시오.

-- 모범답안

WITH y AS (
  SELECT EXTRACT(YEAR FROM hire_date) AS hire_year,
         COUNT(*) AS hires
  FROM public.employees
  WHERE employment_status = '재직'
  GROUP BY EXTRACT(YEAR FROM hire_date)
)
SELECT hire_year, hires,
       SUM(hires) OVER (ORDER BY hire_year
                        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_hires
FROM y
ORDER BY hire_year;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 13행인지, 열이 hire_year | hires | cumulative_hires 순서인지 확인하세요.
-- ② 마지막 행의 cumulative_hires가 재직자 수 65이면 맞습니다.
-- ③ GROUP BY로 요약(연도별 1행)한 결과 위에 윈도우 함수로 누적을 붙이는 구조입니다. (교안 35쪽)

-- 예상 실행 결과 | 총 13행 (처음 6행 표시)
-- hire_year | hires | cumulative_hires
-- 2014 | 1 | 1
-- 2015 | 2 | 3
-- 2016 | 2 | 5
-- 2017 | 2 | 7
-- 2018 | 13 | 20
-- 2019 | 1 | 21
