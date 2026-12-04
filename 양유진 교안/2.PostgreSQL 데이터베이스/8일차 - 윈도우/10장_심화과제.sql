/* =====================================================================
   10장. Window Function — 심화과제
   ---------------------------------------------------------------------
   실습 DB  : hd   (employees · salary_history · projects)
   사용 열   : employees      : employee_id, first_name, department_id, salary, employment_status
              salary_history : employee_id, change_date, new_salary
              projects       : project_id, start_date, budget
   대상     : 직원 관련 문제는 재직자만 사용한다. (employment_status = '재직', 65명)
              급여 이력은 재직자의 이력만 사용한다.
              WHERE employee_id IN (SELECT employee_id FROM employees
                                    WHERE employment_status = '재직')
   단위     : 급여는 / 10000 → 만원, 예산은 / 1000000 → 백만원

   기본과제와의 차이
   - 한 문제에 두 개 이상의 핵심 개념(GROUP BY + Window, LAG + Top N 등)을 함께 쓴다.
   - "왜 그런 결과가 나오는가"를 주석으로 설명하는 문항이 있다.

   작성 방법 : 각 문제의 "-- 작성:" 아래에 SQL, "설명:" 칸에 답을 쓴다.
   ===================================================================== */


/* ---------------------------------------------------------------------
   [심화 1] "상위 3명"과 "3위까지"는 다르다  — ROW_NUMBER vs RANK + Top N

   (a) 부서마다
       - ROW_NUMBER(급여 내림차순, employee_id) 기준 rn <= 3 인 인원 수
       - RANK(급여 내림차순) 기준 rnk <= 3 인 인원 수
       를 구하고, 두 인원 수가 다른 부서만 출력하시오.
       출력 열 : department_id, cnt_by_row_number, cnt_by_rank
       정렬    : department_id

   (b) RANK 기준에는 들어가지만 ROW_NUMBER 기준에서는 빠지는 직원을 출력하시오.
       출력 열 : department_id, employee_id, first_name, salary_10k, rn, rnk
       정렬    : department_id, employee_id

   확인값  : (a) 10번 부서 3명 vs 4명, 70번 부서 3명 vs 4명
             (b) 10번 112 승민 (400만 원), 70번 160 정민 (460만 원) — 둘 다 rn 4, rnk 3
   --------------------------------------------------------------------- */
-- 작성 (a):


-- 작성 (b):


/* 설명: 부서별 "급여 상위 3명 포상"을 한다면 어느 함수를 쓰겠는가? 이유는?

*/


/* ---------------------------------------------------------------------
   [심화 2] 부서별 급여 합계의 전사 비중  — GROUP BY 다음에 Window

   부서별로 재직 인원과 급여 합계를 구하고, 같은 결과에
   전사 급여 합계, 전사 대비 비중(%), 비중 순위를 함께 붙이시오.
   (힌트: CTE에서 부서별 합계를 먼저 만든 뒤, 그 결과에 Window 함수를 쓴다.)

   출력 열 : department_id, emp_cnt,
             dept_total_10k    (부서 급여 합계, 만원),
             company_total_10k (전사 급여 합계, 만원),
             share_pct         (dept_total_10k / company_total_10k × 100, 소수 첫째 자리),
             share_rank        (dept_total_10k가 큰 순서, 동점은 같은 순위)
   정렬    : share_rank, department_id
   확인값  : 10번 부서 3680, 20번 부서 2610, company_total_10k 33310
             share_rank 1위는 40번 부서(8650), 30·80번 부서는 2530 동점으로 공동 7위
             share_pct 합계는 약 100
   --------------------------------------------------------------------- */
-- 작성:


/* 설명: department_id가 NULL인 행이 결과에 나온다. 무엇을 뜻하는가?

*/


/* ---------------------------------------------------------------------
   [심화 3] 급여 변경 간격과 인상률  — LAG 해석

   재직자의 급여 변경 이력에서 직원별로 다음을 구하시오.

   출력 열 : employee_id, change_date,
             prev_change_date (직전 변경일),
             days_since_prev  (change_date - prev_change_date, 일 수),
             raise_pct        ((new_salary - 직전 new_salary) / 직전 new_salary × 100, 소수 둘째 자리),
             gap_note         (days_since_prev가 365보다 크면 '1년 초과', 아니면 NULL)
   정렬    : employee_id, change_date
   확인값  : 100번 직원 → 2025-01-01 행 days_since_prev 366, raise_pct 0.92, gap_note '1년 초과'
                          2026-01-01 행 days_since_prev 365, raise_pct 0.91, gap_note NULL
   --------------------------------------------------------------------- */
-- 작성:


/* 설명: 100번 직원의 2025-01-01 행은 왜 365가 아니라 366일인가?
         그래서 정확히 1년 간격인데도 '1년 초과'로 표시된다. 더 정확한 판정 조건은?
         이 결과가 "LAG = 정확히 1년 전 값이 아니다"와 어떻게 연결되는가?

*/


/* ---------------------------------------------------------------------
   [심화 4] 최근 변경 1건과 직전 대비 인상액  — 계산 순서 함정

   재직자마다 가장 최근 급여 변경 1건만 남기고, 그 행에 직전 급여와 인상액을 붙이시오.

   출력 열 : employee_id, change_date, salary_10k, prev_salary_10k, raise_10k
   정렬    : employee_id
   확인값  : 100번 직원 → 2026-01-01, 1330, 1318, 12

   아래 쿼리는 prev_salary_10k가 모두 NULL로 나온다. 왜 그런지 설명하고 바르게 고치시오.

   WITH latest AS (
     SELECT employee_id, change_date, new_salary,
            ROW_NUMBER() OVER (PARTITION BY employee_id
                               ORDER BY change_date DESC) AS rn
     FROM salary_history
     WHERE employee_id IN (SELECT employee_id FROM employees
                           WHERE employment_status = '재직')
   )
   SELECT employee_id, change_date,
          new_salary / 10000 AS salary_10k,
          LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                        ORDER BY change_date) AS prev_salary_10k
   FROM latest
   WHERE rn = 1;
   --------------------------------------------------------------------- */
-- 작성:


/* 설명: 위 쿼리가 NULL만 나오는 이유

*/


/* ---------------------------------------------------------------------
   [심화 5] ROWS · RANGE · GROUP BY 누적 비교

   (a) 프로젝트 단위로 시작 연도 순서 누적 예산을 두 가지로 구하시오.
       - rows_sum  : 연도, project_id 순으로 한 행씩 누적 (ROWS)
       - range_sum : 연도만 정렬 기준, 같은 연도는 함께 누적 (RANGE)
       출력 열 : project_id, yr, budget_m, rows_sum, range_sum
       정렬    : yr, project_id
       조건    : yr = EXTRACT(YEAR FROM start_date)

   (b) 연도별 예산 합계와 연도 누적 합계를 한 쿼리로 구하시오. (GROUP BY + Window)
       출력 열 : yr, year_total_m, cumulative_m
       정렬    : yr

   확인값  : (a) WHERE project_id IN (1, 2, 3, 9) 를 붙이면
                 rows_sum  550 → 970 → 1330 → 1580
                 range_sum 550 → 1580 → 1580 → 1580
             (b) 전체 프로젝트 기준
                 2024 : 550 / 550,   2025 : 1900 / 2450,
                 2026 : 2570 / 5020, 2027 : 355 / 5375
   --------------------------------------------------------------------- */
-- 작성 (a):


-- 작성 (b):


/* 설명: (a)를 전체 프로젝트로 실행했을 때의 range_sum과 (b)의 cumulative_m은 어떤 관계인가?

*/


/* ---------------------------------------------------------------------
   [심화 6] 버그 찾기  — 각 쿼리의 문제점을 쓰고 바르게 고치시오.
   --------------------------------------------------------------------- */

/* (6-1) 목적: 재직자 행마다 "부서 평균 급여"를 붙인다.
   SELECT employee_id, department_id, salary / 10000 AS salary_10k,
          AVG(salary / 10000) OVER (PARTITION BY department_id ORDER BY salary) AS dept_avg_10k
   FROM employees
   WHERE employment_status = '재직';

   문제점:
*/
-- 수정:


/* (6-2) 목적: 부서별 최고 급여자 1명을 구한다.
   SELECT department_id, employee_id, salary / 10000 AS salary_10k
   FROM employees
   WHERE employment_status = '재직'
     AND ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) = 1;

   문제점:
*/
-- 수정:


/* (6-3) 목적: 재직자별 직전 급여를 구한다.
   SELECT employee_id, change_date, new_salary / 10000 AS salary_10k,
          LAG(new_salary / 10000) OVER (ORDER BY change_date) AS prev_salary_10k
   FROM salary_history
   WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
   ORDER BY employee_id, change_date;

   문제점:
*/
-- 수정:


/* (6-4) 목적: 프로젝트를 연도 순으로 한 행씩 누적한다.
   SELECT project_id, EXTRACT(YEAR FROM start_date) AS yr, budget / 1000000 AS budget_m,
          SUM(budget / 1000000) OVER (ORDER BY yr) AS running_total_m
   FROM projects;

   문제점 (두 가지):
*/
-- 수정:
