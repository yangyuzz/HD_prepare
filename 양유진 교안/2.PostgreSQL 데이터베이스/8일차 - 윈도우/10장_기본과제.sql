/* =====================================================================
   10장. Window Function — 기본과제
   ---------------------------------------------------------------------
   실습 DB  : hd   (employees · salary_history · projects)
   사용 열   : employees      : employee_id, first_name, department_id, salary, employment_status
              salary_history : employee_id, change_date, old_salary, new_salary
              projects       : project_id, start_date, budget
   대상     : 직원 관련 문제는 재직자만 사용한다. (employment_status = '재직', 65명)
              급여 이력은 재직자의 이력만 사용한다.
              WHERE employee_id IN (SELECT employee_id FROM employees
                                    WHERE employment_status = '재직')
   단위     : 급여는 / 10000 → 만원, 예산은 / 1000000 → 백만원
   범위     : 핵심 개념만 다룬다. (OVER · PARTITION BY · ORDER BY · 순위 함수 ·
              Top N · LAG/LEAD · 누적합 · 이동평균)

   작성 방법
   1) 각 문제의 "-- 작성:" 아래에 SQL을 쓴다.
   2) "출력 열"과 "정렬" 조건을 그대로 맞춘다.
   3) "확인값"이 있는 문제는 실행 결과가 확인값과 같은지 꼭 확인한다.
   4) 개념 문제는 주석 안에 답을 적는다.
   ===================================================================== */


/* ---------------------------------------------------------------------
   [문제 1] 전체 평균과 비교하기  — OVER()
   재직자의 급여 옆에 재직자 전체 평균 급여를 붙이고,
   개인 급여가 전체 평균보다 얼마나 높은지(낮은지) 계산하시오.

   출력 열 : employee_id, first_name,
             salary_10k      (salary / 10000),
             overall_avg_10k (전체 평균, 소수 첫째 자리 반올림),
             diff_10k        (salary_10k - overall_avg_10k)
   정렬    : diff_10k 내림차순, employee_id 오름차순
   확인값  : 결과 65행, overall_avg_10k는 모든 행에서 512.5
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 2] 부서 평균과 부서 인원 붙이기  — PARTITION BY
   직원 행을 유지한 채, 같은 부서의 재직 인원 수와 평균 급여를 붙이시오.

   출력 열 : employee_id, first_name, department_id, salary_10k,
             dept_cnt     (부서 인원 수),
             dept_avg_10k (부서 평균 급여, 소수 첫째 자리 반올림)
   정렬    : department_id 오름차순, salary_10k 내림차순, employee_id 오름차순
   확인값  : 10번 부서 → dept_cnt 6, dept_avg_10k 613.3
             20번 부서 → dept_cnt 6, dept_avg_10k 435.0
             30번 부서 → dept_cnt 5, dept_avg_10k 506.0
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 3] 부서 평균보다 급여가 높은 직원  — Window + CTE
   자기 부서 평균보다 급여가 높은 재직자만 출력하시오.
   (Window 함수의 결과는 같은 SELECT의 WHERE에서 바로 쓸 수 없다.)

   출력 열 : department_id, employee_id, first_name, salary_10k, dept_avg_10k
   정렬    : department_id 오름차순, salary_10k 내림차순
   확인값  : 10번 부서 → 100(민수), 101(서연) 두 명
             20번 부서 → 102(지훈) 한 명
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 4] 부서 안 급여 순위 3종 비교  — ROW_NUMBER · RANK · DENSE_RANK
   부서마다 급여가 높은 순서로 세 가지 순위를 매기시오.
   ROW_NUMBER는 급여가 같으면 employee_id가 작은 직원이 앞서도록 한다.

   출력 열 : department_id, employee_id, first_name, salary_10k,
             row_num, rnk, dense_rnk
   정렬    : department_id 오름차순, row_num 오름차순
   확인값  : 20번 부서 114(지민)·115(나윤) → row_num 2·3, rnk 2·2, dense_rnk 2·2
             20번 부서 113(유진)           → row_num 4,   rnk 4,   dense_rnk 3
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 5] 부서별 급여 상위 2명  — Top N
   부서마다 급여가 높은 재직자 2명만 출력하시오.
   급여가 같으면 employee_id가 작은 직원을 앞에 둔다.

   출력 열 : department_id, employee_id, first_name, salary_10k, rn
   정렬    : department_id 오름차순, rn 오름차순
   확인값  : 10번 부서 → 100(민수), 101(서연)
             20번 부서 → 102(지훈), 114(지민)
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 6] 직전 급여와 인상액  — LAG
   재직자의 급여 변경 이력에서 직원별로 직전 급여와 인상액을 구하시오.
   (직원별로 따로 계산해야 한다.)

   출력 열 : employee_id, change_date,
             salary_10k      (new_salary / 10000),
             prev_salary_10k (직전 급여, 만원),
             raise_10k       (salary_10k - prev_salary_10k),
             old_10k         (old_salary / 10000, 확인용)
   정렬    : employee_id, change_date 오름차순
   확인값  : 100번 직원 → 2024-01-01 행 prev NULL,
                          2025-01-01 행 prev 1306 · raise 12,
                          2026-01-01 행 prev 1318 · raise 12
             직원의 첫 이력 행을 빼면 prev_salary_10k와 old_10k가 모두 같아야 한다.
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 7] 프로젝트 누적 예산  — 누적합
   프로젝트를 시작일 순서로 놓고, 첫 프로젝트부터 현재 프로젝트까지의 누적 예산을 구하시오.
   - 시작일이 같으면 project_id 순서로 한 행씩 누적한다. (ROWS 사용)

   출력 열 : project_id, start_date, budget_m (budget / 1000000), running_total_m
   정렬    : start_date, project_id 오름차순
   확인값  : 앞 4행(1·2·9·3번) running_total_m = 550 → 970 → 1220 → 1580
             마지막 행 running_total_m = 5375 (전체 15건)
   --------------------------------------------------------------------- */
