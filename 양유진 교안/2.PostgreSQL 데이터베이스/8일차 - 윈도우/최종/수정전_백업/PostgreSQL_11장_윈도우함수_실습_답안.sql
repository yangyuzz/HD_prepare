-- PostgreSQL 11장 | Window Function | 실습 모범답안
-- 교안: PostgreSQL_11장_윈도우함수.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 모든 SQL은 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 직원 관련 계산은 재직자 65명(employment_status = '재직') 기준입니다. 단위: 급여 / 10000 = 만원, 예산 / 1000000 = 백만원
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- SQL 작성 14문항과 개념 확인 3문항입니다. 수업 후 혼자 풀어 보는 연습 문제입니다.
-- 각 문항의 "교안 설명" 쪽을 먼저 다시 읽고 풀면 도움이 됩니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 65 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 WHERE(재직 조건) → PARTITION BY → OVER 안 ORDER BY → 프레임 순서로 다시 확인합니다.
-- 5) 윈도우 함수는 오류 없이 실행되어도 값이 틀릴 수 있습니다. 행 수뿐 아니라 값도 꼭 비교하세요.
-- 6) WITH 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [실습 01] 전체 평균 급여 붙이기
-- 교안 설명: 12, 14쪽
-- 문제: 재직 직원의 사번·이름·급여(만원)와 재직자 전체 평균 급여(만원, 소수 첫째 자리)를 사번 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (), 1) AS overall_avg_10k
FROM public.employees
WHERE employment_status = '재직'
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 65행인지, 열이 employee_id | first_name | salary_10k | overall_avg_10k 순서인지 확인하세요.
-- ② 65행이 나오고, overall_avg_10k가 모든 행에서 512.5이면 맞습니다.

-- 예상 실행 결과 | 총 65행 (처음 6행 표시)
-- employee_id | first_name | salary_10k | overall_avg_10k
-- 100 | 민수 | 1330 | 512.5
-- 101 | 서연 | 820 | 512.5
-- 102 | 지훈 | 800 | 512.5
-- 103 | 수빈 | 780 | 512.5
-- 104 | 현우 | 800 | 512.5
-- 105 | 지은 | 780 | 512.5

-- -----------------------------------------------------------------------------

-- [실습 02] 부서 평균과 부서 인원 붙이기
-- 교안 설명: 15, 18쪽
-- 문제: 재직 직원의 사번·이름·부서번호·급여(만원)와 함께, 소속 부서의 평균 급여(만원, 소수 첫째 자리)와 부서 인원을 조회하는 SQL을 작성하시오.
--       부서번호, 사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, department_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k,
       COUNT(*) OVER (PARTITION BY department_id) AS dept_cnt
FROM public.employees
WHERE employment_status = '재직'
ORDER BY department_id, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 65행인지, 열이 employee_id | first_name | department_id | salary_10k | dept_avg_10k | dept_cnt 순서인지 확인하세요.
-- ② 65행이 나오고, 10번 부서 행의 dept_cnt가 모두 6, dept_avg_10k가 모두 613.3이면 맞습니다.

-- 예상 실행 결과 | 총 65행 (처음 6행 표시)
-- employee_id | first_name | department_id | salary_10k | dept_avg_10k | dept_cnt
-- 100 | 민수 | 10 | 1330 | 613.3 | 6
-- 101 | 서연 | 10 | 820 | 613.3 | 6
-- 109 | 예린 | 10 | 390 | 613.3 | 6
-- 110 | 태현 | 10 | 400 | 613.3 | 6
-- 111 | 다은 | 10 | 340 | 613.3 | 6
-- 112 | 승민 | 10 | 400 | 613.3 | 6

-- -----------------------------------------------------------------------------

