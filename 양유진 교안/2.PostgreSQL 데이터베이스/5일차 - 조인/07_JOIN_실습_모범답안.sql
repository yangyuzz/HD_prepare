-- ============================================================================
-- PostgreSQL · hd · 7장 JOIN · 실습 모범답안 (49문항)
-- ============================================================================
-- DBeaver에서 hd 데이터베이스에 연결하세요. 결과 확인은 hd_sample_data.sql 초기 데이터 기준입니다.
-- 원하는 SQL 문장에 커서를 두고 Ctrl+Enter로 한 문장씩 실행하세요.
-- 한 문항에 SQL이 여러 개 있으면 각각 실행해 결과를 비교하세요.
-- 01 JOIN 기초와 연결 키

-- [실습 01] 직원 원본의 행 수 확인  |  관련 교안 p.5~6
-- 문제: JOIN 전 데이터의 기준 행 수를 확인한다.
-- 해설: COUNT(*)는 employees에 저장된 직원 행을 모두 센다.
-- 초기 데이터 확인 · 1행 · 직원수=69
SELECT COUNT(*) AS 직원수 FROM employees;

-- [실습 02] 부서 원본의 행 수 확인  |  관련 교안 p.5~6
-- 문제: 직원과 연결할 부서 테이블의 행 수를 확인한다.
-- 해설: 부서 테이블의 9행을 이후 JOIN 결과와 비교할 기준으로 삼는다.
-- 초기 데이터 확인 · 1행 · 부서수=9
SELECT COUNT(*) AS 부서수 FROM departments;

-- [실습 03] INNER JOIN의 첫 실행  |  관련 교안 p.7~9,13
-- 문제: 직원 사번·이름·부서명을 연결하여 5명 출력한다.
-- 해설: INNER JOIN은 department_id가 같은 직원과 부서만 연결한다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 5;

-- [실습 04] ON 연결 키 이해  |  관련 교안 p.7~9
-- 문제: 직원 테이블의 department_id와 부서 테이블의 department_id를 연결한다.
-- 해설: ON에는 같은 부서를 뜻하는 두 department_id를 비교하는 조건을 쓴다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (100, 10, 경영지원팀 / 101, 10, 경영지원팀)
SELECT e.employee_id, e.department_id, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 5;

-- [실습 05] 별칭이 없는 쿼리와 있는 쿼리  |  관련 교안 p.9~10
-- 문제: 같은 결과를 만드는 두 SQL을 차례대로 실행하고 비교한다.
-- 해설: employees와 e, departments와 d는 각각 같은 테이블을 가리킨다. 두 결과는 같다.
-- [결과 1] 초기 데이터 확인 · 3행 · 앞 2행 (100, 경영지원팀 / 101, 경영지원팀)
SELECT employees.employee_id, departments.department_name
FROM employees
JOIN departments
    ON employees.department_id = departments.department_id
ORDER BY employees.employee_id
LIMIT 3;

-- [결과 2] 초기 데이터 확인 · 3행 · 앞 2행 (100, 경영지원팀 / 101, 경영지원팀)
SELECT e.employee_id, d.department_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 3;

-- [실습 06] JOIN 후 WHERE 적용  |  관련 교안 p.9,31
-- 문제: 재직 직원만 대상으로 사번·이름·부서명 5행을 확인한다.
-- 해설: ON에서 부서를 연결하고 WHERE에서 재직 상태인 행만 남긴다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE e.employment_status = '재직'
ORDER BY e.employee_id
LIMIT 5;

-- [실습 07] 직무명 JOIN  |  관련 교안 p.7~10,14
-- 문제: 직원에게 지정된 직무 이름을 jobs에서 가져온다.
-- 해설: 직원의 job_id를 jobs의 job_id와 연결하면 직무명을 가져올 수 있다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 민수, 대표이사 / 101, 서연, 팀장)
SELECT e.employee_id, e.first_name, j.job_title
FROM employees e
JOIN jobs j ON e.job_id = j.job_id
ORDER BY e.employee_id
LIMIT 6;

-- [실습 08] JOIN의 결과 행 수 비교  |  관련 교안 p.6,13
-- 문제: WHERE 없는 INNER JOIN 결과 행 수를 직접 센다.
-- 해설: 직원 69명 중 부서가 매칭된 67명만 남는다.
-- 초기 데이터 확인 · 1행 · 매칭직원수=67
SELECT COUNT(*) AS 매칭직원수
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id;

