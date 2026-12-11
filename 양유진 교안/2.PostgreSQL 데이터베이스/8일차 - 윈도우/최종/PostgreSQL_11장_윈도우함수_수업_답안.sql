-- PostgreSQL 11장 | Window Function | 수업 모범답안
-- 교안: PostgreSQL_11장_윈도우함수.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 모든 SQL은 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 직원 관련 계산은 재직자 65명(employment_status = '재직') 기준입니다. 단위: 급여 / 10000 = 만원, 예산 / 1000000 = 백만원
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 8개는 SELECT부터 직접 작성하세요.
-- 빈칸 예제 10개 중 함께 채우기 6개를 먼저 풉니다. 선택 참고 4개는 필요한 경우 활용하세요.
-- 교안 각 쪽 아래의 "수업 SQL에서 찾기" 번호를 Ctrl+F로 검색하면 해당 문항으로 이동합니다.
-- 교안 32쪽(최근 N개 행과 최근 N일)은 부가 내용이라 실습 문항이 없습니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 65 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 WHERE(재직 조건) → PARTITION BY → OVER 안 ORDER BY → 프레임 순서로 다시 확인합니다.
-- 5) 윈도우 함수는 오류 없이 실행되어도 값이 틀릴 수 있습니다. 행 수뿐 아니라 값도 꼭 비교하세요.
-- 6) WITH 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 07쪽 | Window 계산은 개별 행을 유지한다
-- [예제 01] 부서 평균을 각 직원 행 옆에 붙이기 | 함께 채우기
-- 수업 진행: 교안 07쪽
-- 교안 설명: 6~7쪽
-- 문제: 10번 부서 재직 직원 6명의 사번·이름·급여(만원)와 부서 평균 급여(만원)를 함께 조회한다.

-- 빈칸 정답(위에서부터): OVER / PARTITION BY

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 10
ORDER BY employee_id;

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | salary_10k | dept_avg_10k
-- 100 | 민수 | 1330 | 613.3
-- 101 | 서연 | 820 | 613.3
-- 109 | 예린 | 390 | 613.3
-- 110 | 태현 | 400 | 613.3
-- 111 | 다은 | 340 | 613.3
-- 112 | 승민 | 400 | 613.3

-- 원본 6행 → 결과도 6행입니다. 모든 행에 같은 부서 평균 613.3이 붙습니다.

-- -----------------------------------------------------------------------------

-- 교안 08쪽 | GROUP BY와 Window Function의 차이
-- [예제 02] 같은 계산을 GROUP BY로 하면? | 함께 채우기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: 10번·20번 부서 재직 직원의 부서별 직원 수와 평균 급여(만원)를 GROUP BY로 구한다.

-- 빈칸 정답(위에서부터): GROUP BY

SELECT department_id, COUNT(*) AS 직원수,
       ROUND(AVG(salary / 10000), 1) AS 평균급여_만원
FROM public.employees
WHERE employment_status = '재직'
  AND department_id IN (10, 20)
GROUP BY department_id
ORDER BY department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | 직원수 | 평균급여_만원
-- 10 | 6 | 613.3
-- 20 | 6 | 435.0

-- GROUP BY는 부서 2개 → 2행으로 요약되어 직원 행이 사라집니다.
-- 핵심 실습 01의 윈도우 함수는 직원 행을 그대로 두고 평균 열만 더합니다.

-- -----------------------------------------------------------------------------

-- [핵심 실습 01] 재직자 전체에 부서 평균 붙이기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 7~8쪽
-- 문제: 재직 직원 전체의 사번·이름·부서번호·급여(만원)와 소속 부서 평균 급여(만원, 소수 첫째 자리)를 조회하시오.
--       부서번호, 사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, department_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
FROM public.employees
WHERE employment_status = '재직'
ORDER BY department_id, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 65행인지, 열이 employee_id | first_name | department_id | salary_10k | dept_avg_10k 순서인지 확인하세요.
-- ② 65행이면 맞습니다. 재직자 65명이 한 명도 줄지 않고 모두 나옵니다.
-- ③ 10번 부서 행은 모두 613.3, 20번 부서 행은 모두 435.0이면 맞습니다.
-- ④ 맨 아래 부서번호가 NULL인 2명(167, 168번)은 "부서 없음"끼리 하나의 파티션으로 평균이 계산됩니다.

