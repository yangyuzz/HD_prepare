-- PostgreSQL 9장 · CTE와 WITH 문 · 실습 자가점검
-- hd 데이터베이스에서 먼저 문제를 풀고, 내 결과를 아래 모범 SQL과 비교하세요.
-- WITH부터 끝의 SELECT까지 하나의 문장으로 실행하세요. ①·②가 있으면 각각 실행하세요.
-- 예상 결과는 수업용 hd 샘플 데이터 기준입니다. … 표시가 있는 표는 일부 행입니다.


-- 실습-01 | WITH 기본 구조: 부서별 평균급여
-- 확인할 점 · WITH에서 부서별 인원과 평균급여를 구합니다. 바깥 SELECT에서 평균급여가 높은 4개 부서를 고릅니다.

-- 모범 SQL
WITH dept_salary AS (
    SELECT department_id,
           COUNT(*) AS staff_count,
           ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, staff_count, avg_salary
FROM dept_salary
ORDER BY avg_salary DESC, department_id
LIMIT 4;

-- 예상 결과
-- 전체 4행
-- department_id | staff_count | avg_salary
-- --------------+-------------+-----------
-- 10            | 6           | 6133333
-- 40            | 16          | 5743750
-- 50            | 11          | 5381818
-- 70            | 7           | 5100000

-- 실습-02 | 파생 테이블과 CTE: 같은 결과 비교
-- 확인할 점 · 두 쿼리에서 평균급여 기준과 부서번호 정렬을 같게 적용하면 같은 4행이 나옵니다.

-- 모범 SQL
-- ① 파생 테이블 방식: 괄호 안 SELECT부터 읽는다.
SELECT t.department_id, t.avg_salary
FROM (
    SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
) AS t
WHERE t.avg_salary >= 5000000
ORDER BY t.department_id;

-- ② WITH 방식: 위에서 이름을 정의하고 아래에서 사용한다.
WITH dept_salary AS (
    SELECT department_id, ROUND(AVG(salary), 0) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT department_id, avg_salary
FROM dept_salary
WHERE avg_salary >= 5000000
ORDER BY department_id;

-- 예상 결과
-- 1번째 SELECT 결과
-- 전체 4행
-- department_id | avg_salary
-- --------------+-----------
-- 10            | 6133333
-- 40            | 5743750
-- 50            | 5381818
-- 70            | 5100000
-- 2번째 SELECT 결과
-- 전체 4행
-- department_id | avg_salary
-- --------------+-----------
-- 10            | 6133333
-- 40            | 5743750
-- 50            | 5381818
-- 70            | 5100000

-- 실습-03 | 여러 CTE: 먼저 정의한 결과를 다음 단계에서 사용
-- 확인할 점 · 첫 CTE는 부서별 평균급여, 둘째 CTE는 그 평균급여들의 평균을 구합니다. 최종 비교는 반올림 전 값으로 합니다.

-- 모범 SQL
WITH dept_stats AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
),
baseline AS (
    SELECT AVG(avg_salary) AS avg_dept_salary
    FROM dept_stats
)
SELECT department_id, ROUND(avg_salary, 0) AS avg_salary
FROM dept_stats
WHERE avg_salary > (SELECT avg_dept_salary FROM baseline)
ORDER BY department_id;

-- 예상 결과
-- 전체 4행
-- department_id | avg_salary
-- --------------+-----------
-- 10            | 6133333
-- 40            | 5743750
-- 50            | 5381818
-- 70            | 5100000

-- 실습-04 | CTE의 참조 방향과 존재 범위
-- 확인할 점 · 뒤의 CTE가 앞서 정의한 CTE를 참조합니다. 세미콜론으로 문장이 끝나면 CTE 이름의 사용 범위도 끝납니다.

-- 모범 SQL
WITH dept_stats AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
),
higher_depts AS (
    SELECT department_id, avg_salary
    FROM dept_stats
    WHERE avg_salary >= 5000000
)
SELECT department_id, ROUND(avg_salary, 0) AS avg_salary
FROM higher_depts
ORDER BY department_id;

