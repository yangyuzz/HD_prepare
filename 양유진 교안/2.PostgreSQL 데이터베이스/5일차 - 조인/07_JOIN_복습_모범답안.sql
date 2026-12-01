-- ============================================================================
-- PostgreSQL · hd · 7장 JOIN · 복습 모범답안 (15문항)
-- ============================================================================
-- DBeaver에서 hd 데이터베이스에 연결하세요. 결과 확인은 hd_sample_data.sql 초기 데이터 기준입니다.
-- 원하는 SQL 문장에 커서를 두고 Ctrl+Enter로 한 문장씩 실행하세요.
-- 한 문항에 SQL이 여러 개 있으면 각각 실행해 결과를 비교하세요.
-- 01 JOIN 기초와 종류

-- [복습 01] 직원과 부서 INNER JOIN  |  관련 교안 p.7~15
-- 문제: 직원 사번, 이름, 부서명을 5행 조회하라. 직원 사번 오름차순.
-- 해설: 부서 번호가 연결된 직원만 남긴다. 사번 순으로 정렬한 뒤 5행을 고른다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
INNER JOIN departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 5;

-- [복습 02] 직무명 연결  |  관련 교안 p.7~10
-- 문제: 직원 100~105번의 사번, 이름, 직무명을 조회하라.
-- 해설: 직원의 job_id로 직무명을 가져온다. BETWEEN은 100과 105도 포함한다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 민수, 대표이사 / 101, 서연, 팀장)
SELECT e.employee_id, e.first_name, j.job_title
FROM employees e
INNER JOIN jobs j
    ON e.job_id = j.job_id
WHERE e.employee_id BETWEEN 100 AND 105
ORDER BY e.employee_id;

-- [복습 03] LEFT JOIN으로 전 직원 출력  |  관련 교안 p.15
-- 문제: 사번, 이름, 부서명을 LEFT JOIN으로 조회하라. 사번 오름차순.
-- 해설: employees가 왼쪽이므로 부서 미배정 직원도 남고, 해당 부서명은 NULL로 표시된다.
-- 초기 데이터 확인 · 69행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- [복습 04] 부서 미배정 직원 찾기  |  관련 교안 p.16~17
-- 문제: 직원에 매칭되는 부서가 없는 직원의 사번, 이름을 오름차순 조회하라.
-- 해설: 연결된 부서가 없으면 오른쪽 부서의 기본 키가 NULL이 된다.
-- 초기 데이터 확인 · 2행 · 앞 2행 (167, 소율 / 168, 보라)
SELECT e.employee_id, e.first_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_id IS NULL
ORDER BY e.employee_id;

-- [복습 05] 직원 없는 부서 찾기  |  관련 교안 p.16~17
-- 문제: 직원이 한 명도 없는 부서 ID와 부서명을 조회하라.
-- 해설: 부서 기준으로 연결한 뒤 오른쪽 직원의 기본 키가 NULL인 행을 고른다.
-- 초기 데이터 확인 · 1행 · department_id=90, department_name=신사업기획팀
SELECT d.department_id, d.department_name
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
WHERE e.employee_id IS NULL
ORDER BY d.department_id;

-- 02 SELF JOIN, 여러 테이블 연결, 1:N 관계

-- [복습 06] RIGHT를 LEFT로 읽기 쉽게  |  관련 교안 p.18
-- 문제: 오른쪽 departments를 모두 보존하는 RIGHT JOIN과 동등한 LEFT JOIN을 작성하라. 결과의 행 수만 반환.
-- 해설: departments를 왼쪽에 두어 빈 부서도 보존한다. COUNT(*)는 그 부서의 행도 센다.
-- 초기 데이터 확인 · 1행 · 결과행수=68
SELECT COUNT(*) AS 결과행수
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id;

-- [복습 07] FULL JOIN 비매칭 3행 찾기  |  관련 교안 p.19
-- 문제: 부서나 직원 중 한쪽이 없는 레코드만 사번·부서번호로 출력하라.
-- 해설: FULL OUTER JOIN에서 어느 한쪽의 기본 키가 NULL인 행만 남긴다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (167, NULL / 168, NULL)
SELECT e.employee_id, d.department_id
FROM employees e
FULL OUTER JOIN departments d
    ON e.department_id = d.department_id
WHERE e.employee_id IS NULL OR d.department_id IS NULL
ORDER BY e.employee_id NULLS LAST, d.department_id NULLS LAST;

-- [복습 08] SELF JOIN으로 직원·상사 이름  |  관련 교안 p.23~24
-- 문제: 100~105번 사번, 직원 이름, 상사 이름을 조회하라. 상사가 없어도 직원은 남긴다.
-- 해설: e는 직원, m은 상사다. LEFT JOIN으로 상사가 없는 100번 직원도 남긴다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 민수, NULL / 101, 서연, 민수)
SELECT e.employee_id, e.first_name AS 직원, m.first_name AS 상사
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.employee_id
WHERE e.employee_id BETWEEN 100 AND 105
ORDER BY e.employee_id;