-- 02 JOIN의 종류와 매칭되지 않는 데이터

-- [실습 09] JOIN과 INNER JOIN 비교  |  관련 교안 p.13~14
-- 문제: INNER 키워드를 생략해도 동일한 건수인지 확인한다.
-- 해설: JOIN이라고만 쓰면 INNER JOIN과 같은 방식으로 동작한다.
-- [결과 1] 초기 데이터 확인 · 1행 · 일반_JOIN_건수=67
SELECT COUNT(*) AS "일반_JOIN_건수"
FROM employees e
JOIN departments d ON e.department_id = d.department_id;

-- [결과 2] 초기 데이터 확인 · 1행 · INNER_JOIN_건수=67
SELECT COUNT(*) AS "INNER_JOIN_건수"
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- [실습 10] LEFT JOIN으로 직원 전체 보존  |  관련 교안 p.12,15
-- 문제: 부서가 없는 직원을 포함하여 69명 모두 조회되는지 확인한다.
-- 해설: 왼쪽 employees의 모든 행을 보존한다. 부서를 매칭하지 못하면 부서명은 NULL이다.
-- 초기 데이터 확인 · 69행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- [실습 11] LEFT JOIN으로 부서 미배정 직원 찾기  |  관련 교안 p.16~17
-- 문제: 오른쪽 부서 키가 NULL인 직원만 조회한다.
-- 해설: 매칭을 확인할 때는 오른쪽 부서의 기본 키인 d.department_id에 IS NULL을 적용한다.
-- 초기 데이터 확인 · 2행 · 앞 2행 (167, 소율, NULL / 168, 보라, NULL)
SELECT e.employee_id, e.first_name, e.department_id
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_id IS NULL
ORDER BY e.employee_id;

-- [실습 12] 직원이 없는 부서 찾기  |  관련 교안 p.16~17
-- 문제: 부서 전체를 기준으로 직원 없는 부서만 조회한다.
-- 해설: 부서를 왼쪽에 두고 직원 번호가 NULL인 행을 찾으면 빈 부서가 나온다.
-- 초기 데이터 확인 · 1행 · department_id=90, department_name=신사업기획팀
SELECT d.department_id, d.department_name
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;

-- [실습 13] RIGHT JOIN으로 전체 부서 유지  |  관련 교안 p.18
-- 문제: 직원 정보가 없는 부서도 남는 RIGHT JOIN의 총 행 수를 센다.
-- 해설: 직원이 매칭된 67행과 빈 부서 1행이 합쳐져 68행이다.
-- 초기 데이터 확인 · 1행 · 결과행수=68
SELECT COUNT(*) AS 결과행수
FROM employees e
RIGHT JOIN departments d
    ON e.department_id = d.department_id;

-- [실습 14] RIGHT JOIN을 LEFT JOIN으로 바꾸기  |  관련 교안 p.18
-- 문제: 두 쿼리가 같은 결과를 만드는지 확인한다.
-- 해설: 테이블 순서를 바꾸고 RIGHT JOIN을 LEFT JOIN으로 바꾸면 보존하는 부서가 같다.
-- [결과 1] 초기 데이터 확인 · 7행 · 앞 2행 (10, 경영지원팀, 100 / 10, 경영지원팀, 101)
SELECT d.department_id, d.department_name, e.employee_id
FROM employees e
RIGHT JOIN departments d
    ON e.department_id = d.department_id
ORDER BY d.department_id, e.employee_id NULLS LAST
LIMIT 7;

-- [결과 2] 초기 데이터 확인 · 7행 · 앞 2행 (10, 경영지원팀, 100 / 10, 경영지원팀, 101)
SELECT d.department_id, d.department_name, e.employee_id
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
ORDER BY d.department_id, e.employee_id NULLS LAST
LIMIT 7;

-- [실습 15] FULL OUTER JOIN 전체 건수  |  관련 교안 p.19
-- 문제: 직원만 있는 경우와 부서만 있는 경우를 모두 보존한다.
-- 해설: 매칭 67행에 미배정 직원 2행과 직원 없는 부서 1행이 더해져 70행이다.
-- 초기 데이터 확인 · 1행 · 결과행수=70
SELECT COUNT(*) AS 결과행수
FROM employees e
FULL OUTER JOIN departments d
    ON e.department_id = d.department_id;

