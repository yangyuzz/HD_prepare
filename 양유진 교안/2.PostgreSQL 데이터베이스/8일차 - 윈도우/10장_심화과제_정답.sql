/* =====================================================================
   10장. Window Function — 심화과제 정답 및 해설
   (학생 배포용 아님)
   대상: 재직자(employment_status = '재직') / 단위: 만원·백만원
   ※ 참고: 퇴사·휴직 4명을 포함하면 전사 급여 합계가 33310 → 35260만 원이 되고,
     퇴사자 158 도현(500만 원)이 70번 부서 3위가 되어 심화 1의 70번 동점 차이는 사라진다.
   ===================================================================== */


/* ---------------------------------------------------------------------
   [심화 1] "상위 3명"과 "3위까지"는 다르다
   --------------------------------------------------------------------- */

-- (a) 두 기준의 인원 수가 다른 부서
WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn,
         RANK()       OVER (PARTITION BY department_id
                            ORDER BY salary DESC)              AS rnk
  FROM employees
  WHERE employment_status = '재직'
),
cnt AS (
  SELECT department_id,
         SUM(CASE WHEN rn  <= 3 THEN 1 ELSE 0 END) AS cnt_by_row_number,
         SUM(CASE WHEN rnk <= 3 THEN 1 ELSE 0 END) AS cnt_by_rank
  FROM ranked
  GROUP BY department_id
)
SELECT department_id, cnt_by_row_number, cnt_by_rank
FROM cnt
WHERE cnt_by_row_number <> cnt_by_rank
ORDER BY department_id;

-- (b) RANK 기준에만 들어가는 직원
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
SELECT department_id, employee_id, first_name, salary_10k, rn, rnk
FROM ranked
WHERE rnk <= 3
  AND rn  >  3
ORDER BY department_id, employee_id;
/* 해설
   - 10번 부서 110 태현·112 승민(400만 원), 70번 부서 157 주아·160 정민(460만 원)이
     각각 3위 동점이다. ROW_NUMBER는 employee_id 순서로 뒤 사람을 4번으로 밀어내고,
     RANK는 둘 다 3위로 둔다.
   - 포상처럼 동점자를 공정하게 다뤄야 하면 RANK(또는 DENSE_RANK)로 "3위까지"를 고른다.
     인원이 정확히 3명이어야 하면 ROW_NUMBER + 명시적 tie-breaker를 쓴다.
   - 어느 쪽이든 '질문이 무엇인지'를 먼저 정하는 것이 핵심이다. */


/* ---------------------------------------------------------------------
   [심화 2] 부서별 급여 합계의 전사 비중 — GROUP BY 다음에 Window
   --------------------------------------------------------------------- */
WITH dept AS (
  SELECT department_id,
         COUNT(*)              AS emp_cnt,
         SUM(salary / 10000)   AS dept_total_10k
  FROM employees
  WHERE employment_status = '재직'
  GROUP BY department_id
)
SELECT department_id, emp_cnt, dept_total_10k,
       SUM(dept_total_10k) OVER ()                                AS company_total_10k,
       ROUND(100.0 * dept_total_10k / SUM(dept_total_10k) OVER (), 1) AS share_pct,
       RANK() OVER (ORDER BY dept_total_10k DESC)                 AS share_rank
FROM dept
ORDER BY share_rank, department_id;
/* 해설
   - 1단계(CTE) : GROUP BY로 부서별 합계 행을 만든다.
     2단계        : 그 부서 행들에 Window 함수로 전사 합계·비중·순위를 붙인다.
   - department_id가 NULL인 행 = 부서 미배정 재직자 2명(167·168)의 합계다.
     GROUP BY는 NULL끼리 한 그룹으로 묶는다. 빼려면 WHERE department_id IS NOT NULL. */

-- (다른 풀이) 한 SELECT 안에서 쓰기
-- Window는 GROUP BY 다음에 계산되므로 집계 결과를 Window 함수의 인수로 쓸 수 있다.
SELECT department_id,
       COUNT(*)                                                 AS emp_cnt,
       SUM(salary / 10000)                                      AS dept_total_10k,
       SUM(SUM(salary / 10000)) OVER ()                         AS company_total_10k,
       ROUND(100.0 * SUM(salary / 10000) / SUM(SUM(salary / 10000)) OVER (), 1) AS share_pct,
       RANK() OVER (ORDER BY SUM(salary / 10000) DESC)          AS share_rank
FROM employees
WHERE employment_status = '재직'
GROUP BY department_id
ORDER BY share_rank, department_id;


/* ---------------------------------------------------------------------
   [심화 3] 급여 변경 간격과 인상률 — LAG 해석
   --------------------------------------------------------------------- */
WITH h AS (
  SELECT employee_id, change_date, new_salary,
         LAG(change_date) OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_change_date,
         LAG(new_salary)  OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_salary
  FROM salary_history
  WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
)
SELECT employee_id, change_date, prev_change_date,
       change_date - prev_change_date                              AS days_since_prev,
       ROUND(100.0 * (new_salary - prev_salary) / prev_salary, 2) AS raise_pct,
       CASE WHEN change_date - prev_change_date > 365 THEN '1년 초과' END AS gap_note
FROM h
ORDER BY employee_id, change_date;
/* 해설
   - date - date 는 일 수(정수)다.
   - 2024년은 윤년이라 2024-01-01 → 2025-01-01 은 366일이다.
     그래서 정확히 1년 간격인데도 "> 365" 조건에 걸려 '1년 초과'로 표시된다.
     (hd의 2024→2025 이력은 모두 이 경우에 해당한다.)
     달력 기준 1년을 판정하려면 아래처럼 쓰는 편이 정확하다.
       CASE WHEN change_date > prev_change_date + INTERVAL '1 year' THEN '1년 초과' END
   - LAG는 "정확히 1년 전"이 아니라 "정렬상 바로 앞 행"을 가져오므로,
     기간 비교가 목적이면 days_since_prev처럼 실제 간격을 함께 확인해야 한다. */