-- [복습 09] 3개 테이블 JOIN  |  관련 교안 p.25~27
-- 문제: 직원 100~105번의 이름, 부서명, 근무 도시를 조회하라.
-- 해설: 직원과 부서는 부서ID로, 부서와 지역은 지역ID로 연결한다.
-- 초기 데이터 확인 · 6행 · 앞 2행 (100, 민수, 경영지원팀, 서울 / 101, 서연, 경영지원팀, 서울)
SELECT e.employee_id, e.first_name, d.department_name, l.city
FROM employees e
INNER JOIN departments d
    ON e.department_id = d.department_id
INNER JOIN locations l
    ON d.location_id = l.location_id
WHERE e.employee_id BETWEEN 100 AND 105
ORDER BY e.employee_id;

-- [복습 10] 1:N JOIN 결과 비교  |  관련 교안 p.28~29
-- 문제: employee_projects와 employees 연결 후 참여 행 수와 고유 직원 수를 한 행으로 출력하라.
-- 해설: 한 직원의 여러 참여 기록은 COUNT(*)에 각각 포함되고, DISTINCT로 세면 한 명이다.
-- 초기 데이터 확인 · 1행 · 참여행수=102, 고유직원수=59
SELECT COUNT(*) AS 참여행수,
       COUNT(DISTINCT e.employee_id) AS 고유직원수
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id;

-- 03 ON과 WHERE, 집합 연산, 연결 키 검증

-- [복습 11] LEFT JOIN의 ON 조건  |  관련 교안 p.31~35
-- 문제: 1번 프로젝트 매칭 조건을 ON에 두고 직원 수를 COUNT하라. 전체 직원 수가 유지되어야 한다.
-- 해설: ON에서 프로젝트 1번만 연결한다. LEFT JOIN으로 미참여 직원도 남는다.
-- 초기 데이터 확인 · 1행 · 직원행수=69
SELECT COUNT(*) AS 직원행수
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
   AND ep.project_id = 1;

-- [복습 12] LEFT JOIN의 WHERE 조건  |  관련 교안 p.31~35
-- 문제: 위와 같은 프로젝트 조건을 WHERE에 두고 직원 수를 COUNT하라.
-- 해설: WHERE에서 프로젝트 1번을 고르면 오른쪽 프로젝트 번호가 NULL인 행도 제외된다.
-- 초기 데이터 확인 · 1행 · 남은행수=7
SELECT COUNT(*) AS 남은행수
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1;

-- [복습 13] UNION vs UNION ALL  |  관련 교안 p.39~41
-- 문제: 프로젝트 1·2번 참여 사번을 합쳐 UNION과 UNION ALL 각각 조회하라. 사번 오름차순.
-- 해설: 두 쿼리에서 정렬 기준은 같다. UNION ALL에는 공통 참여자 123번이 두 번 나타난다.
-- [결과 1] 초기 데이터 확인 · 14행 · 앞 2행 (102 / 104)
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
UNION
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
ORDER BY employee_id;

-- [결과 2] 초기 데이터 확인 · 15행 · 앞 2행 (102 / 104)
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
UNION ALL
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
ORDER BY employee_id;

-- [복습 14] INTERSECT와 EXCEPT  |  관련 교안 p.40~42
-- 문제: 프로젝트 1·2번 공통 참여 사번을 INTERSECT로, 1번만 참여한 사번을 EXCEPT로 각각 출력하라.
-- 해설: 교집합에는 두 프로젝트가 모두 있어야 한다. 차집합은 1번 목록에서 2번 목록을 뺀다.
-- [결과 1] 초기 데이터 확인 · 1행 · employee_id=123
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
INTERSECT
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
ORDER BY employee_id;

-- [결과 2] 초기 데이터 확인 · 6행 · 앞 2행 (104 / 130)
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
EXCEPT
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
ORDER BY employee_id;

-- [복습 15] 정확한 참여 키 검증  |  관련 교안 p.44~50
-- 문제: 잘못된 부서 ID 연결(직원×프로젝트)과 실제 employee_projects 연결의 COUNT를 각각 작성하라.
-- 해설: 첫 쿼리는 같은 부서라는 이유로 연결한 오답 예시다. 두 번째 쿼리는 실제 참여 조합을 센다.
-- [결과 1] 초기 데이터 확인 · 1행 · 잘못연결건수=136
SELECT COUNT(*) AS 잘못연결건수
FROM employees e
INNER JOIN projects p
    ON e.department_id = p.department_id;

-- [결과 2] 초기 데이터 확인 · 1행 · 실제참여건수=102
SELECT COUNT(*) AS 실제참여건수
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
INNER JOIN projects p
    ON ep.project_id = p.project_id;
