/* =====================================================================
   10장. Window Function — 핵심 개념 실습
   ---------------------------------------------------------------------
   실습 DB  : hd
   사용 열   :
     employees      : employee_id, first_name, department_id, salary, employment_status
     salary_history : employee_id, change_date, old_salary, new_salary
     projects       : project_id, start_date, budget
   대상     : 재직자만 사용한다. (employment_status = '재직', 65명)
              ※ 참고: 퇴사 2명·휴직 2명을 포함하면 전체 평균이 512.5 → 511.0만 원이 되고,
                30·40·50·70번 부서 평균과 70번 부서 상위 3명이 달라진다.
   단위     : 급여는 / 10000 → 만원, 예산은 / 1000000 → 백만원 (슬라이드 표와 같은 단위)
              hd의 급여·예산은 모두 나눠떨어지는 값이라 정수 나눗셈으로도 정확하다.
   안전성   : 모든 쿼리는 SELECT만 사용한다. 원본 데이터는 바뀌지 않는다.
   ===================================================================== */


/* ---------------------------------------------------------------------
   STEP 0. 환경 확인
   --------------------------------------------------------------------- */

-- 0-1. 사용 열이 모두 보이는지 확인한다.
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_name IN ('employees', 'salary_history', 'projects')
ORDER BY table_name, ordinal_position;

-- 0-2. 재직 상태별 인원 (확인: 재직 65, 휴직 2, 퇴사 2)
SELECT employment_status, COUNT(*) AS emp_cnt
FROM employees
GROUP BY employment_status;


/* ---------------------------------------------------------------------
   STEP 1. GROUP BY vs Window — 결과 행 수가 다르다          (슬라이드 7·8)
   --------------------------------------------------------------------- */

-- 1-1. GROUP BY : 부서마다 한 행으로 요약된다.
SELECT department_id,
       COUNT(*)                      AS emp_cnt,
       ROUND(AVG(salary / 10000), 1) AS dept_avg_10k
FROM employees
WHERE employment_status = '재직'
GROUP BY department_id
ORDER BY department_id;

-- 1-2. Window : 직원 행은 그대로 두고, 부서 평균 열만 붙는다.
SELECT employee_id, first_name, department_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM employees
WHERE employment_status = '재직'
ORDER BY department_id, employee_id;

-- 1-3. 두 방식의 결과 행 수를 나란히 비교한다.
SELECT
  (SELECT COUNT(*) FROM (SELECT department_id
                         FROM employees
                         WHERE employment_status = '재직'
                         GROUP BY department_id) AS g)               AS group_by_rows,
  (SELECT COUNT(*) FROM (SELECT AVG(salary) OVER (PARTITION BY department_id)
                         FROM employees
                         WHERE employment_status = '재직') AS w)       AS window_rows;
/* 확인 포인트
   - window_rows = 65 : 재직자 수와 같다. 행이 줄지 않는다.
   - group_by_rows = 9 : 직원이 있는 부서 8개 + 부서 미배정(NULL) 1행
   - 1-2 결과 : 10번 부서 평균 613.3, 20번 부서 평균 435.0 */


/* ---------------------------------------------------------------------
   STEP 2. OVER() 와 PARTITION BY                          (슬라이드 14·15)
   --------------------------------------------------------------------- */
SELECT employee_id, first_name, department_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (), 1)                           AS overall_avg_10k,  -- 재직자 전체가 하나의 Window
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k,     -- 같은 부서끼리
       COUNT(*) OVER (PARTITION BY department_id)                      AS dept_cnt
FROM employees
WHERE employment_status = '재직'
ORDER BY department_id, salary_10k DESC, employee_id;
/* 확인 포인트
   - overall_avg_10k는 모든 행에서 512.5로 같다.
   - 10번 부서 dept_cnt 6, dept_avg_10k 613.3 */


/* ---------------------------------------------------------------------
   STEP 3. WHERE는 Window보다 먼저 실행된다                   (슬라이드 15·21)
   처리 순서: FROM → WHERE → GROUP BY → HAVING → Window → SELECT → ORDER BY
   --------------------------------------------------------------------- */