-- 예상 실행 결과 | 총 65행 (처음 6행 표시)
-- employee_id | first_name | department_id | salary_10k | dept_avg_10k
-- 100 | 민수 | 10 | 1330 | 613.3
-- 101 | 서연 | 10 | 820 | 613.3
-- 109 | 예린 | 10 | 390 | 613.3
-- 110 | 태현 | 10 | 400 | 613.3
-- 111 | 다은 | 10 | 340 | 613.3
-- 112 | 승민 | 10 | 400 | 613.3

-- -----------------------------------------------------------------------------

-- 교안 14쪽 | OVER()가 비어 있으면
-- [핵심 실습 02] OVER()로 전체 평균 붙이기
-- 수업 진행: 교안 14쪽
-- 교안 설명: 12, 14쪽
-- 문제: 재직 직원의 사번·이름·급여(만원)와 재직자 전체 평균 급여(만원, 소수 첫째 자리)를 함께 조회하시오.
--       사번 순으로 처음 4명만 표시하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (), 1) AS overall_avg_10k
FROM public.employees
WHERE employment_status = '재직'
ORDER BY employee_id
LIMIT 4;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지, 열이 employee_id | first_name | salary_10k | overall_avg_10k 순서인지 확인하세요.
-- ② overall_avg_10k가 4행 모두 512.5이면 교안 14쪽과 같습니다.
-- ③ 511.0이 나오면 WHERE employment_status = '재직'을 빠뜨린 것입니다. (퇴사·휴직 4명 포함)

-- 예상 실행 결과 | 총 4행
-- employee_id | first_name | salary_10k | overall_avg_10k
-- 100 | 민수 | 1330 | 512.5
-- 101 | 서연 | 820 | 512.5
-- 102 | 지훈 | 800 | 512.5
-- 103 | 수빈 | 780 | 512.5

-- -----------------------------------------------------------------------------

-- 교안 15쪽 | PARTITION BY: 부서별 계산
-- [핵심 실습 03] 우리 부서 평균보다 급여가 높은 직원
-- 수업 진행: 교안 15쪽
-- 교안 설명: 5, 15, 35쪽
-- 문제: WITH 안에서 재직 직원마다 부서 평균 급여(만원)를 붙인 뒤,
--       바깥 SELECT에서 급여가 부서 평균보다 높은 직원만 부서번호·사번 순으로 조회하시오.

-- 모범답안