-- [실습 03] 부서 평균과의 차이 계산
-- 교안 설명: 7, 15쪽
-- 문제: 개발팀(40번 부서) 재직 직원의 사번·이름·급여(만원)·부서 평균(만원)과,
--       급여에서 부서 평균을 뺀 차이(만원, 소수 첫째 자리)를 차이가 큰 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k,
       ROUND(salary / 10000 - AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS diff_10k
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 40
ORDER BY diff_10k DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 employee_id | first_name | salary_10k | dept_avg_10k | diff_10k 순서인지 확인하세요.
-- ② 15행이 나오고 첫 행이 104번 현우이면 맞습니다. 개발팀 16명 중 퇴사자 1명이 빠졌습니다.
-- ③ diff_10k가 양수면 부서 평균보다 많이, 음수면 적게 받는 직원입니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- employee_id | first_name | salary_10k | dept_avg_10k | diff_10k
-- 104 | 현우 | 800 | 576.7 | 223.3
-- 124 | 민지 | 680 | 576.7 | 103.3
-- 133 | 다현 | 660 | 576.7 | 83.3
-- 130 | 하준 | 650 | 576.7 | 73.3
-- 127 | 지원 | 630 | 576.7 | 53.3
-- 126 | 은우 | 600 | 576.7 | 23.3

-- -----------------------------------------------------------------------------

-- [실습 04] 같은 직무 평균보다 급여가 높은 직원
-- 교안 설명: 15, 21, 35쪽
-- 문제: 재직 직원마다 같은 직무(job_id)의 평균 급여(만원)를 붙인 뒤,
--       급여가 직무 평균보다 높은 직원의 사번·이름·직무ID·급여·직무평균을 직무ID, 사번 순으로 조회하는 SQL을 작성하시오. (WITH 사용)

-- 모범답안

WITH w AS (
  SELECT employee_id, first_name, job_id,
         salary / 10000 AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY job_id), 1) AS job_avg_10k
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT *
FROM w
WHERE salary_10k > job_avg_10k
ORDER BY job_id, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 30행인지, 열이 employee_id | first_name | job_id | salary_10k | job_avg_10k 순서인지 확인하세요.
-- ② 30행이 나오면 맞습니다. 모든 행에서 salary_10k가 job_avg_10k보다 커야 합니다.
-- ③ 같은 SELECT의 WHERE에 AVG(...) OVER (...)를 바로 쓰면 오류가 납니다. 반드시 WITH로 감싸세요.

-- 예상 실행 결과 | 총 30행 (처음 6행 표시)
-- employee_id | first_name | job_id | salary_10k | job_avg_10k
-- 109 | 예린 | ADMIN | 390 | 378.0
-- 110 | 태현 | ADMIN | 400 | 378.0
-- 122 | 지아 | ADMIN | 410 | 378.0
-- 162 | 준영 | CS | 400 | 348.0
-- 165 | 윤호 | CS | 370 | 348.0
-- 136 | 현준 | DATA | 590 | 537.5

-- -----------------------------------------------------------------------------

-- [실습 05] GROUP BY와 윈도우 함수의 행 수 비교
-- 교안 설명: 8쪽
-- 문제: (1) 재직 직원의 부서별 평균 급여(만원, 소수 첫째 자리)를 GROUP BY로 구하는 SQL을 작성하시오.
--       (2) 같은 평균을 윈도우 함수로 각 직원 행에 붙였을 때의 행 수를 COUNT(*)로 확인하시오.

-- 모범답안

SELECT department_id, ROUND(AVG(salary / 10000), 1) AS dept_avg_10k
FROM public.employees
WHERE employment_status = '재직'
GROUP BY department_id
ORDER BY department_id;

