/* =====================================================================
   10장. Window Function — 기본과제 정답 및 해설
   (학생 배포용 아님)
   대상: 재직자(employment_status = '재직') / 단위: 만원·백만원
   ※ 참고: 퇴사·휴직 4명을 포함하면 전체 평균이 512.5 → 511.0만 원이 되고,
     30·40·50·70번 부서 평균이 달라진다. (10·20번 부서는 같다.)
   ===================================================================== */


-- [문제 1] 전체 평균과 비교하기 — OVER()
SELECT employee_id, first_name,
       salary / 10000                                  AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (), 1)           AS overall_avg_10k,
       salary / 10000 - ROUND(AVG(salary / 10000) OVER (), 1) AS diff_10k
FROM employees
WHERE employment_status = '재직'
ORDER BY diff_10k DESC, employee_id;
/* 해설
   - OVER()가 비어 있으면 WHERE를 통과한 행 전체(재직자 65명)가 하나의 Window가 된다.
   - GROUP BY가 없으므로 65행이 그대로 남는다.
   - SELECT 끝 ORDER BY에서는 별칭(diff_10k)을 쓸 수 있다. */


-- [문제 2] 부서 평균과 부서 인원 붙이기 — PARTITION BY
SELECT employee_id, first_name, department_id,
       salary / 10000                                                  AS salary_10k,
       COUNT(*) OVER (PARTITION BY department_id)                      AS dept_cnt,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM employees
WHERE employment_status = '재직'
ORDER BY department_id, salary_10k DESC, employee_id;
/* 해설
   - PARTITION BY는 GROUP BY처럼 묶지만 행 수를 줄이지 않는다.
   - 부서 평균이 목적이므로 OVER 안에 ORDER BY를 넣지 않는다.
     (ORDER BY를 넣으면 기본 프레임이 '첫 행~현재 행'이 되어 누적 평균이 된다.)
   - 30번 부서는 휴직자 1명(120 재현)이 빠져 5명이다. */


-- [문제 3] 부서 평균보다 급여가 높은 직원 — Window + CTE
WITH w AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000                                                  AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
  FROM employees
  WHERE employment_status = '재직'
)
SELECT department_id, employee_id, first_name, salary_10k, dept_avg_10k
FROM w
WHERE salary_10k > dept_avg_10k
ORDER BY department_id, salary_10k DESC;
/* 해설
   - Window 함수는 WHERE 이후에 계산되므로 WHERE에서 바로 쓸 수 없다.
   - CTE(또는 인라인 뷰)에서 계산 → 바깥 SELECT에서 거른다.
   - 재직 조건은 '계산 대상'이므로 CTE 안쪽 WHERE에 둔다. */

-- (다른 풀이) 인라인 뷰
SELECT department_id, employee_id, first_name, salary_10k, dept_avg_10k
FROM (
  SELECT department_id, employee_id, first_name,
         salary / 10000                                                  AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
  FROM employees
  WHERE employment_status = '재직'
) AS w
WHERE salary_10k > dept_avg_10k
ORDER BY department_id, salary_10k DESC;


-- [문제 4] 부서 안 급여 순위 3종 비교
SELECT department_id, employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC, employee_id) AS row_num,
       RANK()       OVER (PARTITION BY department_id ORDER BY salary DESC)              AS rnk,
       DENSE_RANK() OVER (PARTITION BY department_id ORDER BY salary DESC)              AS dense_rnk
FROM employees
WHERE employment_status = '재직'
ORDER BY department_id, row_num;
/* 해설
   - ROW_NUMBER에만 보조 정렬 기준(employee_id)을 넣는다.
   - RANK · DENSE_RANK에 employee_id를 넣으면 동점이 깨져 같은 순위가 사라진다.
   - SELECT 끝 ORDER BY에서는 Window 결과 별칭(row_num)도 쓸 수 있다. */