/* ---------------------------------------------------------------------
   [심화 4] 최근 변경 1건과 직전 대비 인상액 — 계산 순서 함정
   --------------------------------------------------------------------- */
WITH h AS (
  SELECT employee_id, change_date,
         new_salary / 10000 AS salary_10k,
         LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                       ORDER BY change_date)      AS prev_salary_10k,
         ROW_NUMBER()            OVER (PARTITION BY employee_id
                                       ORDER BY change_date DESC) AS rn
  FROM salary_history
  WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
)
SELECT employee_id, change_date, salary_10k, prev_salary_10k,
       salary_10k - prev_salary_10k AS raise_10k
FROM h
WHERE rn = 1
ORDER BY employee_id;
/* 해설
   - 문제의 쿼리는 WHERE rn = 1 로 직원마다 1행만 남긴 "뒤에" LAG를 계산한다.
     WHERE가 Window보다 먼저 실행되므로, LAG가 볼 수 있는 행이 직원당 1행뿐이라
     직전 행이 없어 모두 NULL이 된다.
   - 고친 쿼리는 같은 단계(CTE 안)에서 LAG와 ROW_NUMBER를 함께 계산해
     전체 이력을 본 상태로 직전 값을 구한 뒤, 바깥에서 rn = 1만 남긴다.
   - 이력이 1건뿐인 재직자(113·116)는 고친 쿼리에서도 prev가 NULL이다.
   - 원칙: "계산은 전체 행으로 먼저, 선택은 나중에" */


/* ---------------------------------------------------------------------
   [심화 5] ROWS · RANGE · GROUP BY 누적 비교
   --------------------------------------------------------------------- */

-- (a) 프로젝트 단위 누적
WITH p AS (
  SELECT project_id,
         EXTRACT(YEAR FROM start_date) AS yr,
         budget / 1000000              AS budget_m
  FROM projects
)
SELECT project_id, yr, budget_m,
       SUM(budget_m) OVER (ORDER BY yr, project_id
                           ROWS  BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_sum,
       SUM(budget_m) OVER (ORDER BY yr
                           RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_sum
FROM p
ORDER BY yr, project_id;
/* yr는 SELECT 별칭이라 같은 SELECT의 OVER 안에서 쓸 수 없다.
   그래서 CTE에서 먼저 yr 열을 만든다.
   (또는 OVER (ORDER BY EXTRACT(YEAR FROM start_date)) 처럼 식을 그대로 쓴다.) */

-- (b) 연도별 합계 + 연도 누적 (GROUP BY + Window)
WITH y AS (
  SELECT EXTRACT(YEAR FROM start_date) AS yr,
         SUM(budget / 1000000)         AS year_total_m
  FROM projects
  GROUP BY EXTRACT(YEAR FROM start_date)
)
SELECT yr, year_total_m,
       SUM(year_total_m) OVER (ORDER BY yr) AS cumulative_m
FROM y
ORDER BY yr;
/* 해설
   - (a)의 range_sum은 같은 연도 행을 한꺼번에 포함하므로,
     각 행의 값 = 그 연도 마지막까지의 누적 = (b)의 cumulative_m 과 같다.
     (예: 2025년 프로젝트 5건의 range_sum은 모두 2450)
   - 즉 RANGE 누적은 "연도별로 묶어 누적한 값"을 프로젝트 행마다 반복해 보여 주는 것이다.
   - (b)는 GROUP BY 후 연도가 겹치지 않으므로 ROWS든 RANGE든 결과가 같다. */


/* ---------------------------------------------------------------------
   [심화 6] 버그 찾기
   --------------------------------------------------------------------- */

/* (6-1) 문제점: OVER 안에 ORDER BY가 있어 기본 프레임이 '첫 행 ~ 현재 행(+동점)'이 된다.
         부서 평균이 아니라 급여 순 누적 평균이 나온다. 마지막 행만 부서 평균과 같다. */
SELECT employee_id, department_id, salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM employees
WHERE employment_status = '재직';

/* (6-2) 문제점: Window 함수는 WHERE에서 쓸 수 없다.
         (ERROR: window functions are not allowed in WHERE)
         WHERE는 Window보다 먼저 실행되기 때문이다. CTE에서 계산 후 바깥에서 거른다.
         재직 조건은 계산 대상이므로 CTE 안쪽에 그대로 둔다. */
WITH ranked AS (
  SELECT department_id, employee_id, salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM employees
  WHERE employment_status = '재직'
)
SELECT department_id, employee_id, salary_10k
FROM ranked
WHERE rn = 1;

/* (6-3) 문제점: PARTITION BY employee_id가 없어 전체 이력을 날짜순 한 줄로 세운다.
         다른 직원의 급여가 '직전 급여'로 들어온다. */
SELECT employee_id, change_date, new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date) AS prev_salary_10k
FROM salary_history
WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
ORDER BY employee_id, change_date;

/* (6-4) 문제점 1: yr는 같은 SELECT의 별칭이라 OVER 안에서 쓸 수 없다. (ERROR: column "yr" does not exist)
         문제점 2: 프레임을 생략하면 RANGE로 동작해 같은 연도 프로젝트가 한꺼번에 누적된다.
                   '한 행씩' 누적하려면 ROWS + 고유 ID 보조 정렬이 필요하다. */
SELECT project_id, EXTRACT(YEAR FROM start_date) AS yr, budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (ORDER BY EXTRACT(YEAR FROM start_date), project_id
                                   ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_m
FROM projects
ORDER BY yr, project_id;