-- [실습 16] FULL JOIN에서 매칭되지 않은 행 3개  |  관련 교안 p.19
-- 문제: 직원 또는 부서 한쪽에만 존재하는 행을 출력한다.
-- 해설: 한쪽의 기본 키가 NULL이면 그쪽 테이블에서 매칭된 행이 없었다는 뜻이다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (167, 소율, NULL, NULL / 168, 보라, NULL, NULL)
SELECT e.employee_id, e.first_name, d.department_id, d.department_name
FROM employees e
FULL OUTER JOIN departments d
    ON e.department_id = d.department_id
WHERE e.employee_id IS NULL OR d.department_id IS NULL
ORDER BY e.employee_id NULLS LAST, d.department_id NULLS LAST;

-- [실습 17] CROSS JOIN의 작은 예시  |  관련 교안 p.20
-- 문제: 사번 100,101 두 명과 부서 10,20,30 세 개의 모든 조합 6행을 확인한다.
-- 해설: 선택한 직원 2명과 부서 3개를 조합하면 6행이 된다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 10 / 100, 20)
SELECT e.employee_id, d.department_id
FROM employees e
CROSS JOIN departments d
WHERE e.employee_id IN (100, 101)
  AND d.department_id IN (10, 20, 30)
ORDER BY e.employee_id, d.department_id;

-- [실습 18] CROSS JOIN 전체 행 수  |  관련 교안 p.12,20
-- 문제: hd 직원 69명 × 부서 9개를 계산한다.
-- 해설: CROSS JOIN은 직원 한 명당 부서 9개를 모두 조합하므로 69 × 9 = 621행이다.
-- 초기 데이터 확인 · 1행 · 모든조합수=621
SELECT COUNT(*) AS 모든조합수
FROM employees CROSS
JOIN departments;

-- [실습 19] JOIN 종류별 행 수 나란히 비교  |  관련 교안 p.12,21
-- 문제: INNER·LEFT·RIGHT·FULL 결과 행 수를 각각 확인한다.
-- 해설: 직원과 부서 중 매칭되지 않은 쪽을 어디까지 보존하는지에 따라 행 수가 달라진다.
-- [결과 1] 초기 데이터 확인 · 1행 · inner_rows=67
SELECT COUNT(*) AS inner_rows FROM employees e INNER JOIN departments d ON e.department_id = d.department_id;

-- [결과 2] 초기 데이터 확인 · 1행 · left_rows=69
SELECT COUNT(*) AS left_rows FROM employees e LEFT JOIN departments d ON e.department_id = d.department_id;

-- [결과 3] 초기 데이터 확인 · 1행 · right_rows=68
SELECT COUNT(*) AS right_rows FROM employees e RIGHT JOIN departments d ON e.department_id = d.department_id;

-- [결과 4] 초기 데이터 확인 · 1행 · full_rows=70
SELECT COUNT(*) AS full_rows FROM employees e FULL JOIN departments d ON e.department_id = d.department_id;

-- 03 SELF JOIN, 여러 테이블 연결, 1:N 관계

-- [실습 20] SELF JOIN으로 직원과 상사 연결  |  관련 교안 p.23~24
-- 문제: 직원과 상사에 같은 employees를 각각 e, m으로 사용한다.
-- 해설: 직원 e의 manager_id에 상사의 사번이 저장되어 있으므로 m.employee_id와 연결한다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 민수, NULL / 101, 서연, 민수)
SELECT e.employee_id, e.first_name AS 직원, m.first_name AS 상사
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.employee_id
ORDER BY e.employee_id
LIMIT 6;

-- [실습 21] 상사가 없는 직원도 LEFT에 유지  |  관련 교안 p.23~24
-- 문제: manager_id가 NULL인 직원과 상사 컬럼이 NULL로 나오는 결과를 조회한다.
-- 해설: e.manager_id에 저장된 값이 NULL인 직원을 찾는다. LEFT JOIN으로 직원 행을 유지한다.
-- 초기 데이터 확인 · 1행 · employee_id=100, first_name=민수, 상사이름=NULL
SELECT e.employee_id, e.first_name, m.first_name AS 상사이름
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.employee_id
WHERE e.manager_id IS NULL
ORDER BY e.employee_id;