-- [문제 5] 부서별 급여 상위 2명 — Top N
WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM employees
  WHERE employment_status = '재직'
)
SELECT department_id, employee_id, first_name, salary_10k, rn
FROM ranked
WHERE rn <= 2
ORDER BY department_id, rn;
/* 해설
   - 1단계(CTE) : 순번 계산 / 2단계(바깥) : rn <= 2 선택
   - "정확히 2명"이므로 ROW_NUMBER + tie-breaker가 맞다.
     "2위까지 동점자 모두"라면 RANK를 쓴다. (심화과제 1 참고)
   - 부서 미배정 직원 2명(167·168)은 NULL 부서 하나의 파티션으로 결과 끝에 나온다. */


-- [문제 6] 직전 급여와 인상액 — LAG
SELECT employee_id, change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date) AS prev_salary_10k,
       new_salary / 10000
         - LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                         ORDER BY change_date) AS raise_10k,
       old_salary / 10000 AS old_10k
FROM salary_history
WHERE employee_id IN (SELECT employee_id FROM employees WHERE employment_status = '재직')
ORDER BY employee_id, change_date;
/* 해설
   - PARTITION BY employee_id가 없으면 앞 직원의 마지막 급여가 '직전 급여'로 들어온다.
   - 각 직원의 첫 이력은 직전 행이 없으므로 prev와 raise가 NULL이다.
     old_10k에는 값이 있는데, LAG는 테이블에 있는 행만 볼 수 있기 때문이다.
   - 첫 행을 빼면 prev_salary_10k = old_10k → LAG 결과가 맞다는 확인이 된다.
   - hd는 같은 직원·같은 날짜의 이력이 없으므로(UNIQUE) change_date만으로 순서가 확정된다. */


-- [문제 7] 프로젝트 누적 예산 — 누적합 (ROWS)
SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_total_m
FROM projects
ORDER BY start_date, project_id;
/* 해설
   - ROWS를 생략하면 기본 프레임(RANGE)이 되어 정렬값이 같은 행이 한꺼번에 더해진다.
     (hd는 시작일이 겹치는 프로젝트가 없어 지금은 결과가 같지만, 습관적으로 ROWS를 지정한다.)
   - 누적합은 앞 행만 보므로 1·2·9·3번만 골라 실행해도 앞 4행 값은 같다. */


-- [문제 8] 최근 3개 프로젝트 이동평균
SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg3_m
FROM projects
ORDER BY start_date, project_id;
/* 해설
   - 2 PRECEDING ~ CURRENT ROW = 직전 2행 + 현재 행 = 최대 3행
   - 첫 행과 둘째 행은 앞 행이 부족해 1행·2행만으로 평균한다. */



/* =====================================================================
   개념 문제 정답
   ===================================================================== */

/* [개념 1]
   GROUP BY는 부서마다 한 행으로 요약하고, Window 함수는 직원 행을 그대로 둔 채
   부서 평균 열만 붙이므로 (A)는 9행(부서 8개 + 미배정), (B)는 65행이 나온다.
*/

/* [개념 2]
            salary | ROW_NUMBER | RANK | DENSE_RANK
            -------+------------+------+-----------
              900  |     1      |  1   |     1
              700  |     2      |  2   |     2
              700  |     3      |  2   |     2
              500  |     4      |  4   |     3
   (700 두 명 중 누가 ROW_NUMBER 2번인지는 보조 정렬 기준이 없으면 보장되지 않는다.)
*/

/* [개념 3]
   (ㄱ) OVER 안 ORDER BY : LAG가 '이전 행'을 찾을 계산 순서 (날짜 오름차순)
   (ㄴ) SELECT 끝 ORDER BY : 계산이 끝난 결과를 화면에 보여 주는 순서 (최신순)
   (ㄴ)을 바꿔도 prev 값은 바뀌지 않는다.
*/

/* [개념 4]
   이유 : 프레임을 생략하면 RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW로 동작한다.
          RANGE의 CURRENT ROW는 정렬값이 같은 동점 행(같은 연도)까지 포함한다.
   고치는 방법 : 한 행씩 누적하려면 ROWS 프레임을 지정하고 ORDER BY에 고유 ID를 더한다.
          SUM(budget) OVER (ORDER BY EXTRACT(YEAR FROM start_date), project_id
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
*/