WITH w AS (
  SELECT employee_id, first_name, department_id,
         salary / 10000 AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT *
FROM w
WHERE salary_10k > dept_avg_10k
ORDER BY department_id, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 25행인지, 열이 employee_id | first_name | department_id | salary_10k | dept_avg_10k 순서인지 확인하세요.
-- ② 25행이 나오고, 10번 부서에서는 100번 민수(1330)와 101번 서연(820)만 나오면 맞습니다. (부서 평균 613.3)
-- ③ 윈도우 결과(dept_avg_10k)는 같은 SELECT의 WHERE에서 바로 쓸 수 없어서 WITH로 한 번 감쌌습니다.

-- 예상 실행 결과 | 총 25행 (처음 6행 표시)
-- employee_id | first_name | department_id | salary_10k | dept_avg_10k
-- 100 | 민수 | 10 | 1330 | 613.3
-- 101 | 서연 | 10 | 820 | 613.3
-- 102 | 지훈 | 20 | 800 | 435.0
-- 103 | 수빈 | 30 | 780 | 506.0
-- 104 | 현우 | 40 | 800 | 576.7
-- 123 | 시우 | 40 | 590 | 576.7

-- 다른 풀이: GROUP BY로 부서 평균을 먼저 구해 JOIN할 수도 있습니다. (결과 같음)
-- WITH a AS (SELECT department_id, ROUND(AVG(salary / 10000), 1) AS dept_avg_10k
--            FROM public.employees WHERE employment_status = '재직' GROUP BY department_id)
-- SELECT e.employee_id, e.first_name, e.department_id, e.salary / 10000 AS salary_10k, a.dept_avg_10k
-- FROM public.employees e JOIN a ON e.department_id = a.department_id
-- WHERE e.employment_status = '재직' AND e.salary / 10000 > a.dept_avg_10k
-- ORDER BY e.department_id, e.employee_id;
-- 단, 이 방법은 부서가 NULL인 직원이 JOIN에서 빠집니다. (윈도우 풀이는 NULL 부서도 하나의 파티션으로 계산)
-- 이번 데이터에서는 부서 없는 두 직원의 급여가 같아(220) 평균보다 높은 사람이 없으므로 두 풀이 모두 25행입니다.

-- -----------------------------------------------------------------------------

-- [예제 03] 재직 조건을 바깥에 두면 평균이 달라진다 | 선택 참고
-- 수업 진행: 교안 15쪽
-- 교안 설명: 15쪽
-- 문제: 30번 부서 평균을 계산할 때 재직 조건을 WITH 안이 아니라 바깥 WHERE에 두면 어떻게 달라지는지 본다.
--       (30번 부서에는 휴직 직원 120번이 있다.)

-- 빈칸 정답(위에서부터): '재직'

WITH w AS (
  SELECT employee_id, department_id, employment_status,
         salary / 10000 AS salary_10k,
         ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k
  FROM public.employees
)
SELECT *
FROM w
WHERE department_id = 30
  AND employment_status = '재직'
ORDER BY employee_id;

-- 예상 실행 결과 | 총 5행
-- employee_id | department_id | employment_status | salary_10k | dept_avg_10k
-- 103 | 30 | 재직 | 780 | 486.7
-- 118 | 30 | 재직 | 460 | 486.7
-- 119 | 30 | 재직 | 470 | 486.7
-- 121 | 30 | 재직 | 410 | 486.7
-- 122 | 30 | 재직 | 410 | 486.7

-- 휴직자 120번까지 평균에 들어가 486.7이 됩니다. 재직자만으로 계산하면 506.0입니다. (핵심 실습 03 결과의 30번 부서)
-- 계산 대상을 거르는 조건은 WITH 안(윈도우 계산 전)에, 보여 줄 행을 고르는 조건은 바깥에 둡니다.

-- -----------------------------------------------------------------------------

-- 교안 16쪽 | ORDER BY는 위치에 따라 역할이 다르다
-- [예제 04] OVER 안 ORDER BY와 SELECT 끝 ORDER BY | 함께 채우기
-- 수업 진행: 교안 16쪽
-- 교안 설명: 16쪽
-- 문제: 100번 직원의 급여 이력에서 이전 급여(LAG)는 날짜 오름차순으로 계산하고, 화면에는 최신 날짜부터 표시한다.

-- 빈칸 정답(위에서부터): ASC / DESC

SELECT change_date, new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (
         PARTITION BY employee_id
         ORDER BY change_date ASC
       ) AS prev_salary_10k
FROM public.salary_history
WHERE employee_id = 100
ORDER BY change_date DESC;

-- 예상 실행 결과 | 총 3행
-- change_date | salary_10k | prev_salary_10k
-- 2026-01-01 | 1330 | 1318
-- 2025-01-01 | 1318 | 1306
-- 2024-01-01 | 1306 | NULL

-- 화면 순서는 최신부터지만, 2025년 행의 이전 급여는 여전히 2024년 급여(1306)입니다.
-- OVER 안 ORDER BY = 계산 순서, SELECT 끝 ORDER BY = 표시 순서입니다.

-- -----------------------------------------------------------------------------

-- 교안 19쪽 | ROW_NUMBER · RANK · DENSE_RANK
-- [핵심 실습 04] ROW_NUMBER · RANK · DENSE_RANK 비교
-- 수업 진행: 교안 19쪽
-- 교안 설명: 18~19쪽
-- 문제: 인사팀(20번 부서) 재직 직원 6명의 사번·이름·급여(만원)와 급여 내림차순 순위 3가지를 조회하시오.
--       ROW_NUMBER는 급여가 같으면 사번 순으로 번호를 붙이고, RANK·DENSE_RANK는 급여만 기준으로 하시오.

-- 모범답안

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       ROW_NUMBER() OVER (ORDER BY salary DESC, employee_id) AS rn,
       RANK()       OVER (ORDER BY salary DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY salary DESC) AS drnk
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 20
ORDER BY salary DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 6행인지, 열이 employee_id | first_name | salary_10k | rn | rnk | drnk 순서인지 확인하세요.
-- ② rn은 1·2·3·4·5·6, rnk는 1·2·2·4·5·6, drnk는 1·2·2·3·4·5이면 교안 19쪽과 같습니다.
-- ③ 여기서는 WHERE로 20번 부서만 남겼으므로 PARTITION BY 없이도 부서 안 순위가 됩니다.

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | salary_10k | rn | rnk | drnk
-- 102 | 지훈 | 800 | 1 | 1 | 1
-- 114 | 지민 | 420 | 2 | 2 | 2
-- 115 | 나윤 | 420 | 3 | 2 | 2
-- 113 | 유진 | 380 | 4 | 4 | 3
-- 116 | 건우 | 350 | 5 | 5 | 4
-- 117 | 소연 | 240 | 6 | 6 | 5

-- -----------------------------------------------------------------------------

-- 교안 20쪽 | 동점과 보조 정렬 기준 (Tie-breaker)
-- [예제 05] RANK에 보조 정렬을 넣으면 동점이 사라진다 | 함께 채우기
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20쪽
-- 문제: 인사팀 직원의 RANK를 급여만으로 구한 것과, 급여 + 사번으로 구한 것을 나란히 비교한다.

-- 빈칸 정답(위에서부터): employee_id

SELECT employee_id, first_name,
       salary / 10000 AS salary_10k,
       RANK() OVER (ORDER BY salary DESC) AS rank_salary,
       RANK() OVER (ORDER BY salary DESC, employee_id) AS rank_with_id
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 20
ORDER BY salary DESC, employee_id;

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | salary_10k | rank_salary | rank_with_id
-- 102 | 지훈 | 800 | 1 | 1
-- 114 | 지민 | 420 | 2 | 2
-- 115 | 나윤 | 420 | 2 | 3
-- 113 | 유진 | 380 | 4 | 4
-- 116 | 건우 | 350 | 5 | 5
-- 117 | 소연 | 240 | 6 | 6

-- 급여 420만 원인 114·115번은 rank_salary에서 둘 다 2위지만, rank_with_id에서는 2위·3위로 갈립니다.
-- 동점을 같은 순위로 두고 싶으면 RANK의 ORDER BY에 사번을 넣지 않습니다.

-- -----------------------------------------------------------------------------

-- 교안 22쪽 | CTE + ROW_NUMBER: 부서별 Top N
-- [핵심 실습 05] CTE + ROW_NUMBER로 부서별 상위 3명
-- 수업 진행: 교안 22쪽
-- 교안 설명: 21~22쪽
-- 문제: 재직 직원을 부서별로 급여가 높은 순(같으면 사번 순)으로 번호(rn)를 매긴 뒤,
--       각 부서의 상위 3명만 부서번호·rn 순으로 조회하시오.

-- 모범답안

WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         ROW_NUMBER() OVER (PARTITION BY department_id
                            ORDER BY salary DESC, employee_id) AS rn
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT *
FROM ranked
WHERE rn <= 3
ORDER BY department_id, rn;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 26행인지, 열이 department_id | employee_id | first_name | salary_10k | rn 순서인지 확인하세요.
-- ② 26행이면 맞습니다. 직원이 있는 부서 8개 × 3명 = 24행 + 부서 없음(NULL) 2명입니다.
-- ③ 10번 부서 3위가 110번 태현(400)이면 교안 22쪽과 같습니다. 같은 400인 112번 승민은 빠집니다.

-- 예상 실행 결과 | 총 26행 (처음 6행 표시)
-- department_id | employee_id | first_name | salary_10k | rn
-- 10 | 100 | 민수 | 1330 | 1
-- 10 | 101 | 서연 | 820 | 2
-- 10 | 110 | 태현 | 400 | 3
-- 20 | 102 | 지훈 | 800 | 1
-- 20 | 114 | 지민 | 420 | 2
-- 20 | 115 | 나윤 | 420 | 3

-- 다른 풀이: WITH 대신 FROM 절 서브쿼리(인라인 뷰)로 써도 결과가 같습니다.
-- SELECT * FROM (SELECT department_id, employee_id, first_name, salary / 10000 AS salary_10k,
--                       ROW_NUMBER() OVER (PARTITION BY department_id ORDER BY salary DESC, employee_id) AS rn
--                FROM public.employees WHERE employment_status = '재직') ranked
-- WHERE rn <= 3 ORDER BY department_id, rn;

-- -----------------------------------------------------------------------------

-- [예제 06] 동점자까지 포함하는 상위 3명 (RANK) | 함께 채우기
-- 수업 진행: 교안 22쪽
-- 교안 설명: 22쪽
-- 문제: 핵심 실습 05를 RANK로 바꿔, 3위 동점자까지 모두 포함한다.

-- 빈칸 정답(위에서부터): RANK()

WITH ranked AS (
  SELECT department_id, employee_id, first_name,
         salary / 10000 AS salary_10k,
         RANK() OVER (PARTITION BY department_id
                      ORDER BY salary DESC) AS rnk
  FROM public.employees
  WHERE employment_status = '재직'
)
SELECT *
FROM ranked
WHERE rnk <= 3
ORDER BY department_id, rnk, employee_id;

-- 예상 실행 결과 | 총 28행 (처음 6행 표시)
-- department_id | employee_id | first_name | salary_10k | rnk
-- 10 | 100 | 민수 | 1330 | 1
-- 10 | 101 | 서연 | 820 | 2
-- 10 | 110 | 태현 | 400 | 3
-- 10 | 112 | 승민 | 400 | 3
-- 20 | 102 | 지훈 | 800 | 1
-- 20 | 114 | 지민 | 420 | 2

-- 핵심 실습 05(26행)보다 2행 많은 28행입니다. 10번 부서는 태현·승민이 함께 3위로 나옵니다.

-- -----------------------------------------------------------------------------

-- 교안 23쪽 | LAG · LEAD: 이전·다음 행 참조
-- [핵심 실습 06] LAG · LEAD로 이전·다음 급여
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23~24쪽
-- 문제: 100번 직원의 급여 이력에서 변경일·새 급여(만원)와 함께 직전 급여(LAG), 다음 급여(LEAD)를 조회하시오.
--       직전 급여 대비 인상액(만원)도 계산하시오. 날짜 오름차순으로 정렬합니다.

-- 모범답안

SELECT change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000)  OVER (PARTITION BY employee_id ORDER BY change_date) AS prev_10k,
       LEAD(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS next_10k,
       new_salary / 10000
         - LAG(new_salary / 10000) OVER (PARTITION BY employee_id ORDER BY change_date) AS raise_10k
FROM public.salary_history
WHERE employee_id = 100
ORDER BY change_date;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 change_date | salary_10k | prev_10k | next_10k | raise_10k 순서인지 확인하세요.
-- ② 첫 행(2024-01-01)의 prev_10k와 raise_10k는 NULL, 마지막 행의 next_10k는 NULL이면 맞습니다.
-- ③ 2025·2026년 인상액이 모두 12(만원)이면 맞습니다.

-- 예상 실행 결과 | 총 3행
-- change_date | salary_10k | prev_10k | next_10k | raise_10k
-- 2024-01-01 | 1306 | NULL | 1318 | NULL
-- 2025-01-01 | 1318 | 1306 | 1330 | 12
-- 2026-01-01 | 1330 | 1318 | NULL | 12

-- -----------------------------------------------------------------------------

-- [예제 07] 직원별로 따로 계산하는 LAG | 함께 채우기
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23~24쪽
-- 문제: 109번과 114번 직원의 급여 이력에서 직원별 직전 급여를 구한다.

-- 빈칸 정답(위에서부터): PARTITION BY

SELECT employee_id, change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (PARTITION BY employee_id
                                     ORDER BY change_date) AS prev_10k
FROM public.salary_history
WHERE employee_id IN (109, 114)
ORDER BY employee_id, change_date;

-- 예상 실행 결과 | 총 6행
-- employee_id | change_date | salary_10k | prev_10k
-- 109 | 2024-01-01 | 334 | NULL
-- 109 | 2025-01-01 | 362 | 334
-- 109 | 2026-01-01 | 390 | 362
-- 114 | 2024-01-01 | 364 | NULL
-- 114 | 2025-01-01 | 392 | 364
-- 114 | 2026-01-01 | 420 | 392

-- 114번의 첫 행 prev_10k가 NULL입니다. 직원이 바뀌면 이전 값도 새로 시작합니다.

-- -----------------------------------------------------------------------------

-- 교안 24쪽 | LAG · LEAD를 해석할 때 주의할 점
-- [예제 08] PARTITION BY를 빠뜨리면? | 선택 참고
-- 수업 진행: 교안 24쪽
-- 교안 설명: 24, 37쪽
-- 문제: 예제 07에서 PARTITION BY를 빼고 실행해 114번 첫 행의 이전 급여가 어떻게 되는지 본다.

-- 빈칸 정답(위에서부터): employee_id

SELECT employee_id, change_date,
       new_salary / 10000 AS salary_10k,
       LAG(new_salary / 10000) OVER (ORDER BY employee_id, change_date) AS prev_10k
FROM public.salary_history
WHERE employee_id IN (109, 114)
ORDER BY employee_id, change_date;

-- 예상 실행 결과 | 총 6행
-- employee_id | change_date | salary_10k | prev_10k
-- 109 | 2024-01-01 | 334 | NULL
-- 109 | 2025-01-01 | 362 | 334
-- 109 | 2026-01-01 | 390 | 362
-- 114 | 2024-01-01 | 364 | 390
-- 114 | 2025-01-01 | 392 | 364
-- 114 | 2026-01-01 | 420 | 392

-- 114번 첫 행의 prev_10k에 109번의 마지막 급여가 들어옵니다. 오류 없이 실행되지만 값이 틀립니다.

-- -----------------------------------------------------------------------------

-- 교안 28쪽 | 누적합(Running Total)의 원리
-- [핵심 실습 07] 프로젝트 누적 예산 (누적합)
-- 수업 진행: 교안 28쪽
-- 교안 설명: 26~28쪽
-- 문제: 모든 프로젝트의 번호·시작일·예산(백만원)과 시작일 순 누적 예산(백만원)을 조회하시오.
--       시작일이 같으면 프로젝트 번호 순으로 하고, 프레임은 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW로 지정하시오.

-- 모범답안

SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       SUM(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS running_m
FROM public.projects
ORDER BY start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | start_date | budget_m | running_m 순서인지 확인하세요.
-- ② 처음 4행의 누적이 550 → 970 → 1220 → 1580이면 교안 28쪽과 같습니다.
-- ③ 마지막 행의 running_m(5375)이 전체 예산 합계와 같으면 맞습니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | start_date | budget_m | running_m
-- 1 | 2024-02-01 | 550 | 550
-- 2 | 2025-01-10 | 420 | 970
-- 9 | 2025-03-01 | 250 | 1220
-- 3 | 2025-04-01 | 360 | 1580
-- 4 | 2025-07-01 | 650 | 2230
-- 8 | 2025-10-01 | 220 | 2450

-- -----------------------------------------------------------------------------

-- 교안 29쪽 | 이동평균(Moving Average)
-- [핵심 실습 08] 최근 3행 이동평균
-- 수업 진행: 교안 29쪽
-- 교안 설명: 27, 29쪽
-- 문제: 모든 프로젝트를 시작일 순(같으면 번호 순)으로 놓고, 현재 행과 직전 2행의 예산 평균(백만원, 소수 첫째 자리)을 조회하시오.

-- 모범답안

SELECT project_id, start_date,
       budget / 1000000 AS budget_m,
       ROUND(AVG(budget / 1000000) OVER (
         ORDER BY start_date, project_id
         ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
       ), 1) AS moving_avg_m
FROM public.projects
ORDER BY start_date, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지, 열이 project_id | start_date | budget_m | moving_avg_m 순서인지 확인하세요.
-- ② 처음 4행이 550.0 → 485.0 → 406.7 → 343.3이면 교안 29쪽과 같습니다.
-- ③ 첫 두 행은 앞 행이 부족해 있는 행만으로 평균합니다.

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | start_date | budget_m | moving_avg_m
-- 1 | 2024-02-01 | 550 | 550.0
-- 2 | 2025-01-10 | 420 | 485.0
-- 9 | 2025-03-01 | 250 | 406.7
-- 3 | 2025-04-01 | 360 | 343.3
-- 4 | 2025-07-01 | 650 | 420.0
-- 8 | 2025-10-01 | 220 | 410.0

-- -----------------------------------------------------------------------------

-- 교안 31쪽 | ROWS와 RANGE의 차이
-- [예제 09] ROWS와 RANGE 누적 비교 | 선택 참고
-- 수업 진행: 교안 31쪽
-- 교안 설명: 30~31쪽
-- 문제: 프로젝트 1·2·3·9번을 시작 연도로 정렬해 ROWS 누적, RANGE 누적, 프레임 생략 누적을 비교한다.

-- 빈칸 정답(위에서부터): ROWS / RANGE

WITH p AS (
  SELECT project_id, EXTRACT(YEAR FROM start_date) AS yr,
         budget / 1000000 AS budget_m
  FROM public.projects
  WHERE project_id IN (1, 2, 3, 9)
)
SELECT project_id, yr, budget_m,
       SUM(budget_m) OVER (ORDER BY yr, project_id
                           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_m,
       SUM(budget_m) OVER (ORDER BY yr
                           RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_m,
       SUM(budget_m) OVER (ORDER BY yr) AS default_m
FROM p
ORDER BY yr, project_id;

-- 예상 실행 결과 | 총 4행
-- project_id | yr | budget_m | rows_m | range_m | default_m
-- 1 | 2024 | 550 | 550 | 550 | 550
-- 2 | 2025 | 420 | 970 | 1580 | 1580
-- 3 | 2025 | 360 | 1330 | 1580 | 1580
-- 9 | 2025 | 250 | 1580 | 1580 | 1580

-- 2025년 세 행의 rows_m은 970 → 1330 → 1580, range_m과 default_m은 모두 1580입니다.
-- 프레임을 생략하면 RANGE처럼 같은 정렬값(같은 연도)을 한꺼번에 누적합니다.

-- -----------------------------------------------------------------------------

-- 교안 37쪽 | 자주 생기는 실수와 해결 방법 (2)
-- [예제 10] 부서 평균에 ORDER BY를 넣으면? | 선택 참고
-- 수업 진행: 교안 37쪽
-- 교안 설명: 26, 37쪽
-- 문제: 인사팀의 부서 평균을 OVER 안 ORDER BY 없이 구한 것과, ORDER BY를 넣어 구한 것을 비교한다.

-- 빈칸 정답(위에서부터): ORDER BY

SELECT employee_id,
       salary / 10000 AS salary_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id), 1) AS dept_avg_10k,
       ROUND(AVG(salary / 10000) OVER (PARTITION BY department_id
                                       ORDER BY employee_id), 1) AS wrong_avg_10k
FROM public.employees
WHERE employment_status = '재직'
  AND department_id = 20
ORDER BY employee_id;

-- 예상 실행 결과 | 총 6행
-- employee_id | salary_10k | dept_avg_10k | wrong_avg_10k
-- 102 | 800 | 435.0 | 800.0
-- 113 | 380 | 435.0 | 590.0
-- 114 | 420 | 435.0 | 533.3
-- 115 | 420 | 435.0 | 505.0
-- 116 | 350 | 435.0 | 474.0
-- 117 | 240 | 435.0 | 435.0

-- wrong_avg_10k는 첫 행부터 현재 행까지의 누적 평균이라 행마다 값이 다릅니다.
-- 오류 없이 실행되지만 "부서 평균"으로는 틀린 값입니다. 부서 평균은 PARTITION BY만 씁니다.

-- -----------------------------------------------------------------------------