-- [실습 22] 직원·부서·도시 3개 테이블 연결  |  관련 교안 p.25~27
-- 문제: employees → departments → locations 순서로 연결해 도시명까지 가져온다.
-- 해설: 직원과 부서는 department_id로, 부서와 도시는 location_id로 연결한다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (100, 민수, 경영지원팀, 서울 / 101, 서연, 경영지원팀, 서울)
SELECT e.employee_id, e.first_name, d.department_name, l.city
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN locations l ON d.location_id = l.location_id
ORDER BY e.employee_id
LIMIT 7;

-- [실습 23] 직원·부서·참여·프로젝트 4개 JOIN  |  관련 교안 p.25~27
-- 문제: 프로젝트명이 포함된 실제 참여 기록을 8행 조회한다.
-- 해설: 직원과 참여 기록을 employee_id로, 참여 기록과 프로젝트를 project_id로 연결한다.
-- 초기 데이터 확인 · 8행 · 앞 2행 (101, 서연, 경영지원팀, 정보보안 점검 체계, PM / 102, 지훈, 인사팀, 통합 인사정보 시스템, PM)
SELECT e.employee_id, e.first_name, d.department_name,
       p.project_name, ep.project_role
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN employee_projects ep ON e.employee_id = ep.employee_id
JOIN projects p ON ep.project_id = p.project_id
ORDER BY e.employee_id, p.project_id
LIMIT 8;

-- [실습 24] 직원 104번의 1:N 결과  |  관련 교안 p.28
-- 문제: 직원 한 행이 3개 프로젝트 참여 행으로 확장되는 과정 확인.
-- 해설: 직원 한 명의 정보가 참여 기록 3행에 각각 연결된다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (104, 현우, 1 / 104, 현우, 4)
SELECT e.employee_id, e.first_name, ep.project_id
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
WHERE e.employee_id = 104
ORDER BY ep.project_id;

-- [실습 25] 행 수와 고유 직원 수 비교  |  관련 교안 p.29
-- 문제: JOIN 결과 102행과 고유 참여 직원 59명이 서로 다른지 확인.
-- 해설: COUNT(*)는 참여 기록을 세고, COUNT(DISTINCT e.employee_id)는 참여한 사람을 한 번씩 센다.
-- 초기 데이터 확인 · 1행 · 참여행수=102, 고유직원수=59
SELECT COUNT(*) AS 참여행수,
       COUNT(DISTINCT e.employee_id) AS 고유직원수
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id;

-- [실습 26] 프로젝트별 참여자 수 집계  |  관련 교안 p.25~29
-- 문제: 프로젝트 ID 1~5의 참가 직원 수를 GROUP BY로 집계한다.
-- 해설: 오른쪽의 직원 키를 세면 참여 기록이 없는 프로젝트도 0명으로 표시된다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (1, 고객관리 CRM 개선, 7 / 2, 통합 인사정보 시스템, 8)
SELECT p.project_id, p.project_name,
       COUNT(ep.employee_id) AS 참여자수
FROM projects p
LEFT JOIN employee_projects ep
    ON p.project_id = ep.project_id
WHERE p.project_id BETWEEN 1 AND 5
GROUP BY p.project_id, p.project_name
ORDER BY p.project_id;

-- [실습 27] 급여 이력과 JOIN하면 행이 증가  |  관련 교안 p.44~46
-- 문제: 한 직원에 급여 이력이 여러 건 매칭되는 1:N을 확인한다.
-- 해설: 출력 한 행은 급여 변경 1건이다. 이력 날짜 순으로 확인한다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (104, 현우, 2024-01-01, 7440000 / 104, 현우, 2025-01-01, 7720000)
SELECT e.employee_id, e.first_name, s.change_date, s.new_salary
FROM employees e
JOIN salary_history s
    ON e.employee_id = s.employee_id
WHERE e.employee_id = 104
ORDER BY s.change_date;

-- [실습 28] 복합 키의 중복 여부  |  관련 교안 p.25,46
-- 문제: employee_projects의 (직원ID, 프로젝트ID) 조합이 중복되는지 검사한다.
-- 해설: 직원ID와 프로젝트ID가 모두 같은 조합만 중복이다. 샘플의 복합 기본 키가 중복을 막는다.
-- 초기 데이터 확인 · 0행 (중복 없음)
SELECT employee_id, project_id, COUNT(*) AS 중복건수
FROM employee_projects
GROUP BY employee_id, project_id
HAVING COUNT(*) > 1
ORDER BY employee_id, project_id;

