-- PostgreSQL 07장 | 서브쿼리 | 수업 모범답안
-- 교안: PostgreSQL_07장_서브쿼리.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요.
-- 예상 실행 결과는 초기 hd 데이터 기준입니다. 총 행 수, 열 이름, 예시 값 순서로 확인하세요.
-- 교안 쪽수는 원본에 표시된 번호이며, 번호가 다른 경우 실제 슬라이드 위치를 함께 표시했습니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 12개는 SELECT부터 직접 작성하세요.
-- 예제 31개 중 함께 채우기 12개를 먼저 풉니다. 선택 참고는 필요한 경우 활용하세요.

-- -----------------------------------------------------------------------------

-- 교안 06쪽 | 서브쿼리가 필요한 이유
-- [예제 01] 원본 행 수와 평균 급여 | 함께 채우기
-- 수업 진행: 교안 06쪽
-- 교안 설명: 05, 06, 07쪽
-- 문제: employees 전체 행 수와 평균 급여를 확인한다.

-- 빈칸 정답(위에서부터): AVG

SELECT COUNT(*) AS employee_count,
       ROUND(AVG(salary), 2) AS avg_salary
FROM employees;

-- 예상 실행 결과 | 총 1행
-- employee_count | avg_salary
-- 69 | 5110144.93

-- 풀이 확인: 전체 직원 수 69명, 평균 급여 5,110,144.93원. 평균은 결과 1행·1열이므로 비교값으로 사용할 수 있다.

-- -----------------------------------------------------------------------------

-- 교안 07쪽 | 서브쿼리의 논리적 처리 흐름
-- [예제 02] 안쪽 결과 먼저 확인 | 선택 참고
-- 수업 진행: 교안 07쪽
-- 교안 설명: 06, 07쪽
-- 문제: 안쪽 SELECT만 실행하여 평균 급여를 먼저 확인한다.

-- 모범답안

SELECT AVG(salary) AS company_avg
FROM employees;

-- 예상 실행 결과 | 총 1행
-- company_avg
-- 5110144.927536231884

-- 풀이 확인: AVG는 쿼리 전체에서 값 하나를 구한다. 이 안쪽 쿼리를 따로 실행해 비교 기준을 확인한다.

-- -----------------------------------------------------------------------------

-- [예제 03] 단계별 흐름: 안쪽→바깥 | 함께 채우기
-- 수업 진행: 교안 07쪽
-- 교안 설명: 07쪽
-- 문제: 안쪽 급여 최대값 확인 후 바깥에서 최대 급여자를 찾는다.

-- 빈칸 정답(위에서부터): MAX

-- SQL 1
SELECT MAX(salary) AS max_salary FROM employees;

-- SQL 2
SELECT employee_id, first_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees)
ORDER BY employee_id;

-- 예상 실행 결과 1 | 총 1행
-- max_salary
-- 13300000

-- 예상 실행 결과 2 | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000

-- 풀이 확인: 안쪽 SELECT가 MAX를 1개 반환하고 바깥 조회에 적용한다.

-- -----------------------------------------------------------------------------