WITH w AS (
  SELECT employee_id,
         AVG(salary / 10000) OVER (PARTITION BY department_id) AS dept_avg_10k
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT COUNT(*) AS 행수
FROM w;

-- 결과 확인 방법
-- ① 1번 문장 후 결과 창 아래 행 수가 9행인지, 열이 department_id | dept_avg_10k 순서인지 확인하세요.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ③ (1)은 부서 수만큼 9행(부서 없음 NULL 포함), (2)는 직원 수만큼 65이면 맞습니다.
-- ④ 두 결과의 평균 값은 같지만 행 수가 다릅니다. GROUP BY는 요약, 윈도우는 행 유지입니다.

-- 예상 실행 결과 1 | 총 9행
-- department_id | dept_avg_10k
-- 10 | 613.3
-- 20 | 435.0
-- 30 | 506.0
-- 40 | 576.7
-- 50 | 540.0
-- 60 | 488.9
-- 70 | 511.7
-- 80 | 421.7
-- NULL | 220.0

-- 예상 실행 결과 2 | 총 1행
-- 행수
-- 65

-- -----------------------------------------------------------------------------

-- [실습 06] 전체 급여 순위 TOP 10
-- 교안 설명: 18~19쪽
-- 문제: 재직 직원 전체에서 급여 내림차순 RANK와 DENSE_RANK를 구해, 사번·이름·급여(만원)와 함께 조회하는 SQL을 작성하시오.
--       급여 내림차순, 사번 순으로 정렬해 10명만 표시하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS drnk
FROM public.employees
WHERE employment_status = '재직'
ORDER BY salary DESC, employee_id
LIMIT 10;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 10행인지, 열이 employee_id | first_name | salary_10k | rnk | drnk 순서인지 확인하세요.
-- ② 102번 지훈과 104번 현우(800)가 rnk 3으로 같고, 다음 사람이 rnk 5 / drnk 4이면 맞습니다.

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | salary_10k | rnk | drnk
-- 100 | 민수 | 1330 | 1 | 1
-- 101 | 서연 | 820 | 2 | 2
-- 102 | 지훈 | 800 | 3 | 3
-- 104 | 현우 | 800 | 3 | 3
-- 106 | 도윤 | 790 | 5 | 4
-- 108 | 준호 | 790 | 5 | 4
-- 103 | 수빈 | 780 | 7 | 5
-- 105 | 지은 | 780 | 7 | 5
-- 107 | 하린 | 760 | 9 | 6
-- 124 | 민지 | 680 | 10 | 7

-- -----------------------------------------------------------------------------

-- [실습 07] 개발팀 안 급여 순위 3종
-- 교안 설명: 19~20쪽
-- 문제: 개발팀(40번 부서) 재직 직원의 사번·이름·급여(만원)와 ROW_NUMBER·RANK·DENSE_RANK를 조회하는 SQL을 작성하시오.
--       ROW_NUMBER만 급여가 같으면 사번 순으로 하고, 결과는 급여 내림차순·사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS rn,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS drnk
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 40
ORDER BY salary DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 employee_id | first_name | salary_10k | rn | rnk | drnk 순서인지 확인하세요.
-- ② 15행이 나오면 맞습니다. 마지막 행의 rn은 15, drnk는 12입니다. (급여 동점이 3쌍이라 3만큼 작음)

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- employee_id | first_name | salary_10k | rn | rnk | drnk
-- 104 | 현우 | 800 | 1 | 1 | 1
-- 124 | 민지 | 680 | 2 | 2 | 2
-- 133 | 다현 | 660 | 3 | 3 | 3
-- 130 | 하준 | 650 | 4 | 4 | 4
-- 127 | 지원 | 630 | 5 | 5 | 5
-- 126 | 은우 | 600 | 6 | 6 | 6

-- 다른 풀이: 40번만 남기지 않고 PARTITION BY department_id를 쓴 뒤 바깥에서 40번을 골라도 결과가 같습니다.

-- -----------------------------------------------------------------------------

-- [실습 08] 부서별 급여 1위 직원
-- 교안 설명: 21~22쪽
-- 문제: 재직 직원 중 부서별로 급여가 가장 높은 직원 1명(같으면 사번이 작은 직원)의
--       부서번호·사번·이름·급여(만원)를 부서번호 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT department_id, employee_id, first_name, salary_10k
FROM ranked
WHERE rn = 1
ORDER BY department_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지, 열이 department_id | employee_id | first_name | salary_10k 순서인지 확인하세요.
-- ② 9행이 나오면 맞습니다. 부서 8개 + 부서 없음(NULL) 1명입니다.
-- ③ 10번 부서는 100번 민수, 40번 부서는 104번 현우이면 맞습니다.

-- 예상 실행 결과 | 총 9행
-- department_id | employee_id | first_name | salary_10k
-- 10 | 100 | 민수 | 1330
-- 20 | 102 | 지훈 | 800
-- 30 | 103 | 수빈 | 780
-- 40 | 104 | 현우 | 800
-- 50 | 105 | 지은 | 780
-- 60 | 106 | 도윤 | 790
-- 70 | 107 | 하린 | 760
-- 80 | 108 | 준호 | 790
-- NULL | 167 | 소율 | 220

-- -----------------------------------------------------------------------------

-- [실습 09] 부서별 가장 먼저 입사한 2명
-- 교안 설명: 21~22쪽
-- 문제: 재직 직원 중 부서별로 입사일이 빠른 2명(같으면 사번 순)의 부서번호·사번·이름·입사일과 순번을 조회하는 SQL을 작성하시오.
--       부서번호, 순번 순으로 정렬하시오.

-- 모범답안

WITH ranked AS (
  SELECT department_id, employee_id, first_name, hire_date,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY hire_date, employee_id) AS rn
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT *
FROM ranked
WHERE rn <= 2
ORDER BY department_id, rn;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 18행인지, 열이 department_id | employee_id | first_name | hire_date | rn 순서인지 확인하세요.
-- ② 18행이 나오면 맞습니다. (부서 9개 × 2명. 부서 없음 NULL도 2명)
-- ③ 입사일이 빠를수록 먼저이므로 ORDER BY hire_date는 오름차순(ASC, 생략 가능)입니다.

-- 예상 실행 결과 | 총 18행 (처음 6행 표시)
-- department_id | employee_id | first_name | hire_date | rn
-- 10 | 100 | 민수 | 2014-03-02 | 1
-- 10 | 101 | 서연 | 2015-03-11 | 2
-- 20 | 102 | 지훈 | 2015-04-12 | 1
-- 20 | 115 | 나윤 | 2019-12-10 | 2
-- 30 | 103 | 수빈 | 2016-05-13 | 1
-- 30 | 119 | 서윤 | 2020-11-13 | 2

-- -----------------------------------------------------------------------------

-- [실습 10] 직원 114번의 급여 인상액
-- 교안 설명: 23~24쪽
-- 문제: 114번 직원의 급여 이력에서 변경일·새 급여(만원)·직전 급여(만원)·인상액(만원)을 날짜 순으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_10k,
       new_salary / 10000
         - LAG(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS raise_10k
FROM public.salary_history
WHERE employee_id = 114
ORDER BY change_date;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 change_date | salary_10k | prev_10k | raise_10k 순서인지 확인하세요.
-- ② 3행이 나오고 첫 행의 prev_10k와 raise_10k가 NULL이면 맞습니다.
-- ③ 이전 이력이 없는 첫 행은 LAG가 NULL이므로 인상액도 NULL입니다.

-- 예상 실행 결과 | 총 3행
-- change_date | salary_10k | prev_10k | raise_10k
-- 2024-01-01 | 364 | NULL | NULL
-- 2025-01-01 | 392 | 364 | 28
-- 2026-01-01 | 420 | 392 | 28

-- -----------------------------------------------------------------------------

-- [실습 11] 다음 급여 변경일 구하기 (LEAD)
-- 교안 설명: 23쪽
-- 문제: 109번 직원의 급여 이력에서 변경일과 다음 변경일(LEAD), 그리고 두 날짜의 간격(일 수)을 조회하는 SQL을 작성하시오.
--       (날짜끼리 빼면 일 수가 나옵니다.)

-- 모범답안

SELECT change_date,
       LEAD(change_date) OVER (PARTITION BY employee_id ORDER BY change_date) AS next_date,
       LEAD(change_date) OVER (PARTITION BY employee_id ORDER BY change_date) - change_date AS gap_days
FROM public.salary_history
WHERE employee_id = 109
ORDER BY change_date;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 change_date | next_date | gap_days 순서인지 확인하세요.
-- ② 3행이 나오고 마지막 행의 next_date와 gap_days가 NULL이면 맞습니다.
-- ③ 간격이 366일, 365일처럼 다를 수 있습니다. "다음 행"이 정확히 1년 뒤라는 보장은 없습니다. (교안 24쪽)

-- 예상 실행 결과 | 총 3행
-- change_date | next_date | gap_days
-- 2024-01-01 | 2025-01-01 | 366
-- 2025-01-01 | 2026-01-01 | 365
-- 2026-01-01 | NULL | NULL

-- -----------------------------------------------------------------------------

-- [실습 12] 프로젝트 상태별 누적 예산
-- 교안 설명: 28쪽
-- 문제: 프로젝트 상태(project_status)별로 시작일 순(같으면 번호 순) 누적 예산(백만원)을 구하는 SQL을 작성하시오.
--       프로젝트 번호·상태·시작일·예산(백만원)·누적 예산을 함께 조회하고, 상태·시작일·번호 순으로 정렬하시오.

-- 모범답안

SELECT project_id, project_status, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         PARTITION BY project_status
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_m
FROM public.projects
ORDER BY project_status, start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | project_status | start_date | budget_m | running_m 순서인지 확인하세요.
-- ② 15행이 나오면 맞습니다. 상태가 바뀌는 첫 행에서는 누적이 그 프로젝트 예산부터 다시 시작합니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | project_status | start_date | budget_m | running_m
-- 14 | 계획 | 2027-01-01 | 280 | 280
-- 15 | 계획 | 2027-02-01 | 75 | 355
-- 1 | 완료 | 2024-02-01 | 550 | 550
-- 2 | 완료 | 2025-01-10 | 420 | 970
-- 9 | 완료 | 2025-03-01 | 250 | 1220
-- 4 | 완료 | 2025-07-01 | 650 | 1870

-- -----------------------------------------------------------------------------

-- [실습 13] 최근 2행 이동평균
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

-- [실습 14] 예산 순위 매기기
-- 교안 설명: 18~19쪽
-- 문제: 모든 프로젝트의 번호·이름·예산(백만원)과 예산 내림차순 순위(RANK)를 조회하는 SQL을 작성하시오.
--       순위, 번호 순으로 정렬하시오.

-- 모범답안

SELECT project_id, project_name,
       budget / 1000000 AS budget_m,
       RANK() OVER (ORDER BY budget DESC) AS budget_rank
FROM public.projects
ORDER BY budget_rank, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | project_name | budget_m | budget_rank 순서인지 확인하세요.
-- ② 15행이 나오고 첫 행이 10번 프로젝트(900)이면 맞습니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | project_name | budget_m | budget_rank
-- 10 | 모바일 서비스 개편 | 900 | 1
-- 4 | 전자결재 고도화 | 650 | 2
-- 1 | 고객관리 CRM 개선 | 550 | 3
-- 13 | 파트너 영업 포털 | 450 | 4
-- 2 | 통합 인사정보 시스템 | 420 | 5
-- 7 | 고객 문의 자동 분류 | 390 | 6

-- -----------------------------------------------------------------------------

-- [실습 15] GROUP BY와 윈도우 함수 | 개념 확인
-- 교안 설명: 7~8, 35쪽
-- 문제: 재직 직원 65명을 부서별 평균으로 계산할 때, GROUP BY 결과와 AVG(...) OVER (PARTITION BY ...) 결과의 행 수는 각각 어떻게 되는지 쓰시오.

-- 모범답안

-- GROUP BY는 부서별로 한 행씩 요약하므로 부서 수만큼(9행, 부서 없음 포함)입니다.
-- 윈도우 함수는 직원 행을 그대로 두고 평균 열만 붙이므로 65행입니다.

-- -----------------------------------------------------------------------------

-- [실습 16] 세 가지 순위 함수의 차이 | 개념 확인
-- 교안 설명: 19~20쪽
-- 문제: 급여가 900, 800, 800, 700인 네 직원에게 ROW_NUMBER, RANK, DENSE_RANK를 급여 내림차순으로 매기면 각각 어떻게 되는지 쓰시오.

-- 모범답안

-- ROW_NUMBER: 1, 2, 3, 4 (동점이어도 연속 번호, 동점 순서는 보조 정렬로 정함)
-- RANK: 1, 2, 2, 4 (동점 다음 순위를 건너뜀)
-- DENSE_RANK: 1, 2, 2, 3 (동점 다음 순위를 건너뛰지 않음)

-- -----------------------------------------------------------------------------

-- [실습 17] 자주 하는 실수 두 가지 | 개념 확인
-- 교안 설명: 21, 26, 36~37쪽
-- 문제: (1) 순위 결과 rn을 같은 SELECT의 WHERE rn <= 3으로 바로 거를 수 없는 이유를 쓰시오.
--       (2) 부서 평균을 구할 때 OVER 안에 ORDER BY를 넣으면 안 되는 이유를 쓰시오.

-- 모범답안

-- (1) WHERE가 윈도우 계산보다 먼저 실행되기 때문입니다. WITH(또는 서브쿼리)로 감싼 뒤 바깥 WHERE에서 거릅니다.
-- (2) ORDER BY가 있으면 기본 프레임이 "첫 행부터 현재 행까지"가 되어 부서 전체 평균이 아니라 누적 평균이 됩니다.

-- -----------------------------------------------------------------------------