-- 04 ON과 WHERE 조건의 위치

-- [실습 29] INNER JOIN: ON에 프로젝트 조건  |  관련 교안 p.31~32
-- 문제: 프로젝트 1의 참여자만 매칭, 7행을 확인한다.
-- 해설: INNER JOIN의 ON에 프로젝트 번호 조건을 추가하면 1번 참여 기록만 매칭된다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (104, 1 / 123, 1)
SELECT e.employee_id, ep.project_id
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id AND ep.project_id = 1
ORDER BY e.employee_id;

-- [실습 30] INNER JOIN: WHERE에 프로젝트 조건  |  관련 교안 p.31~32
-- 문제: 위 쿼리와 결과가 같은지 비교한다.
-- 해설: 이 INNER JOIN에서는 같은 오른쪽 필터를 WHERE에 두어도 결과가 같다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (104, 1 / 123, 1)
SELECT e.employee_id, ep.project_id
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1
ORDER BY e.employee_id;

-- [실습 31] LEFT JOIN: ON 조건은 직원 전원 유지  |  관련 교안 p.33~35
-- 문제: 프로젝트 1번을 ON에 놓아 전체 직원 69명을 유지한다.
-- 해설: ON에서 1번 프로젝트만 매칭한 뒤, 연결되지 않은 직원도 LEFT JOIN으로 보존한다.
-- 초기 데이터 확인 · 69행 · 앞 2행 (100, NULL / 101, NULL)
SELECT e.employee_id, ep.project_id
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id AND ep.project_id = 1
ORDER BY e.employee_id;

-- [실습 32] LEFT JOIN: WHERE 조건은 일부 직원 제거  |  관련 교안 p.33~35
-- 문제: 프로젝트 1번을 WHERE에 놓아 참여자 7명만 남긴다.
-- 해설: WHERE의 ep.project_id = 1은 조인 후 오른쪽 값이 NULL인 행을 제외한다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (104, 1 / 123, 1)
SELECT e.employee_id, ep.project_id
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1
ORDER BY e.employee_id;

-- [실습 33] LEFT JOIN으로 1번 프로젝트 미참여자  |  관련 교안 p.34~36
-- 문제: ON으로 1번 프로젝트만 매칭하고 오른쪽이 NULL인 직원만 골라낸다.
-- 해설: ON에서 1번 참여 여부를 확인하고, 오른쪽 직원 키가 NULL인 행을 고른다.
-- 초기 데이터 확인 · 62행 · 앞 2행 (100, 민수 / 101, 서연)
SELECT e.employee_id, e.first_name
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id AND ep.project_id = 1
WHERE ep.employee_id IS NULL
ORDER BY e.employee_id;

-- [실습 34] ON vs WHERE 결과 건수 확인  |  관련 교안 p.33~36
-- 문제: ON 조건과 WHERE 조건 두 SQL의 COUNT를 비교한다.
-- 해설: 같은 조건을 ON에 둔 결과는 69행이고, WHERE에 둔 결과는 7행이다.
-- [결과 1] 초기 데이터 확인 · 1행 · ON조건_행수=69
SELECT COUNT(*) AS "ON조건_행수"
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id AND ep.project_id = 1;

-- [결과 2] 초기 데이터 확인 · 1행 · WHERE조건_행수=7
SELECT COUNT(*) AS "WHERE조건_행수"
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1;

-- 05 JOIN과 집합 연산

-- [실습 35] JOIN: 행과 열의 결과 변화  |  관련 교안 p.37~38
-- 문제: 직원과 부서가 연결되면서 department_name 열이 늘어나는 예시를 확인한다.
-- 해설: SELECT에 부서 테이블의 department_name을 추가하면 직원 정보 옆에 부서명을 보여줄 수 있다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (104, 현우, 40, 개발팀 / 105, 지은, 50, 데이터분석팀)
SELECT e.employee_id, e.first_name, e.department_id, d.department_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
WHERE e.employee_id IN (104, 105, 123)
ORDER BY e.employee_id;