-- 예상 결과
-- 전체 4행
-- department_id | avg_salary
-- --------------+-----------
-- 10            | 6133333
-- 40            | 5743750
-- 50            | 5381818
-- 70            | 5100000

-- 실습-05 | CTE + JOIN: 프로젝트 참여 많은 직원
-- 확인할 점 · employee_projects에서 직원별 참여 건수를 먼저 구합니다. employees와 employee_id로 연결하고 3건 이상인지 확인합니다.

-- 모범 SQL
WITH participation AS (
    SELECT employee_id, COUNT(*) AS project_count
    FROM employee_projects
    GROUP BY employee_id
)
SELECT e.employee_id, e.first_name, p.project_count
FROM participation p
JOIN employees e ON p.employee_id = e.employee_id
WHERE p.project_count >= 3
ORDER BY p.project_count DESC, e.employee_id;

-- 예상 결과
-- 전체 8행
-- employee_id | first_name | project_count
-- ------------+------------+--------------
-- 123         | 시우         | 8
-- 124         | 민지         | 5
-- 138         | 주원         | 5
-- 139         | 혜원         | 5
-- 140         | 연우         | 5
-- 104         | 현우         | 3
-- …

-- 실습-06 | 하나의 CTE를 두 번 참조하기
-- 확인할 점 · 같은 CTE를 MAX와 MIN에 각각 사용합니다. 부서별 평균급여의 최고·최저가 한 행에 나와야 합니다.

-- 모범 SQL
WITH dept_stats AS (
    SELECT department_id, AVG(salary) AS avg_salary
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT ROUND((SELECT MAX(avg_salary) FROM dept_stats), 0) AS max_avg_salary,
       ROUND((SELECT MIN(avg_salary) FROM dept_stats), 0) AS min_avg_salary;

-- 예상 결과
-- 전체 1행
-- max_avg_salary | min_avg_salary
-- ---------------+---------------
-- 6133333        | 4216667

-- 실습-07 | 단계별 디버깅: 중간 결과 확인
-- 확인할 점 · 첫 쿼리는 전체 부서를 보여 주고, 둘째 쿼리는 직원이 10명 이상인 부서만 남깁니다. 각 쿼리에 WITH를 다시 씁니다.

-- 모범 SQL
-- ① 중간 결과 8개 부서 확인
WITH dept_stats AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT * FROM dept_stats ORDER BY department_id;

-- ② 조건을 추가해 최종 결과 확인
WITH dept_stats AS (
    SELECT department_id, COUNT(*) AS staff_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT * FROM dept_stats
WHERE staff_count >= 10
ORDER BY department_id;

-- 예상 결과
-- 1번째 SELECT 결과
-- 전체 8행
-- department_id | staff_count
-- --------------+------------
-- 10            | 6
-- 20            | 6
-- 30            | 6
-- 40            | 16
-- 50            | 11
-- 60            | 9
-- …
-- 2번째 SELECT 결과
-- 전체 2행
-- department_id | staff_count
-- --------------+------------
-- 40            | 16
-- 50            | 11

-- 실습-08 | CTE + JOIN 활용: 프로젝트 참여 인원
-- 확인할 점 · 프로젝트별 참여 건수를 구해 프로젝트 이름과 연결합니다. 참여 건수가 같으면 프로젝트 번호가 작은 행이 먼저 나옵니다.

-- 모범 SQL
WITH project_counts AS (
    SELECT project_id, COUNT(*) AS participant_count
    FROM employee_projects
    GROUP BY project_id
)
SELECT p.project_id, p.project_name, pc.participant_count
FROM project_counts pc
JOIN projects p ON pc.project_id = p.project_id
ORDER BY pc.participant_count DESC, p.project_id
LIMIT 5;

-- 예상 결과
-- 전체 5행
-- project_id | project_name | participant_count
-- -----------+--------------+------------------
-- 3          | 생산 데이터 대시보드  | 9
-- 2          | 통합 인사정보 시스템  | 8
-- 6          | 해외 영업시장 조사   | 8
-- 7          | 고객 문의 자동 분류  | 8
-- 10         | 모바일 서비스 개편   | 8
