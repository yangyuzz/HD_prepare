-- PostgreSQL 11장 | Window Function | 기본과제 모범답안
-- 교안: PostgreSQL_11장_윈도우함수.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 모든 SQL은 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 직원 관련 계산은 재직자 65명(employment_status = '재직') 기준입니다. 단위: 급여 / 10000 = 만원, 예산 / 1000000 = 백만원
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- 09·10번은 선택 도전이며, 나머지 8문항을 기본 제출합니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 65 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 WHERE(재직 조건) → PARTITION BY → OVER 안 ORDER BY → 프레임 순서로 다시 확인합니다.
-- 5) 윈도우 함수는 오류 없이 실행되어도 값이 틀릴 수 있습니다. 행 수뿐 아니라 값도 꼭 비교하세요.
-- 6) WITH 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [기본과제 01] 직무 평균과 직무 인원 붙이기
-- 교안 설명: 15, 18쪽
-- 문제: 재직 직원의 사번·이름·직무ID·급여(만원)와 함께, 같은 직무의 평균 급여(만원, 소수 첫째 자리)와 직무 인원을 조회하는 SQL을 작성하시오.
--       직무ID, 사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, job_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY job_id), 1) AS job_avg_10k,
       COUNT(*) OVER (PARTITION BY job_id) AS job_cnt
FROM public.employees
WHERE employment_status = '재직'
ORDER BY job_id, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 65행인지, 열이 employee_id | first_name | job_id | salary_10k | job_avg_10k | job_cnt 순서인지 확인하세요.
-- ② 65행이 나오면 맞습니다. 같은 job_id 행끼리 job_avg_10k와 job_cnt가 같아야 합니다.

-- 예상 실행 결과 | 총 65행 (처음 6행 표시)
-- employee_id | first_name | job_id | salary_10k | job_avg_10k | job_cnt
-- 109 | 예린 | ADMIN | 390 | 378.0 | 5
-- 110 | 태현 | ADMIN | 400 | 378.0 | 5
-- 111 | 다은 | ADMIN | 340 | 378.0 | 5
-- 116 | 건우 | ADMIN | 350 | 378.0 | 5
-- 122 | 지아 | ADMIN | 410 | 378.0 | 5
-- 100 | 민수 | CEO | 1330 | 1330.0 | 1

-- -----------------------------------------------------------------------------

-- [기본과제 02] 부서 평균보다 가장 많이 받는 직원 TOP 5
-- 교안 설명: 7, 15쪽
-- 문제: 재직 직원의 사번·이름·부서번호·급여(만원)와, 급여에서 부서 평균을 뺀 차이(만원, 소수 첫째 자리)를 조회하는 SQL을 작성하시오.
--       차이가 큰 순(같으면 사번 순)으로 5명만 표시하시오.

-- 모범답안

SELECT employee_id, first_name, department_id,
       salary / 10000 AS salary_10k,
       ROUND(salary / 10000 - AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS diff_10k
FROM public.employees
WHERE employment_status = '재직'
ORDER BY diff_10k DESC, employee_id
LIMIT 5;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 5행인지, 열이 employee_id | first_name | department_id | salary_10k | diff_10k 순서인지 확인하세요.
-- ② 첫 행이 100번 민수(차이 716.7)이면 맞습니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name | department_id | salary_10k | diff_10k
-- 100 | 민수 | 10 | 1330 | 716.7
-- 108 | 준호 | 80 | 790 | 368.3
-- 102 | 지훈 | 20 | 800 | 365.0
-- 106 | 도윤 | 60 | 790 | 301.1
-- 103 | 수빈 | 30 | 780 | 274.0

-- 해설: SELECT 끝의 ORDER BY에서는 윈도우 결과의 별칭(diff_10k)을 쓸 수 있습니다. WHERE에서는 쓸 수 없습니다.

-- -----------------------------------------------------------------------------

-- [기본과제 03] 데이터분석팀 급여 순위 3종
-- 교안 설명: 19~20쪽
-- 문제: 데이터분석팀(50번 부서) 재직 직원의 사번·이름·급여(만원)와 ROW_NUMBER·RANK·DENSE_RANK를 조회하는 SQL을 작성하시오.
--       ROW_NUMBER만 급여가 같으면 사번 순으로 하고, 결과는 급여 내림차순·사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS rn,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS drnk
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 50
ORDER BY salary DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 10행인지, 열이 employee_id | first_name | salary_10k | rn | rnk | drnk 순서인지 확인하세요.
-- ② 10행이 나오면 맞습니다. 데이터분석팀 11명 중 휴직자 1명이 빠졌습니다.
-- ③ 급여 500인 두 직원의 rnk·drnk가 같고 rn만 다르면 맞습니다.

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | salary_10k | rn | rnk | drnk
-- 105 | 지은 | 780 | 1 | 1 | 1
-- 146 | 준혁 | 680 | 2 | 2 | 2
-- 143 | 유나 | 630 | 3 | 3 | 3
-- 140 | 연우 | 620 | 4 | 4 | 4
-- 139 | 혜원 | 550 | 5 | 5 | 5
-- 138 | 주원 | 500 | 6 | 6 | 6
-- 145 | 세아 | 500 | 7 | 6 | 6
-- 141 | 지수 | 460 | 8 | 8 | 7
-- 144 | 서준 | 450 | 9 | 9 | 8
-- 147 | 하은 | 230 | 10 | 10 | 9

-- -----------------------------------------------------------------------------

-- [기본과제 04] 부서별 급여가 가장 낮은 직원
-- 교안 설명: 21~22쪽
-- 문제: 재직 직원 중 부서별로 급여가 가장 낮은 직원 1명(같으면 사번이 작은 직원)의
--       부서번호·사번·이름·급여(만원)를 부서번호 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary, employee_id) AS rn
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT department_id, employee_id, first_name, salary_10k
FROM ranked
WHERE rn = 1
ORDER BY department_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지, 열이 department_id | employee_id | first_name | salary_10k 순서인지 확인하세요.
-- ② 9행이 나오면 맞습니다. 가장 낮은 급여부터 세려면 ORDER BY salary (오름차순)입니다.