-- 작성:



/* ---------------------------------------------------------------------
   [문제 8] 최근 3개 프로젝트 이동평균  — 이동평균
   시작일 순서로 현재 프로젝트를 포함한 최근 3개 프로젝트의 평균 예산을 구하시오.

   출력 열 : project_id, start_date, budget_m,
             moving_avg3_m (소수 첫째 자리 반올림)
   정렬    : start_date, project_id 오름차순
   확인값  : 앞 4행 moving_avg3_m = 550.0 → 485.0 → 406.7 → 343.3
   --------------------------------------------------------------------- */
-- 작성:




/* =====================================================================
   개념 문제 — 주석 안에 답을 쓴다.
   ===================================================================== */

/* [개념 1] 아래 두 쿼리를 실행하면 결과 행 수가 다르다. 이유를 한 문장으로 쓰시오.
   (A) SELECT department_id, AVG(salary) FROM employees
       WHERE employment_status = '재직' GROUP BY department_id;
   (B) SELECT department_id, AVG(salary) OVER (PARTITION BY department_id) FROM employees
       WHERE employment_status = '재직';

   답:
*/

/* [개념 2] 급여가 900, 700, 700, 500 인 네 명이 있다.
   ORDER BY salary DESC 로 순위를 매길 때 빈칸을 채우시오.

            salary | ROW_NUMBER | RANK | DENSE_RANK
            -------+------------+------+-----------
              900  |            |      |
              700  |            |      |
              700  |            |      |
              500  |            |      |
*/

/* [개념 3] 아래 쿼리에서 두 ORDER BY는 각각 무엇을 정하는가?
   SELECT change_date, new_salary,
          LAG(new_salary) OVER (PARTITION BY employee_id ORDER BY change_date) AS prev  -- (ㄱ)
   FROM salary_history
   WHERE employee_id = 100
   ORDER BY change_date DESC;                                                          -- (ㄴ)

   (ㄱ):
   (ㄴ):
*/

/* [개념 4] 누적합을 SUM(budget) OVER (ORDER BY EXTRACT(YEAR FROM start_date)) 로 쓰면
   같은 연도에 시작한 프로젝트들의 누적값이 모두 같게 나온다. 이유와 고치는 방법을 쓰시오.

   이유:
   고치는 방법:
*/
