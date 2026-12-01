-- ============================================================================
-- PostgreSQL · hd · 7장 JOIN · 과제 모범답안 (15문항)
-- ============================================================================
-- DBeaver에서 hd 데이터베이스에 연결하세요. 결과 확인은 hd_sample_data.sql 초기 데이터 기준입니다.
-- 원하는 SQL 문장에 커서를 두고 Ctrl+Enter로 한 문장씩 실행하세요.
-- 한 문항에 SQL이 여러 개 있으면 각각 실행해 결과를 비교하세요.
-- 01 JOIN 기본과 매칭되지 않는 데이터

-- [과제 01] 신입 사원의 부서명 조회  |  관련 교안 p.9~16
-- 문제: 2026년 입사한 직원의 사번·이름·입사일·부서명을 출력하라. 부서가 없어도 남기며 사번 오름차순 상위 8행.
-- 해설: 2026년 1월 1일 이상, 2027년 1월 1일 미만으로 범위를 잡는다. 사번 순으로 최대 8행을 반환한다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (111, 다은, 2026-10-06, 경영지원팀 / 120, 재현, 2026-03-15, 재무팀)
SELECT e.employee_id, e.first_name, e.hire_date, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE e.hire_date >= DATE '2026-01-01'
  AND e.hire_date <  DATE '2027-01-01'
ORDER BY e.employee_id
LIMIT 8;

-- [과제 02] 부서와 도시를 함께 출력  |  관련 교안 p.8,25~27
-- 문제: 모든 9개 부서의 부서ID, 부서명, 도시명을 조회하라. 부서번호 오름차순.
-- 해설: 부서가 왼쪽이므로 해당 부서에 도시 정보가 없어도 1행이 남는다.
-- 초기 데이터 확인 · 9행 · 앞 2행 (10, 경영지원팀, 서울 / 20, 인사팀, 서울)
SELECT d.department_id, d.department_name, l.city
FROM departments d
LEFT JOIN locations l
    ON d.location_id = l.location_id
ORDER BY d.department_id;

-- [과제 03] 부서별 직원 수 (빈 부서 포함)  |  관련 교안 p.15~17,29
-- 문제: 부서ID·부서명·인원수를 조회하라. 90번 부서도 0명으로 표시하고 부서ID 오름차순.
-- 해설: LEFT JOIN에서 빈 부서는 오른쪽 값이 NULL인 행으로 남는다. COUNT(e.employee_id)는 그 행을 세지 않는다.
-- 결과 확인: 90번 신사업기획팀의 직원수는 0이다.
-- 초기 데이터 확인 · 9행 · 앞 2행 (10, 경영지원팀, 6 / 20, 인사팀, 6)
SELECT d.department_id, d.department_name,
       COUNT(e.employee_id) AS 직원수
FROM departments d
LEFT JOIN employees e
    ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- [과제 04] 부서 없는 직원의 상세 목록  |  관련 교안 p.16
-- 문제: 부서가 없는 직원의 사번·이름·직무ID를 직원번호 오름차순 조회하라.
-- 해설: 오른쪽 부서의 기본 키가 NULL이면 매칭된 부서가 없다는 뜻이다.
-- 초기 데이터 확인 · 2행 · 앞 2행 (167, 소율, INTERN / 168, 보라, INTERN)
SELECT e.employee_id, e.first_name, e.job_id
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE d.department_id IS NULL
ORDER BY e.employee_id;