-- 예상 실행 결과 | 총 9행
-- department_id | employee_id | first_name | salary_10k
-- 10 | 111 | 다은 | 340
-- 20 | 117 | 소연 | 240
-- 30 | 121 | 예준 | 410
-- 40 | 137 | 수아 | 230
-- 50 | 147 | 하은 | 230
-- 60 | 155 | 다솜 | 370
-- 70 | 156 | 태윤 | 430
-- 80 | 166 | 영민 | 310
-- NULL | 167 | 소율 | 220

-- -----------------------------------------------------------------------------

-- [기본과제 05] 상태별 예산 1위 프로젝트
-- 교안 설명: 21~22쪽
-- 문제: 프로젝트 상태(project_status)별로 예산이 가장 큰 프로젝트 1개(같으면 번호가 작은 것)의
--       상태·프로젝트 번호·이름·예산(백만원)을 상태 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

WITH ranked AS (
  SELECT project_status, project_id, project_name,
         budget / 1000000 AS budget_m,
         ROW_NUMBER() OVER (PARTITION BY project_status
                            ORDER BY budget DESC, project_id) AS rn
  FROM public.projects
)
SELECT project_status, project_id, project_name, budget_m
FROM ranked
WHERE rn = 1
ORDER BY project_status;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 project_status | project_id | project_name | budget_m 순서인지 확인하세요.
-- ② 상태 3가지(계획·완료·진행)마다 1행씩, 3행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 3행
-- project_status | project_id | project_name | budget_m
-- 계획 | 14 | 수요 예측 실증 | 280
-- 완료 | 4 | 전자결재 고도화 | 650
-- 진행 | 10 | 모바일 서비스 개편 | 900

-- -----------------------------------------------------------------------------

-- [기본과제 06] 직원 104번의 급여 변화
-- 교안 설명: 23~24쪽
-- 문제: 104번 직원의 급여 이력에서 변경일·새 급여(만원)·직전 급여(LAG)·다음 급여(LEAD)·인상액(만원)을 날짜 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000)  OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_10k,
       LEAD(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS next_10k,
       new_salary / 10000
         - LAG(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS raise_10k
FROM public.salary_history
WHERE employee_id = 104
ORDER BY change_date;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 change_date | salary_10k | prev_10k | next_10k | raise_10k 순서인지 확인하세요.
-- ② 3행이 나오고, 첫 행의 prev_10k와 마지막 행의 next_10k가 NULL이면 맞습니다.

-- 예상 실행 결과 | 총 3행
-- change_date | salary_10k | prev_10k | next_10k | raise_10k
-- 2024-01-01 | 744 | NULL | 772 | NULL
-- 2025-01-01 | 772 | 744 | 800 | 28
-- 2026-01-01 | 800 | 772 | NULL | 28

-- -----------------------------------------------------------------------------

-- [기본과제 07] 2026년 이후 시작한 프로젝트의 이동평균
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

-- [기본과제 08] 부서 안 급여 비중(%)
-- 교안 설명: 15, 18쪽
-- 문제: 개발팀(40번 부서) 재직 직원의 사번·이름·급여(만원)·부서 급여 합계(만원)와,
--       부서 급여 합계에서 각 직원 급여가 차지하는 비중(%, 소수 첫째 자리)을 비중이 큰 순(같으면 사번 순)으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       SUM(salary / 10000) OVER (PARTITION BY department_id) AS dept_total_10k,
       ROUND(100.0 * salary / SUM(salary) OVER (PARTITION BY department_id), 1) AS share_pct
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 40
ORDER BY share_pct DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 employee_id | first_name | salary_10k | dept_total_10k | share_pct 순서인지 확인하세요.
-- ② 15행이 나오고 share_pct를 모두 더하면 약 100이면 맞습니다. (반올림 때문에 조금 다를 수 있음)
-- ③ 100이 아니라 100.0을 곱해야 정수 나눗셈으로 0이 되는 것을 막을 수 있습니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- employee_id | first_name | salary_10k | dept_total_10k | share_pct
-- 104 | 현우 | 800 | 8650 | 9.2
-- 124 | 민지 | 680 | 8650 | 7.9
-- 133 | 다현 | 660 | 8650 | 7.6
-- 130 | 하준 | 650 | 8650 | 7.5
-- 127 | 지원 | 630 | 8650 | 7.3
-- 126 | 은우 | 600 | 8650 | 6.9

-- -----------------------------------------------------------------------------

-- [기본과제 09] 누적 예산 비율 | 선택 도전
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

-- [기본과제 10] 연도별 입사자 수와 누적 입사자 수 | 선택 도전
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

-- -----------------------------------------------------------------------------