-- 교안 08쪽 | 서브쿼리를 사용할 수 있는 위치
-- [핵심 실습 01] WHERE 사용 위치
-- 수업 진행: 교안 08쪽
-- 교안 설명: 08쪽
-- 문제: 40번 부서 직원의 평균 급여보다 급여가 높은 전체 직원의 사번·이름·급여를 조회하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary > (
    SELECT AVG(salary) FROM employees WHERE department_id = 40
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 21행 중 앞 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 풀이 확인: WHERE 절에 서브쿼리의 단일 값을 조건으로 놓는다.

-- -----------------------------------------------------------------------------

-- [예제 04] FROM 사용 위치 맛보기 | 선택 참고
-- 수업 진행: 교안 08쪽
-- 교안 설명: 08쪽
-- 문제: 부서별 직원 수를 안쪽에서 계산하고 바깥에서 10명 이상인 부서만 조회한다.

-- 모범답안

SELECT t.department_id, t.employee_count
FROM (
    SELECT department_id, COUNT(*) AS employee_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS t
WHERE t.employee_count >= 10
ORDER BY t.department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | employee_count
-- 40 | 16
-- 50 | 11

-- 풀이 확인: 안쪽 GROUP BY로 부서별 직원 수를 구한다. 바깥 WHERE는 계산된 직원 수가 10명 이상인 행을 남긴다.

-- 다른 풀이
-- 파생 테이블의 WHERE를 HAVING으로. 집계 결과를 바로 거르려면 GROUP BY 뒤에 HAVING을 쓴다. 이 문항의 모범답안은 FROM 서브쿼리 구조를 보여 준다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT department_id, COUNT(*) AS employee_count
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING COUNT(*) >= 10
ORDER BY department_id;

-- -----------------------------------------------------------------------------

-- [예제 05] SELECT 사용 위치 맛보기 | 선택 참고
-- 수업 진행: 교안 08쪽
-- 교안 설명: 08쪽
-- 문제: 직원 3명 옆에 전체 평균 급여를 같은 값으로 출력한다.

-- 모범답안

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS company_avg
FROM employees
ORDER BY employee_id
LIMIT 3;

-- 예상 실행 결과 | 총 3행
-- employee_id | first_name | salary | company_avg
-- 100 | 민수 | 13300000 | 5110145
-- 101 | 서연 | 8200000 | 5110145
-- 102 | 지훈 | 8000000 | 5110145

-- 풀이 확인: 스칼라 서브쿼리는 결과 열 하나를 추가한다.

-- -----------------------------------------------------------------------------

-- [예제 06] HAVING 사용 위치 맛보기 | 선택 참고
-- 수업 진행: 교안 08쪽
-- 교안 설명: 08쪽
-- 문제: 부서별 평균이 전체 평균보다 높은 부서번호를 찾는다.

-- 모범답안

SELECT department_id, ROUND(AVG(salary), 0) AS department_avg
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | department_avg
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818

-- 풀이 확인: HAVING은 GROUP BY로 묶인 결과를 필터링한다.

-- -----------------------------------------------------------------------------

-- 교안 09쪽 | 두 단계 SQL과 서브쿼리 SQL 비교
-- [핵심 실습 02] 평균을 넘는 직원
-- 수업 진행: 교안 09쪽
-- 교안 설명: 05, 06, 07, 09쪽
-- 문제: 회사 전체 평균 급여보다 높은 직원의 사번·이름·급여를 조회하시오. WHERE에서 전체 평균을 구하는 서브쿼리를 사용하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 28행 중 앞 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- 풀이 확인: 안쪽 평균 급여가 바깥 WHERE의 비교값으로 사용되며 28명이다.

-- -----------------------------------------------------------------------------

-- [예제 07] 직접 입력 vs 서브쿼리 | 선택 참고
-- 수업 진행: 교안 09쪽
-- 교안 설명: 06, 09쪽
-- 문제: 수동으로 고정한 평균값과 서브쿼리의 차이를 비교한다.

-- 모범답안

-- SQL 1
SELECT COUNT(*) AS dynamic_result
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);

-- SQL 2
SELECT COUNT(*) AS fixed_result
FROM employees WHERE salary > 5110144.927536231;

-- 예상 실행 결과 1 | 총 1행
-- dynamic_result
-- 28

-- 예상 실행 결과 2 | 총 1행
-- fixed_result
-- 28

-- 풀이 확인: 수업 현재 데이터에서 28명이며, 나중에 급여가 바뀌어도 평균이 자동으로 재계산된다.

-- -----------------------------------------------------------------------------

-- 교안 11쪽 | 단일 행 서브쿼리
-- [예제 08] 최고 급여가 아닌 직원 <> | 함께 채우기
-- 수업 진행: 교안 11쪽
-- 교안 설명: 11쪽
-- 문제: 최고 급여가 아닌 직원 수를 조회한다.

-- 빈칸 정답(위에서부터): <>

SELECT COUNT(*) AS not_max_salary_count
FROM employees
WHERE salary <> (SELECT MAX(salary) FROM employees);

-- 예상 실행 결과 | 총 1행
-- not_max_salary_count
-- 68

-- 풀이 확인: <>는 다름 비교이다. 최고 급여자 1명을 제외해 68명이다.

-- -----------------------------------------------------------------------------

-- [예제 09] 최소 기준 이상 >= | 함께 채우기
-- 수업 진행: 교안 11쪽
-- 교안 설명: 11쪽
-- 문제: 영업 담당자의 최저 급여 이상인 직원 수를 조회한다.

-- 빈칸 정답(위에서부터): >=

SELECT COUNT(*) AS at_least_sales_min
FROM employees
WHERE salary >= (
    SELECT MIN(salary) FROM employees WHERE job_id = 'SALES'
);

-- 예상 실행 결과 | 총 1행
-- at_least_sales_min
-- 59

-- 풀이 확인: 서브쿼리 MIN 결과는 단일 값이며 >= 연산자를 사용할 수 있다.

-- -----------------------------------------------------------------------------

-- [예제 10] <= 비교 연산자 | 선택 참고
-- 수업 진행: 교안 11쪽
-- 교안 설명: 11쪽
-- 문제: 영업 담당자 최고 급여 이하인 직원 수를 <= 서브쿼리로 조회한다.

-- 모범답안

SELECT COUNT(*) AS sales_max_or_lower
FROM employees
WHERE salary <= (SELECT MAX(salary) FROM employees WHERE job_id = 'SALES');

-- 예상 실행 결과 | 총 1행
-- sales_max_or_lower
-- 44

-- 풀이 확인: 단일 값 MAX의 결과와 <= 연산자를 함께 사용할 수 있다.

-- -----------------------------------------------------------------------------

-- 교안 12쪽 | 단일 값 서브쿼리: MAX와 AVG 활용
-- [핵심 실습 03] 최고 급여자 = MAX
-- 수업 진행: 교안 12쪽
-- 교안 설명: 11, 12쪽
-- 문제: 전체 직원 중 최고 급여와 같은 급여를 받는 직원의 사번·이름·급여를 조회하시오. 최고 급여는 서브쿼리에서 계산하시오. 공동 최고 급여자도 모두 포함하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary = (SELECT MAX(salary) FROM employees)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000

-- 풀이 확인: 단일 값과 =로 비교한다. 100번 민수 한 명이 검색된다.

-- -----------------------------------------------------------------------------

-- [예제 11] 기준값보다 작은 급여 < | 선택 참고
-- 수업 진행: 교안 12쪽
-- 교안 설명: 11, 12쪽
-- 문제: 전체 직원 평균 급여보다 작은 직원 중 급여가 가장 낮은 5명을 조회한다.

-- 모범답안

SELECT employee_id, first_name, salary
FROM employees
WHERE salary < (SELECT AVG(salary) FROM employees)
ORDER BY salary, employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행 중 앞 3행
-- employee_id | first_name | salary
-- 167 | 소율 | 2200000
-- 168 | 보라 | 2200000
-- 137 | 수아 | 2300000

-- 풀이 확인: < 연산자에 단일 결과를 적용한 사례이다.

-- -----------------------------------------------------------------------------

-- 교안 13쪽 | 여러 행을 반환하는 서브쿼리
-- [예제 12] 다중 행 = 오류와 IN 해결 | 함께 채우기
-- 수업 진행: 교안 13쪽
-- 교안 설명: 13, 14, 37쪽
-- 문제: 판교 소재 부서 목록이 2행인 것을 확인하고, =의 오류를 IN으로 해결한다.

-- 빈칸 정답(위에서부터): IN

-- 아래 오류 문장은 일부러 실행하지 않음:
-- SELECT employee_id FROM employees
-- WHERE department_id = (SELECT department_id FROM departments WHERE location_id = 2);

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id IN (
    SELECT department_id FROM departments WHERE location_id = 2
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 27행 중 앞 3행
-- employee_id | first_name | department_id
-- 104 | 현우 | 40
-- 105 | 지은 | 50
-- 123 | 시우 | 40

-- 풀이 확인: 판교 부서번호는 40과 50 두 행이다. 스칼라 비교에 쓰는 =에는 한 값만 들어갈 수 있으므로 IN을 사용한다.

-- -----------------------------------------------------------------------------

-- 교안 14쪽 | 단일 값과 다중 값 결과의 차이
-- [예제 13] 안쪽 결과 행 개수 확인 | 선택 참고
-- 수업 진행: 교안 14쪽
-- 교안 설명: 13, 14쪽
-- 문제: 판교 부서 목록 자체를 조회하여 어떤 값이 반환되는지 확인한다.

-- 모범답안

SELECT department_id, department_name
FROM departments
WHERE location_id = 2
ORDER BY department_id;

-- 예상 실행 결과 | 총 2행
-- department_id | department_name
-- 40 | 개발팀
-- 50 | 데이터분석팀

-- 풀이 확인: 안쪽 결과가 40, 50 두 행이다.

-- -----------------------------------------------------------------------------

-- 교안 16쪽 | ANY / SOME과 ALL: 하나라도 vs 모두
-- [핵심 실습 04] ANY: 하나라도
-- 수업 진행: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: 영업 담당자(SALES)의 급여 중 하나보다 높은 급여를 받는 직원 수를 > ANY로 조회하시오.

-- 모범답안

SELECT COUNT(*) AS higher_than_any_sales
FROM employees
WHERE salary > ANY (
    SELECT salary FROM employees WHERE job_id = 'SALES'
);

-- 예상 실행 결과 | 총 1행
-- higher_than_any_sales
-- 57

-- 풀이 확인: ANY는 하나의 값만 조건을 충족해도 TRUE다. 현재 영업 급여 최저 370만 원보다 높으면 된다.

-- 다른 풀이
-- > ANY와 MIN 비교. 기준 목록에 값이 있고 NULL이 없으면 목록 중 하나보다 큰지 최솟값으로 확인할 수 있다. 실습 SQL의 실습 05에도 적용된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MIN(salary)
    FROM employees
    WHERE job_id = 'SALES'
);

-- -----------------------------------------------------------------------------

-- [핵심 실습 05] ALL: 모두
-- 수업 진행: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: 영업 담당자(SALES) 모두보다 급여가 높은 직원 수를 > ALL로 조회하시오.

-- 모범답안

SELECT COUNT(*) AS higher_than_all_sales
FROM employees
WHERE salary > ALL (
    SELECT salary FROM employees WHERE job_id = 'SALES'
);

-- 예상 실행 결과 | 총 1행
-- higher_than_all_sales
-- 25

-- 풀이 확인: ALL은 모든 값보다 커야 한다. 현재 영업 급여 최댓값 520만 원을 초과해야 한다.

-- 다른 풀이
-- > ALL과 MAX 비교. 기준 목록에 값이 있고 NULL이 없으면 모두보다 큰지 최댓값으로 확인할 수 있다. 실습 SQL의 실습 06에도 적용된다.
-- 문제에서 문법을 지정한 경우 모범답안의 문법으로 먼저 작성하세요.

SELECT COUNT(*) AS employee_count
FROM employees
WHERE salary > (
    SELECT MAX(salary)
    FROM employees
    WHERE job_id = 'SALES'
);

-- -----------------------------------------------------------------------------

-- [예제 14] SOME과 ANY는 동의어 | 함께 채우기
-- 수업 진행: 교안 16쪽
-- 교안 설명: 15, 16쪽
-- 문제: SOME과 ANY가 같은 결과를 반환하는지 비교한다.

-- 빈칸 정답(위에서부터): SOME

SELECT COUNT(*) AS higher_than_some_sales
FROM employees
WHERE salary > SOME (
    SELECT salary FROM employees WHERE job_id = 'SALES'
);

-- 예상 실행 결과 | 총 1행
-- higher_than_some_sales
-- 57

-- 풀이 확인: SOME과 ANY는 같은 연산자다. 핵심 실습 04의 결과와 비교하면 두 쿼리 모두 57명이다.

-- -----------------------------------------------------------------------------

-- 교안 18쪽 | IN 서브쿼리: 값 목록에 포함되는가?
-- [핵심 실습 06] IN: 판교 부서 목록
-- 수업 진행: 교안 18쪽
-- 교안 설명: 18, 19쪽
-- 문제: 판교(location_id = 2)에 있는 부서에 소속된 직원의 사번·이름·부서ID를 IN 서브쿼리로 조회하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id IN (
    SELECT department_id
    FROM departments WHERE location_id = 2
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 27행 중 앞 3행
-- employee_id | first_name | department_id
-- 104 | 현우 | 40
-- 105 | 지은 | 50
-- 123 | 시우 | 40

-- 풀이 확인: 목록 {40, 50}에 포함되는 직원 27명이다.

-- -----------------------------------------------------------------------------

-- 교안 19쪽 | IN의 동작 원리: 결과 목록과 비교
-- [예제 15] IN: 목록 중복이 있어도 직원 중복 없음 | 선택 참고
-- 수업 진행: 교안 19쪽
-- 교안 설명: 18, 19쪽
-- 문제: 프로젝트 참여 사번 목록에서 중복이 있어도 직원 원본은 한 번씩 조회되는지 확인한다.

-- 모범답안

SELECT employee_id, first_name
FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 59행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- 풀이 확인: 프로젝트 참여기록은 102행이지만 IN 결과 직원은 59명이다.

-- -----------------------------------------------------------------------------

-- [예제 16] IN: 프로젝트 1 또는 2 | 함께 채우기
-- 수업 진행: 교안 19쪽
-- 교안 설명: 18, 19쪽
-- 문제: 1·2번 프로젝트 중 하나라도 참여한 직원을 조회한다.

-- 빈칸 정답(위에서부터): IN

SELECT employee_id, first_name
FROM employees
WHERE employee_id IN (
    SELECT employee_id FROM employee_projects
    WHERE project_id IN (1, 2)
)
ORDER BY employee_id;

-- 예상 실행 결과 | 총 14행 중 앞 3행
-- employee_id | first_name
-- 102 | 지훈
-- 104 | 현우
-- 113 | 유진

-- 풀이 확인: 집합 목록의 중복은 직원 결과에 영향을 주지 않으므로 14명이다.

-- -----------------------------------------------------------------------------

-- 교안 20쪽 | NOT IN: 목록에 없는 값을 찾기
-- [예제 17] NOT IN 함정 관찰 | 선택 참고
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20, 21쪽
-- 문제: 직원 없는 부서를 찾으려는 NOT IN이 왜 0행인지 확인한다.

-- 모범답안

SELECT department_id, department_name
FROM departments
WHERE department_id NOT IN (
    SELECT department_id FROM employees
)
ORDER BY department_id;

-- 예상 실행 결과 | 총 0행
-- department_id | department_name
-- 반환된 데이터 행이 없습니다.

-- 풀이 확인: 부서번호가 내부 목록의 값과 일치하면 FALSE다. 일치하는 값이 없더라도 목록에 NULL이 있으면 UNKNOWN이 되어 WHERE를 통과하지 못한다.

-- -----------------------------------------------------------------------------

-- 교안 21쪽 | NOT IN의 NULL 함정은 왜 발생할까?
-- [예제 18] NULL 값 직접 확인 | 함께 채우기
-- 수업 진행: 교안 21쪽
-- 교안 설명: 20, 21쪽
-- 문제: NOT IN 안쪽 목록에 NULL이 몇 개인지 검사한다.

-- 빈칸 정답(위에서부터): IS NULL

SELECT COUNT(*) AS null_department_count
FROM employees
WHERE department_id IS NULL;

-- 예상 실행 결과 | 총 1행
-- null_department_count
-- 2

-- 풀이 확인: 부서가 배정되지 않은 직원은 2명이다.

-- -----------------------------------------------------------------------------

-- [예제 19] NOT IN: 값과 NULL 판정 | 선택 참고
-- 수업 진행: 교안 21쪽
-- 교안 설명: 20, 21쪽
-- 문제: 직접 비교를 통해 NOT IN 목록에 NULL이 섞일 때와 없을 때를 비교한다.

-- 모범답안

SELECT 90 NOT IN (10, 20, NULL) AS null_in_list,
       90 NOT IN (10, 20) AS filtered_list;

-- 예상 실행 결과 | 총 1행
-- null_in_list | filtered_list
-- NULL | TRUE

-- 풀이 확인: 왼쪽은 UNKNOWN(NULL), 오른쪽은 TRUE다.

-- -----------------------------------------------------------------------------

-- 교안 22쪽 | NOT IN의 안전한 사용법
-- [핵심 실습 07] 안전한 NOT IN
-- 수업 진행: 교안 22쪽
-- 교안 설명: 20, 21, 22쪽
-- 문제: 직원이 한 명도 없는 부서의 부서ID·부서명을 NOT IN으로 조회하시오. 내부 직원 부서ID 목록에서 NULL을 제외하고 부서ID 오름차순으로 정렬하시오.

-- 모범답안

SELECT department_id, department_name
FROM departments
WHERE department_id NOT IN (
    SELECT department_id
    FROM employees
    WHERE department_id IS NOT NULL
)
ORDER BY department_id;

-- 예상 실행 결과 | 총 1행
-- department_id | department_name
-- 90 | 신사업기획팀

-- 풀이 확인: NULL을 걸러 90번 신사업기획팀 1행이 나타난다.

-- -----------------------------------------------------------------------------

-- 교안 23쪽 | EXISTS와 NOT EXISTS: 행 존재 여부
-- [핵심 실습 08] EXISTS: 결과 행이 존재
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: 90번 부서가 존재하는지 EXISTS로 확인하시오. exists_dept_90 열에 TRUE 또는 FALSE를 한 행으로 표시하시오.

-- 모범답안

SELECT EXISTS (
    SELECT 1 FROM departments WHERE department_id = 90
) AS exists_dept_90;

-- 예상 실행 결과 | 총 1행
-- exists_dept_90
-- TRUE

-- 풀이 확인: 독립형 SELECT가 한 행을 반환하므로 TRUE다. 외부 행 참조는 없다.

-- -----------------------------------------------------------------------------

-- [예제 20] NOT EXISTS: 결과 행이 없음 | 함께 채우기
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: 999번 부서가 없으면 TRUE를 반환하도록 작성한다.

-- 빈칸 정답(위에서부터): NOT

SELECT NOT EXISTS (
    SELECT 1 FROM departments WHERE department_id = 999
) AS not_exists_dept_999;

-- 예상 실행 결과 | 총 1행
-- not_exists_dept_999
-- TRUE

-- 풀이 확인: 내부 결과가 0행이라 TRUE다. 상관 서브쿼리가 아니다.

-- -----------------------------------------------------------------------------

-- [예제 21] EXISTS에서 SELECT 1 / * | 선택 참고
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23, 25쪽
-- 문제: EXISTS의 SELECT 목록을 바꿔도 존재 여부는 같은지 비교한다.

-- 모범답안

-- SQL 1
SELECT EXISTS (SELECT 1 FROM departments WHERE location_id = 2)
       AS exists_with_one;

-- SQL 2
SELECT EXISTS (SELECT * FROM departments WHERE location_id = 2) AS exists_with_star;

-- 예상 실행 결과 1 | 총 1행
-- exists_with_one
-- TRUE

-- 예상 실행 결과 2 | 총 1행
-- exists_with_star
-- TRUE

-- 풀이 확인: 실제 출력 열의 값보다 결과 행이 있는지가 중요하다.

-- -----------------------------------------------------------------------------

-- 교안 25쪽 (슬라이드 24) | IN과 EXISTS의 차이
-- [예제 22] IN과 EXISTS는 다른 질문 | 선택 참고
-- 수업 진행: 교안 25쪽 (슬라이드 24)
-- 교안 설명: 23, 25쪽
-- 문제: IN은 40번 부서 소속 여부를, EXISTS는 40번 부서가 존재하는지 확인한다.

-- 모범답안

-- SQL 1
SELECT COUNT(*) AS employees_in_dept_40
FROM employees
WHERE department_id IN (
    SELECT department_id FROM departments WHERE department_id = 40
);

-- SQL 2
SELECT EXISTS (SELECT 1 FROM departments WHERE department_id = 40) AS dept_40_exists;

-- 예상 실행 결과 1 | 총 1행
-- employees_in_dept_40
-- 16

-- 예상 실행 결과 2 | 총 1행
-- dept_40_exists
-- TRUE

-- 풀이 확인: IN은 직원의 부서번호가 목록에 포함되는지 확인한다. 여기서 EXISTS는 40번 부서의 존재 여부를 불리언 값 하나로 반환한다.

-- -----------------------------------------------------------------------------

-- [예제 23] NOT EXISTS: 독립 조건이 FALSE일 때 | 선택 참고
-- 수업 진행: 교안 25쪽 (슬라이드 24)
-- 교안 설명: 23, 25쪽
-- 문제: 반대로 존재하는 부서를 NOT EXISTS로 검사하면 FALSE인지 확인한다.

-- 모범답안

SELECT NOT EXISTS (
    SELECT 1 FROM departments WHERE department_id = 90
) AS not_exists_90;

-- 예상 실행 결과 | 총 1행
-- not_exists_90
-- FALSE

-- 풀이 확인: 90번 부서가 있으므로 NOT EXISTS는 FALSE다.

-- -----------------------------------------------------------------------------

-- 교안 27쪽 (슬라이드 26) | FROM 절 서브쿼리: 파생 테이블
-- [예제 24] 파생 테이블 집계 과정만 실행 | 함께 채우기
-- 수업 진행: 교안 27쪽 (슬라이드 26)
-- 교안 설명: 27, 28, 29쪽
-- 문제: 파생 테이블 내부 GROUP BY만 따로 실행하여 부서별 평균을 본다.

-- 빈칸 정답(위에서부터): GROUP BY

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary,
       COUNT(*) AS headcount
FROM employees
GROUP BY department_id
ORDER BY department_id NULLS LAST;

-- 예상 실행 결과 | 총 9행 중 앞 3행
-- department_id | avg_salary | headcount
-- 10 | 6133333 | 6
-- 20 | 4350000 | 6
-- 30 | 4866667 | 6

-- 풀이 확인: 부서번호 NULL 그룹까지 총 9그룹이다.

-- -----------------------------------------------------------------------------

-- 교안 28쪽 (슬라이드 27) | 파생 테이블에서 별칭을 사용하는 이유
-- [예제 25] FROM: 직무별 집계 재조회 | 선택 참고
-- 수업 진행: 교안 28쪽 (슬라이드 27)
-- 교안 설명: 27, 28, 29쪽
-- 문제: 직무별 직원 수를 먼저 계산한 뒤 5명 이상인 직무만 선택한다.

-- 모범답안

SELECT t.job_id, t.headcount
FROM (
    SELECT job_id, COUNT(*) AS headcount
    FROM employees
    GROUP BY job_id
) AS t
WHERE t.headcount >= 5
ORDER BY t.headcount DESC, t.job_id;

-- 예상 실행 결과 | 총 8행 중 앞 3행
-- job_id | headcount
-- DEV | 14
-- DATA | 9
-- MANAGER | 8

-- 풀이 확인: 집계가 끝난 결과를 바깥 WHERE가 필터링한다.

-- -----------------------------------------------------------------------------

-- 교안 29쪽 (슬라이드 28) | FROM 서브쿼리: 집계 결과를 다시 조회
-- [핵심 실습 09] FROM: 부서별 평균급여 파생 테이블
-- 수업 진행: 교안 29쪽 (슬라이드 28)
-- 교안 설명: 27, 28, 29쪽
-- 문제: FROM 서브쿼리에서 부서별 평균 급여를 계산하시오. 평균이 600만 원을 초과하는 부서의 부서ID와 원 단위로 반올림한 평균 급여를 부서ID 오름차순으로 조회하시오. 조건에는 반올림 전 평균을 사용하시오.

-- 모범답안

SELECT t.department_id, ROUND(t.avg_salary, 0) AS avg_salary
FROM (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    GROUP BY department_id
) AS t
WHERE t.avg_salary > 6000000
ORDER BY t.department_id;

-- 예상 실행 결과 | 총 1행
-- department_id | avg_salary
-- 10 | 6133333

-- 풀이 확인: 안쪽에서 부서별 평균을 구한 뒤 바깥 WHERE에서 원래 평균을 비교한다. ROUND는 화면에 표시할 값에만 적용한다.

-- -----------------------------------------------------------------------------

-- 교안 31쪽 (슬라이드 30) | 스칼라 서브쿼리: 직원 급여 옆에 전체 평균 표시
-- [핵심 실습 10] SELECT: 스칼라 평균 급여 열
-- 수업 진행: 교안 31쪽 (슬라이드 30)
-- 교안 설명: 30, 31쪽
-- 문제: 급여가 높은 5명의 사번·이름·급여와 회사 전체 평균을 조회하시오. 전체 평균은 SELECT 절의 스칼라 서브쿼리에서 원 단위로 반올림하고, 급여 내림차순, 동률이면 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary,
       (SELECT ROUND(AVG(salary), 0) FROM employees) AS overall_avg
FROM employees
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행 중 앞 3행
-- employee_id | first_name | salary | overall_avg
-- 100 | 민수 | 13300000 | 5110145
-- 101 | 서연 | 8200000 | 5110145
-- 102 | 지훈 | 8000000 | 5110145

-- 풀이 확인: 회사 전체 평균 급여를 스칼라 서브쿼리로 구한다. 급여순 상위 5개 행에 같은 값이 표시된다.

-- -----------------------------------------------------------------------------

-- [예제 26] SELECT: 평균과 급여의 차이 | 선택 참고
-- 수업 진행: 교안 31쪽 (슬라이드 30)
-- 교안 설명: 30, 31쪽
-- 문제: 상위 5명 급여에서 회사 평균을 뺀 차이를 표시한다.

-- 모범답안

SELECT employee_id, first_name, salary,
       ROUND(salary - (SELECT AVG(salary) FROM employees), 0) AS diff_from_avg
FROM employees
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행 중 앞 3행
-- employee_id | first_name | salary | diff_from_avg
-- 100 | 민수 | 13300000 | 8189855
-- 101 | 서연 | 8200000 | 3089855
-- 102 | 지훈 | 8000000 | 2889855

-- 풀이 확인: 전체 평균값 1개를 계산한 다음 직원별 급여에서 차감한다.

-- -----------------------------------------------------------------------------

-- 교안 32쪽 (슬라이드 31) | 스칼라 서브쿼리: 0행과 여러 행의 차이
-- [예제 27] 스칼라 결과가 0행일 때 | 선택 참고
-- 수업 진행: 교안 32쪽 (슬라이드 31)
-- 교안 설명: 30, 32쪽
-- 문제: 없는 부서를 스칼라 서브쿼리로 조회하면 NULL이 반환되는지 확인한다.

-- 모범답안

SELECT (
    SELECT department_name
    FROM departments WHERE department_id = 999
) AS missing_department;

-- 예상 실행 결과 | 총 1행
-- missing_department
-- NULL

-- 풀이 확인: 스칼라 위치에서 0행은 NULL이다.

-- -----------------------------------------------------------------------------

-- [예제 28] 스칼라 다중 행 오류 안전하게 보기 | 함께 채우기
-- 수업 진행: 교안 32쪽 (슬라이드 31)
-- 교안 설명: 30, 32, 37쪽
-- 문제: 두 행을 반환하는 스칼라 서브쿼리 오류를 이해하고 COUNT로 단일 값화한다.

-- 빈칸 정답(위에서부터): COUNT

-- 오류: 아래 문장을 일부러 실행하지 않는다.
-- SELECT (SELECT department_name FROM departments WHERE location_id=2);

SELECT (
    SELECT COUNT(*)
    FROM departments WHERE location_id = 2
) AS pangyo_department_count;

-- 예상 실행 결과 | 총 1행
-- pangyo_department_count
-- 2

-- 풀이 확인: 스칼라 서브쿼리가 두 행을 반환하면 오류가 난다. COUNT(*)로 바꾸면 행 개수를 값 하나로 반환한다.

-- -----------------------------------------------------------------------------

-- 교안 33쪽 (슬라이드 32) | HAVING 절에서 사용하는 집계 서브쿼리
-- [핵심 실습 11] HAVING 안에 전체 평균 비교
-- 수업 진행: 교안 33쪽 (슬라이드 32)
-- 교안 설명: 08, 33쪽
-- 문제: 부서ID가 배정된 직원으로 부서별 평균을 구하시오. HAVING에 회사 전체 평균을 구하는 서브쿼리를 사용해 전체 평균보다 높은 부서를 찾고, 부서ID와 원 단위로 반올림한 평균 급여를 부서ID 오름차순으로 조회하시오.

-- 모범답안

SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
FROM employees
WHERE department_id IS NOT NULL
GROUP BY department_id
HAVING AVG(salary) > (SELECT AVG(salary) FROM employees)
ORDER BY department_id;

-- 예상 실행 결과 | 총 3행
-- department_id | avg_salary
-- 10 | 6133333
-- 40 | 5743750
-- 50 | 5381818

-- 풀이 확인: HAVING은 그룹별 계산값을 외부의 독립 집계값과 비교한다.

-- -----------------------------------------------------------------------------

-- 교안 34쪽 (슬라이드 33) | JOIN과 IN: 같은 조건을 다른 방식으로 표현
-- [예제 29] JOIN 결과와 IN 결과 비교 | 선택 참고
-- 수업 진행: 교안 34쪽 (슬라이드 33)
-- 교안 설명: 34, 36쪽
-- 문제: 참여 기록 기준 JOIN은 102행, IN은 고유 직원 59행임을 확인한다.

-- 모범답안

-- SQL 1
SELECT COUNT(*) AS joined_rows,
       COUNT(DISTINCT e.employee_id) AS distinct_employees
FROM employees e
JOIN employee_projects ep ON e.employee_id = ep.employee_id;

-- SQL 2
SELECT COUNT(*) AS in_employees
FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects);

-- 예상 실행 결과 1 | 총 1행
-- joined_rows | distinct_employees
-- 102 | 59

-- 예상 실행 결과 2 | 총 1행
-- in_employees
-- 59

-- 풀이 확인: JOIN 결과는 직원과 프로젝트의 연결 건수를 센다. IN 결과는 참여한 직원을 사번당 한 번씩 센다.

-- -----------------------------------------------------------------------------

-- [예제 30] JOIN + DISTINCT와 IN 비교 | 함께 채우기
-- 수업 진행: 교안 34쪽 (슬라이드 33)
-- 교안 설명: 34, 36쪽
-- 문제: 직원별 참여 목록을 두 방식으로 출력해 같은지 확인한다.

-- 빈칸 정답(위에서부터): DISTINCT

-- SQL 1
SELECT DISTINCT e.employee_id, e.first_name
FROM employees e
JOIN employee_projects ep ON e.employee_id = ep.employee_id
ORDER BY e.employee_id
LIMIT 5;

-- SQL 2
SELECT employee_id, first_name
FROM employees
WHERE employee_id IN (SELECT employee_id FROM employee_projects)
ORDER BY employee_id LIMIT 5;

-- 예상 실행 결과 1 | 총 5행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- 예상 실행 결과 2 | 총 5행 중 앞 3행
-- employee_id | first_name
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈

-- 풀이 확인: JOIN에서 DISTINCT로 중복 직원을 제거하면 IN과 같은 직원 목록이 된다. 두 쿼리의 사번순 첫 5행을 비교한다.

-- -----------------------------------------------------------------------------

-- 교안 37쪽 (슬라이드 35) | 서브쿼리 사용 시 주의사항
-- [예제 31] 스칼라 2열 오류를 1열로 수정 | 선택 참고
-- 수업 진행: 교안 37쪽 (슬라이드 35)
-- 교안 설명: 30, 32, 37쪽
-- 문제: 스칼라 서브쿼리가 2개 열을 반환하면 오류라는 점을 확인하고, 부서명을 1개 열로 조회한다.

-- 모범답안

-- 아래는 2열을 반환하므로 PostgreSQL에서 오류가 발생한다. (실행 금지)
-- SELECT (SELECT department_id, department_name

SELECT (
    SELECT department_name FROM departments WHERE department_id = 90
) AS department_name;

-- 예상 실행 결과 | 총 1행
-- department_name
-- 신사업기획팀

-- 풀이 확인: 스칼라 서브쿼리는 한 열과 최대 한 행을 반환할 수 있다. 부서번호 90번의 부서명 한 열을 조회한다.

-- -----------------------------------------------------------------------------

-- 교안 38쪽 (슬라이드 36) | 중첩된 서브쿼리를 읽는 순서
-- [핵심 실습 12] 중첩 서브쿼리: 안에서 밖으로
-- 수업 진행: 교안 38쪽 (슬라이드 36)
-- 교안 설명: 37, 38쪽
-- 문제: FROM 서브쿼리 두 겹을 쓰시오. 안쪽에서 부서별 평균 급여를 계산하고, 중간에서 500만 원 초과만 남기며, 바깥에서 부서ID·평균 급여를 평균 내림차순, 동률이면 부서ID 오름차순으로 조회하시오.

-- 모범답안

SELECT department_id, avg_salary
FROM (
    SELECT department_id, avg_salary
    FROM (
        SELECT department_id, AVG(salary) AS avg_salary
        FROM employees GROUP BY department_id
    ) AS t1
    WHERE avg_salary > 5000000
) AS t2
ORDER BY avg_salary DESC, department_id NULLS LAST;

-- 예상 실행 결과 | 총 4행 중 앞 3행
-- department_id | avg_salary
-- 10 | 6133333.333333333333
-- 40 | 5743750.000000000000
-- 50 | 5381818.181818181818

-- 풀이 확인: t1에서 부서별 평균을 구하고, t2에서 500만 원 초과를 남긴다. 가장 바깥 SELECT에서 평균이 높은 순으로 정렬한다.