-- [과제 05] 도시가 판교인 직원 목록  |  관련 교안 p.25~27
-- 문제: 직원·부서·지역을 JOIN해 판교 근무자 사번·이름·부서명을 사번 오름차순 상위 8행 조회하라.
-- 해설: 직원의 근무 도시는 소속 부서에 연결된 location_id로 찾는다.
-- 초기 데이터 확인 · 8행 · 앞 2행 (104, 현우, 개발팀 / 105, 지은, 데이터분석팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
INNER JOIN departments d
    ON e.department_id = d.department_id
INNER JOIN locations l
    ON d.location_id = l.location_id
WHERE l.city = '판교'
ORDER BY e.employee_id
LIMIT 8;

-- 02 SELF JOIN, 여러 테이블 연결, 1:N 관계

-- [과제 06] 상사가 없는 직원  |  관련 교안 p.23~24
-- 문제: SELF LEFT JOIN을 이용해 상사가 매칭되지 않는 직원의 사번·이름을 조회하라.
-- 해설: 직원 e의 상사 번호로 사번을 연결한다. 오른쪽 m.employee_id가 NULL이면 매칭된 상사가 없다.
-- 초기 데이터 확인 · 1행 · employee_id=100, first_name=민수
SELECT e.employee_id, e.first_name
FROM employees e
LEFT JOIN employees m
    ON e.manager_id = m.employee_id
WHERE m.employee_id IS NULL
ORDER BY e.employee_id;

-- [과제 07] 특정 직원의 프로젝트 3건  |  관련 교안 p.25~29
-- 문제: 104번 직원의 사번·이름·프로젝트명·역할을 프로젝트ID 오름차순으로 조회하라.
-- 해설: 프로젝트명은 projects에서, 해당 직원의 참여 역할은 employee_projects에서 가져온다.
-- 초기 데이터 확인 · 3행 · 앞 2행 (104, 현우, 고객관리 CRM 개선, PM / 104, 현우, 전자결재 고도화, PM)
SELECT e.employee_id, e.first_name, p.project_name, ep.project_role
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
INNER JOIN projects p
    ON ep.project_id = p.project_id
WHERE e.employee_id = 104
ORDER BY p.project_id;

-- [과제 08] 직원별 참여 프로젝트 TOP 5  |  관련 교안 p.25~29
-- 문제: 프로젝트에 1번 이상 참여한 직원 중 참여 건수가 많은 상위 5명(사번·이름·참여건수)을 출력하라. 동률이면 사번 오름차순.
-- 해설: INNER JOIN으로 참여 기록이 있는 직원만 모은다. 건수가 같을 때는 사번이 작은 직원이 먼저 나온다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (123, 시우, 8 / 124, 민지, 5)
SELECT e.employee_id, e.first_name, COUNT(*) AS 참여건수
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name
ORDER BY 참여건수 DESC, e.employee_id
LIMIT 5;

-- [과제 09] 프로젝트별 배정 인원 조회  |  관련 교안 p.25~29
-- 문제: 프로젝트 1~5의 프로젝트 ID·이름·참여 인원 수를 출력하라. 프로젝트 ID 순.
-- 해설: 왼쪽 프로젝트를 보존하고 오른쪽 사번을 세어 참여자가 없을 때도 0명을 표시한다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (1, 고객관리 CRM 개선, 7 / 2, 통합 인사정보 시스템, 8)
SELECT p.project_id, p.project_name,
       COUNT(ep.employee_id) AS 참여자수
FROM projects p
LEFT JOIN employee_projects ep
    ON p.project_id = ep.project_id
WHERE p.project_id BETWEEN 1 AND 5
GROUP BY p.project_id, p.project_name
ORDER BY p.project_id;

-- [과제 10] 급여 이력 행 수 비교  |  관련 교안 p.44~47
-- 문제: employees와 salary_history JOIN 결과의 이력 행 수, 이력이 있는 고유 직원 수를 한 행으로 출력하라.
-- 해설: JOIN 결과 한 행은 급여 변경 이력 한 건이다. 같은 직원은 DISTINCT로 한 번만 센다.
-- 초기 데이터 확인 · 1행 · 이력행수=167, 해당직원수=62
SELECT COUNT(*) AS 이력행수,
       COUNT(DISTINCT e.employee_id) AS 해당직원수
FROM employees e
INNER JOIN salary_history sh
    ON e.employee_id = sh.employee_id;

-- 03 ON과 WHERE, 집합 연산, 연결 키 검증

-- [과제 11] 2번 프로젝트 참여 여부 표시  |  관련 교안 p.31~35
-- 문제: 직원 69명을 유지하면서 프로젝트 2번의 참여자는 참여, 나머지는 미참여로 표시한다. 사번 오름차순 10행. 조건은 ON에 둔다.
-- 해설: ON에서 2번 프로젝트만 연결한다. CASE로 참여 여부를 표시하고 마지막에 첫 10행만 보여준다.
-- 초기 데이터 확인 · 10행 · 앞 2행 (100, 민수, 미참여 / 101, 서연, 미참여)
SELECT e.employee_id, e.first_name,
       CASE
           WHEN ep.employee_id IS NOT NULL THEN '참여'
           ELSE '미참여'
       END AS 참여여부
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
   AND ep.project_id = 2
ORDER BY e.employee_id
LIMIT 10;

-- [과제 12] 2번 프로젝트 미참여 직원 수  |  관련 교안 p.33~36
-- 문제: LEFT JOIN + IS NULL을 사용해 프로젝트 2번에 참여하지 않은 직원 수를 출력하라.
-- 해설: 2번 프로젝트로 연결 대상을 제한한 뒤 오른쪽의 사번이 NULL인 직원만 센다.
-- 초기 데이터 확인 · 1행 · 미참여직원수=61
SELECT COUNT(*) AS 미참여직원수
FROM employees e
LEFT JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
   AND ep.project_id = 2
WHERE ep.employee_id IS NULL;

-- [과제 13] 프로젝트 1과 2의 공통·차이  |  관련 교안 p.40~42
-- 문제: 공통 참여 사번(INTERSECT)과 2번에만 참여한 사번(EXCEPT)을 각각 출력하라. 오름차순.
-- 해설: 공통 참여자를 구한 뒤, 2번 프로젝트 목록에서 1번 목록을 빼 2번에만 참여한 직원을 구한다.
-- [결과 1] 초기 데이터 확인 · 1행 · employee_id=123
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
INTERSECT
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
ORDER BY employee_id;

-- [결과 2] 초기 데이터 확인 · 7행 · 앞 2행 (102 / 113)
SELECT employee_id
FROM employee_projects
WHERE project_id = 2
EXCEPT
SELECT employee_id
FROM employee_projects
WHERE project_id = 1
ORDER BY employee_id;

-- [과제 14] UNION과 UNION ALL의 중복 비교  |  관련 교안 p.38~43
-- 문제: 프로젝트 1·2번 참여 사번을 UNION과 UNION ALL로 각각 연결하라. 숫자 대신 사번 목록 자체를 정렬해 출력.
-- 해설: 사번 목록을 순서대로 출력한다. 123번은 UNION에서 한 번, UNION ALL에서 두 번 나온다.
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

-- [과제 15] 잘못된 JOIN 키 수정 후 5행  |  관련 교안 p.45~50
-- 문제: 직원·프로젝트의 실제 참여 관계를 이용해 사번·이름·프로젝트ID를 상위 5행 출력하라. 직원 사번, 프로젝트ID 오름차순. 부서ID만으로 연결하면 틀린 결과임을 유의.
-- 해설: employee_projects의 사번과 프로젝트 번호를 각각 employees와 projects의 기본 키에 연결한다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (101, 서연, 12 / 102, 지훈, 2)
SELECT e.employee_id, e.first_name, p.project_id
FROM employees e
INNER JOIN employee_projects ep
    ON e.employee_id = ep.employee_id
INNER JOIN projects p
    ON ep.project_id = p.project_id
ORDER BY e.employee_id, p.project_id
LIMIT 5;