-- [실습 36] UNION: 프로젝트 1·2 참여 사번 합집합  |  관련 교안 p.39~41
-- 문제: 두 프로젝트 참여자 명단을 합쳐 중복 제거 후 조회한다.
-- 해설: UNION은 두 목록을 합친 뒤 같은 사번을 한 번만 남긴다.
-- 초기 데이터 확인 · 14행 · 앞 2행 (102 / 104)
SELECT employee_id FROM employee_projects WHERE project_id = 1
UNION
SELECT employee_id FROM employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- [실습 37] UNION ALL: 중복까지 유지  |  관련 교안 p.38~41
-- 문제: 동일 명단을 UNION ALL로 결합하여 123번이 두 번 나오는지 확인한다.
-- 해설: UNION ALL은 중복을 포함하므로 두 프로젝트에 참여한 123번이 두 번 나온다.
-- 초기 데이터 확인 · 15행 · 앞 2행 (102 / 104)
SELECT employee_id FROM employee_projects WHERE project_id = 1
UNION ALL
SELECT employee_id FROM employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- [실습 38] INTERSECT: 두 프로젝트 공통 직원  |  관련 교안 p.39~42
-- 문제: 프로젝트 1과 2에 모두 참여한 사번만 출력한다.
-- 해설: INTERSECT는 두 목록에 모두 있는 사번만 남긴다.
-- 초기 데이터 확인 · 1행 · employee_id=123
SELECT employee_id FROM employee_projects WHERE project_id = 1
INTERSECT
SELECT employee_id FROM employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- [실습 39] EXCEPT: 1번에만 참여한 직원  |  관련 교안 p.39~42
-- 문제: 프로젝트 1에서 2번 프로젝트 참여 사번을 뺀다.
-- 해설: EXCEPT는 첫 번째 목록에서 두 번째 목록을 뺀다. 순서를 바꾸면 질문이 달라진다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (104 / 130)
SELECT employee_id FROM employee_projects WHERE project_id = 1
EXCEPT
SELECT employee_id FROM employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- [실습 40] EXCEPT로 직원 없는 부서 번호 찾기  |  관련 교안 p.39~42
-- 문제: 부서 목록에서 직원이 배정된 부서 번호를 뺀다.
-- 해설: 전체 부서 번호 목록에서 직원에게 배정된 부서 번호를 빼면 빈 부서가 남는다.
-- 초기 데이터 확인 · 1행 · department_id=90
SELECT department_id FROM departments
EXCEPT
SELECT department_id FROM employees WHERE department_id IS NOT NULL
ORDER BY department_id;

-- [실습 41] 집합 연산의 컬럼 수 오류 관찰  |  관련 교안 p.43
-- 문제: 잘못된 SQL은 주석으로 두고, 올바른 SQL만 실행한다.
-- 해설: 집합 연산 양쪽의 컬럼 수는 같아야 하고 대응하는 위치의 자료형은 호환되어야 한다.
-- 실행하지 말 것: UNION 양쪽의 컬럼 개수가 다름
-- SELECT employee_id, first_name FROM employees
-- UNION
-- SELECT employee_id FROM employee_projects;
-- 초기 데이터 확인 · 6행 · 앞 2행 (100 / 101)
SELECT employee_id FROM employees
UNION
SELECT employee_id FROM employee_projects
ORDER BY employee_id
LIMIT 6;

-- 06 행 단위와 연결 키 검증

-- [실습 42] 직원·프로젝트의 행 단위 정의  |  관련 교안 p.44~47
-- 문제: employee_projects 한 행이 특정 직원의 특정 프로젝트 참여라는 점을 살펴본다.
-- 해설: 참여 테이블의 한 행은 직원 1명과 프로젝트 1개의 참여 관계다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (104, 1, PM / 104, 4, PM)
SELECT employee_id, project_id, project_role
FROM employee_projects
WHERE employee_id = 104
ORDER BY project_id;

-- [실습 43] 잘못된 연결: 부서만으로 연결  |  관련 교안 p.45~46
-- 문제: 직원과 프로젝트를 부서 ID만으로 연결해 잘못 부풀어 오른 건수를 본다.
-- 해설: 아래 쿼리는 같은 부서의 직원을 그 부서 소속 프로젝트마다 붙이는 오답 예시다.
-- 초기 데이터 확인 · 1행 · 잘못된_부서연결_행수=136
SELECT COUNT(*) AS 잘못된_부서연결_행수
FROM employees e
JOIN projects p
    ON e.department_id = p.department_id;