-- 3-1. 보고 싶은 4명을 WHERE로 먼저 거르면 → 4명만으로 부서 평균을 계산한다.
SELECT employee_id, department_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM employees
WHERE employee_id IN (100, 101, 102, 113)
ORDER BY employee_id;

-- 3-2. CTE에서 재직자 전체로 먼저 계산하고 → 바깥에서 4명만 고른다.
WITH w AS (
  SELECT employee_id, department_id,
         salary / 10000 AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
  FROM employees
  WHERE employment_status = '재직'      -- 계산 대상을 정하는 조건 → 안쪽(먼저)
)
SELECT *
FROM w
WHERE employee_id IN (100, 101, 102, 113)   -- 보여 줄 행을 고르는 조건 → 바깥(나중)
ORDER BY employee_id;
/* 확인 포인트
   - 3-1 : 10번 부서 평균 1075.0 (100·101 두 명뿐), 20번 590.0 (102·113 두 명뿐)
   - 3-2 : 10번 부서 평균 613.3, 20번 435.0 (부서 재직자 전체 기준)
   - "누구를 계산에 넣을지"는 안쪽 WHERE, "무엇을 보여 줄지"는 바깥 WHERE에 둔다. */


/* ---------------------------------------------------------------------
   STEP 4. OVER 안 ORDER BY = 계산 순서 / SELECT 끝 ORDER BY = 표시 순서
                                                              (슬라이드 16)
   --------------------------------------------------------------------- */

-- 4-1. 날짜 오름차순으로 이전 급여를 계산하고, 화면에는 최신순으로 보여 준다.
SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date ASC) AS prev_salary_10k
FROM salary_history
WHERE employee_id = 100
ORDER BY change_date DESC;

-- 4-2. 바깥 ORDER BY만 ASC로 바꿔 본다 → prev_salary_10k 값은 그대로다.
SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date ASC) AS prev_salary_10k
FROM salary_history
WHERE employee_id = 100
ORDER BY change_date ASC;

-- 4-3. OVER 안의 ORDER BY를 DESC로 바꿔 본다 → LAG가 '다음 해' 값을 가져온다.
SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date DESC) AS lag_desc_10k
FROM salary_history
WHERE employee_id = 100
ORDER BY change_date ASC;
/* 확인 포인트
   - 4-1·4-2 : 2025-01-01 행의 이전 급여는 1306 (2024년 급여)
   - 4-3     : 2025-01-01 행의 값이 1330 (2026년 급여)으로 바뀐다.
   - 계산 결과를 바꾸는 것은 OVER 안의 ORDER BY뿐이다. */


/* ---------------------------------------------------------------------
   STEP 5. ROW_NUMBER · RANK · DENSE_RANK — 동점 처리      (슬라이드 19)
   --------------------------------------------------------------------- */
SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS row_num,
       RANK()       OVER (ORDER BY salary DESC)              AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC)              AS dense_rnk
FROM employees
WHERE employment_status = '재직'
  AND department_id = 20
ORDER BY salary DESC, employee_id;
/* 확인 포인트 (420만 원 동점: 114 지민, 115 나윤)
   - ROW_NUMBER : 1, 2, 3, 4 ...  동점이어도 번호가 이어진다.
   - RANK       : 1, 2, 2, 4 ...  동점 다음 순위를 건너뛴다.
   - DENSE_RANK : 1, 2, 2, 3 ...  동점 다음 순위를 건너뛰지 않는다. */


/* ---------------------------------------------------------------------
   STEP 6. 보조 정렬 기준(tie-breaker)                         (슬라이드 20)
   --------------------------------------------------------------------- */
SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (ORDER BY salary DESC)              AS rn_no_tiebreaker,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS rn_tiebreaker
FROM employees
WHERE employment_status = '재직'
  AND department_id = 20
ORDER BY salary DESC, employee_id;
/* 확인 포인트
   - rn_no_tiebreaker : 114와 115 중 누가 2번인지 SQL이 보장하지 않는다.
     (지금은 같아 보여도 데이터·실행 계획이 바뀌면 달라질 수 있다.)
   - rn_tiebreaker    : employee_id 순으로 항상 114 → 115 로 확정된다.
   - 동점을 같은 순위로 두고 싶으면 RANK의 ORDER BY에는 employee_id를 넣지 않는다. */


/* ---------------------------------------------------------------------
   STEP 7. 그룹별 Top N — 계산 단계와 선택 단계를 나눈다      (슬라이드 21·22)
   --------------------------------------------------------------------- */

-- 7-1. (오류 확인) 주석을 풀고 실행해 본다.
--      ERROR: window functions are not allowed in WHERE
-- SELECT department_id, employee_id, salary
-- FROM employees
-- WHERE ROW_NUMBER() OVER (PARTITION BY department_id
--                          ORDER BY salary DESC, employee_id) <= 3;

-- 7-2. CTE : 안에서 순번 계산 → 바깥에서 rn <= 3 만 선택
WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM employees
  WHERE employment_status = '재직'
)
SELECT *
FROM ranked
WHERE rn <= 3
ORDER BY department_id, rn;

-- 7-3. 인라인 뷰(FROM 절 서브쿼리)로 써도 같다.
SELECT *
FROM (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM employees
  WHERE employment_status = '재직'
) AS ranked
WHERE rn <= 3
ORDER BY department_id, rn;

-- 7-4. ROW_NUMBER vs RANK : 3위 동점자가 있으면 결과 인원이 달라진다.
WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn,
         RANK()       OVER (PARTITION BY department_id
                            ORDER BY salary DESC)              AS rnk
  FROM employees
  WHERE employment_status = '재직'
)
SELECT *
FROM ranked
WHERE department_id IN (10, 70)
  AND (rn <= 3 OR rnk <= 3)
ORDER BY department_id, rn;
/* 확인 포인트
   - 10번 부서 : 110 태현·112 승민이 400만 원으로 3위 동점
   - 70번 부서 : 157 주아·160 정민이 460만 원으로 3위 동점
   - ROW_NUMBER 기준 상위 3명에는 112 승민, 160 정민이 빠진다 (rn = 4).
   - RANK 기준 3위까지에는 두 사람도 들어간다 (rnk = 3).
   - "상위 3명"인지 "3위까지 모두"인지 질문을 먼저 정해야 한다.
   ※ 참고: 퇴사자 158 도현(500만 원)을 포함하면 70번 부서 3위가 도현이 되어 이 동점은 사라진다. */


/* ---------------------------------------------------------------------
   STEP 8. LAG · LEAD — 정렬 순서상 앞뒤 행                    (슬라이드 23·24)
   hd는 같은 직원·같은 날짜의 이력이 없으므로(UNIQUE) change_date만으로 순서가 확정된다.
   --------------------------------------------------------------------- */

-- 8-1. 직원별 직전·다음 급여와 인상액 (+ 확인용 old_salary)
SELECT employee_id, change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000)  OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_10k,
       LEAD(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS next_10k,
       new_salary / 10000
         - LAG(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS raise_10k,
       old_salary / 10000 AS old_10k      -- 확인용: 테이블에 저장된 '변경 전 급여'
FROM salary_history
WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
ORDER BY employee_id, change_date;
/* 확인 포인트
   - 직전 이력이 있는 행에서는 prev_10k와 old_10k가 같다. → LAG 결과가 맞다는 증거
   - 직원의 첫 이력 행은 prev_10k가 NULL이지만 old_10k에는 값이 있다.
     LAG는 테이블에 있는 행만 볼 수 있기 때문이다. (예: 100번 2024-01-01 → old 1294)
   - 마지막 행은 다음 행이 없어 next_10k가 NULL이다. */

-- 8-2. PARTITION BY를 빼면? → 앞 직원의 급여가 '이전 급여'로 들어온다.
SELECT employee_id, change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date)              AS prev_ok,
       LAG(new_salary / 10000) OVER (ORDER BY employee_id, change_date) AS prev_wrong
FROM salary_history
WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
ORDER BY employee_id, change_date;
/* 확인 포인트
   - 각 직원의 첫 이력 행 : prev_ok = NULL, prev_wrong = 앞 직원의 마지막 급여
   - LAG는 '정확히 1년 전'이 아니라 '정렬상 바로 앞 행'이다. */


/* ---------------------------------------------------------------------
   STEP 9. 기본 프레임 — OVER에 ORDER BY가 있느냐 없느냐     (슬라이드 26·30)
   - ORDER BY 없음 : 프레임 = 파티션 전체                 → 부서 평균
   - ORDER BY 있음 : 프레임 = 첫 행 ~ 현재 행(+동점 행)    → 누적 평균
   --------------------------------------------------------------------- */
SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1)                 AS dept_avg_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id ORDER BY salary), 1) AS running_avg_10k
FROM employees
WHERE employment_status = '재직'
  AND department_id = 10