-- [실습 44] 올바른 연결: 실제 참여 관계 이용  |  관련 교안 p.25~29,45~46
-- 문제: employee_projects를 거치면 실제 참여 기록 건수를 얻는다.
-- 해설: 참여 테이블을 거쳐 실제 직원·프로젝트 조합을 센다.
-- 초기 데이터 확인 · 1행 · 실제_프로젝트참여_행수=102
SELECT COUNT(*) AS 실제_프로젝트참여_행수
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
JOIN projects p ON ep.project_id = p.project_id;

-- [실습 45] ON 누락 문법 오류 확인  |  관련 교안 p.48
-- 문제: 실행 오류 예시는 주석으로 두고 올바른 ON 구문을 실행한다.
-- 해설: 일반 JOIN의 연결 조건은 ON 또는 USING으로 지정할 수 있다.
-- 실행 금지: 일반 JOIN에 조건이 빠져 있음
-- SELECT * FROM employees e JOIN departments d;
-- 초기 데이터 확인 · 3행 · 앞 2행 (100, 경영지원팀 / 101, 경영지원팀)
SELECT e.employee_id, d.department_name
FROM employees e
JOIN departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 3;

-- [실습 46] 컬럼 이름 모호성 오류 확인  |  관련 교안 p.49
-- 문제: 두 테이블에 모두 employee_id가 있어 별칭이 필요함을 확인한다.
-- 해설: 두 테이블에 같은 이름의 열이 있을 때 e.employee_id처럼 출처를 지정한다.
-- 실행 금지: employee_id는 두 테이블에 있어 모호함
-- SELECT employee_id FROM employees e JOIN employee_projects ep
--   ON e.employee_id=ep.employee_id;
-- 초기 데이터 확인 · 5행 · 앞 2행 (101, 12 / 102, 2)
SELECT e.employee_id, ep.project_id
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
ORDER BY e.employee_id, ep.project_id
LIMIT 5;

-- [실습 47] 오류: 서로 다른 의미의 키 연결  |  관련 교안 p.46,50
-- 문제: 직원 사번과 프로젝트 ID는 서로 다른 의미라 JOIN 키가 될 수 없음을 확인한다.
-- 해설: 두 열 모두 정수이므로 잘못된 비교도 실행된다. 사번은 참여 테이블의 사번과 비교한다.
-- [결과 1] 초기 데이터 확인 · 1행 · 잘못된키_결과건수=0
SELECT COUNT(*) AS 잘못된키_결과건수
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.project_id;

-- [결과 2] 초기 데이터 확인 · 1행 · 올바른키_결과건수=102
SELECT COUNT(*) AS 올바른키_결과건수
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id;

-- [실습 48] 급여 이력 JOIN의 행 수와 고유 직원 수  |  관련 교안 p.44~47
-- 문제: 1:N 조인 결과는 이력건수, DISTINCT 직원 수는 별도 지표임을 확인한다.
-- 해설: 한 직원에게 여러 급여 이력이 연결될 수 있으므로 이력 건수와 직원 수를 각각 센다.
-- 초기 데이터 확인 · 1행 · 급여이력행수=167, 대상직원수=62
SELECT COUNT(*) AS 급여이력행수, COUNT(DISTINCT e.employee_id) AS 대상직원수
FROM employees e
JOIN salary_history sh
    ON e.employee_id = sh.employee_id;

-- [실습 49] JOIN 5단계 검증 마무리  |  관련 교안 p.46~50
-- 문제: 조회 목표·키·행 단위를 점검하고 COUNT 3가지를 비교한다.
-- 해설: 조회 목적, 테이블, 연결 키, 결과 한 행의 의미, 행 수를 차례로 점검한다.
-- [결과 1] 초기 데이터 확인 · 1행 · 원본직원수=69
SELECT COUNT(*) AS 원본직원수 FROM employees;

-- [결과 2] 초기 데이터 확인 · 1행 · JOIN참여행수=102, 참여직원수=59
SELECT COUNT(*) AS "JOIN참여행수", COUNT(DISTINCT e.employee_id) AS 참여직원수
FROM employees e
JOIN employee_projects ep
    ON e.employee_id = ep.employee_id;