ORDER BY salary, employee_id;
/* 확인 포인트
   - dept_avg_10k는 모든 행이 613.3이다.
   - running_avg_10k는 행마다 다르고, 마지막 행에서야 613.3이 된다.
   - 급여 400인 110·112는 정렬값이 같은 동점(peer)이라 running_avg_10k가 같다(382.5).
   - "부서 평균"을 구하려다 OVER에 ORDER BY를 넣는 실수를 자주 한다. */


/* ---------------------------------------------------------------------
   STEP 10. 누적합 · 이동평균                                (슬라이드 27~29)
   --------------------------------------------------------------------- */

-- 10-1. 슬라이드와 같은 4개 프로젝트 (1·2·9·3)
SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg3_m
FROM projects
WHERE project_id IN (1, 2, 3, 9)
ORDER BY start_date, project_id;
/* 확인 포인트
   - 누적합   : 550 → 970 → 1220 → 1580
   - 이동평균 : 550.0 → 485.0 → 406.7 → 343.3
   - 앞쪽 행은 행이 부족해 있는 행만으로 평균한다. */

-- 10-2. 전체 15개 프로젝트로 다시 실행해 본다. (WHERE 제거)
SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg3_m
FROM projects
ORDER BY start_date, project_id;
/* 확인 포인트
   - 앞 4행은 10-1과 값이 같다. 1·2·9·3번이 시작일 순으로 처음 4건이기 때문이다.
   - 누적합·이동평균은 '앞 행'만 보므로 뒤에 행이 더 붙어도 앞 행의 값은 변하지 않는다.
   - 마지막 행의 누적합 5375 = 전체 예산 합계 */


/* ---------------------------------------------------------------------
   STEP 11. ROWS vs RANGE vs 프레임 생략                     (슬라이드 30·31)
   --------------------------------------------------------------------- */

-- 11-1. 연도(yr)는 CTE에서 먼저 만든다.
WITH p AS (
  SELECT project_id,
         EXTRACT(YEAR FROM start_date) AS yr,
         budget / 1000000              AS budget_m
  FROM projects
  WHERE project_id IN (1, 2, 3, 9)
)
SELECT project_id, yr, budget_m,
       SUM(budget_m) OVER (ORDER BY yr, project_id
                           ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_sum,
       SUM(budget_m) OVER (ORDER BY yr
                           RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_sum,
       SUM(budget_m) OVER (ORDER BY yr)                                       AS default_sum
FROM p
ORDER BY yr, project_id;
/* 확인 포인트
   - rows_sum    : 550 → 970 → 1330 → 1580   (한 행씩 누적)
   - range_sum   : 550 → 1580 → 1580 → 1580  (같은 연도 = 동점 행을 한꺼번에 포함)
   - default_sum : range_sum과 같다. 프레임을 생략하면 RANGE로 동작한다.
   - 행 단위 누적이 목적이면 ROWS를 쓰고, ORDER BY에 고유 ID를 더한다. */

-- 11-2. (오류 확인) SELECT의 별칭(yr)은 같은 SELECT의 OVER 안에서 쓸 수 없다.
--       ERROR: column "yr" does not exist
-- SELECT project_id, EXTRACT(YEAR FROM start_date) AS yr,
--        SUM(budget / 1000000) OVER (ORDER BY yr) AS total_m
-- FROM projects;
--       해결: 11-1처럼 CTE에서 yr를 먼저 만들거나,
--             OVER (ORDER BY EXTRACT(YEAR FROM start_date)) 처럼 식을 그대로 쓴다.


/* ---------------------------------------------------------------------
   부가 내용(최근 N일을 구하는 RANGE + INTERVAL 등)은 슬라이드 설명으로만 다루고
   실습하지 않는다.
   --------------------------------------------------------------------- */
