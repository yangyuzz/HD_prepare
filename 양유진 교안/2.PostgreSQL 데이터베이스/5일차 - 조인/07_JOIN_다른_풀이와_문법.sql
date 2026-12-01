-- ============================================================================
-- PostgreSQL · hd · 7장 JOIN · 다른 풀이와 문법 (9가지)
-- ============================================================================
-- 문제를 기본 문법으로 풀어 본 뒤, 아래 쿼리와 결과를 비교하세요.
-- DBeaver에서 hd에 연결한 후, 원하는 문장을 Ctrl+Enter로 실행하세요.
-- 결과 확인은 hd_sample_data.sql 초기 데이터 기준입니다.

-- [다른 풀이 01] 같은 이름의 키를 USING으로 연결
-- 연결 문항: 복습 01 · 실습 03
-- 양쪽에 department_id가 있으므로 USING (department_id)로 동등 비교를 쓸 수 있다.
-- SELECT에 department_id를 단독으로 쓰면 USING이 합친 조인 키를 출력한다.
-- 초기 데이터 확인 · 5행 · 앞 2행 (100, 민수, 경영지원팀 / 101, 서연, 경영지원팀)
SELECT e.employee_id, e.first_name, d.department_name
FROM employees e
INNER JOIN departments d USING (department_id)
ORDER BY e.employee_id
LIMIT 5;

-- [다른 풀이 02] NOT EXISTS로 직원이 없는 부서 찾기
-- 연결 문항: 복습 05 · 실습 12
-- 각 부서에 해당하는 직원 행이 하나라도 있는지 검사한다. 직원이 없는 부서만 남긴다.
-- 초기 데이터 확인 · 1행 · department_id=90, department_name=신사업기획팀
SELECT d.department_id, d.department_name
FROM departments d
WHERE NOT EXISTS (
    SELECT 1
    FROM employees e
    WHERE e.department_id = d.department_id
)
ORDER BY d.department_id;

-- [다른 풀이 03] NOT EXISTS로 프로젝트 미참여 인원 세기
-- 연결 문항: 과제 12 · 실습 33의 응용
-- 서브쿼리 안에서 현재 직원의 사번과 프로젝트 번호를 함께 비교한다.
-- 조건에 맞는 참여 기록이 없을 때만 그 직원을 센다.
-- 초기 데이터 확인 · 1행 · 미참여직원수=61
SELECT COUNT(*) AS 미참여직원수
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM employee_projects ep
    WHERE ep.employee_id = e.employee_id
      AND ep.project_id = 2
);

-- [다른 풀이 04] EXISTS와 CASE로 참여 여부 표시
-- 연결 문항: 과제 11
-- EXISTS는 해당 직원의 2번 프로젝트 기록이 있는지를 TRUE 또는 FALSE로 돌려준다.
-- CASE로 표시 문구를 고른다. 사번 순으로 정렬한 뒤 첫 10행을 본다.
-- 초기 데이터 확인 · 10행 · 앞 2행 (100, 민수, 미참여 / 101, 서연, 미참여)
SELECT e.employee_id, e.first_name,
       CASE
           WHEN EXISTS (
               SELECT 1
               FROM employee_projects ep
               WHERE ep.employee_id = e.employee_id
                 AND ep.project_id = 2
           ) THEN '참여'
           ELSE '미참여'
       END AS 참여여부
FROM employees e
ORDER BY e.employee_id
LIMIT 10;

-- [다른 풀이 05] IN과 DISTINCT로 두 참여 목록 합치기
-- 연결 문항: 실습 36·37 · 복습 13 · 과제 14
-- 두 목록이 같은 테이블에 있으므로 IN (1, 2)로 한 번에 선택할 수 있다.
-- DISTINCT를 쓰면 UNION과 같고, 아래 두 번째 쿼리처럼 생략하면 UNION ALL과 같다.
-- [결과 1] 초기 데이터 확인 · 14행 · 앞 2행 (102 / 104)
SELECT DISTINCT employee_id
FROM employee_projects
WHERE project_id IN (1, 2)
ORDER BY employee_id;

-- [결과 2] 초기 데이터 확인 · 15행 · 앞 2행 (102 / 104)
SELECT employee_id
FROM employee_projects
WHERE project_id IN (1, 2)
ORDER BY employee_id;

-- [다른 풀이 06] GROUP BY와 HAVING으로 공통 참여자 찾기
-- 연결 문항: 실습 38 · 복습 14의 첫 쿼리 · 과제 13의 첫 쿼리
-- 1번과 2번 참여 기록만 남긴 뒤 사번별로 묶는다.
-- 서로 다른 프로젝트 번호가 2개인 직원은 두 프로젝트에 모두 참여했다.
-- 초기 데이터 확인 · 1행 · employee_id=123
SELECT employee_id
FROM employee_projects
WHERE project_id IN (1, 2)
GROUP BY employee_id
HAVING COUNT(DISTINCT project_id) = 2
ORDER BY employee_id;

-- [다른 풀이 07] NOT EXISTS로 2번 프로젝트에만 참여한 직원 찾기
-- 연결 문항: 과제 13의 두 번째 쿼리
-- 2번 프로젝트 참여자 중 같은 사번의 1번 프로젝트 기록이 없는 직원만 남긴다.
-- 샘플 DB의 복합 기본 키가 같은 직원의 동일 프로젝트 중복 참여 기록을 막는다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (102 / 113)
SELECT p2.employee_id
FROM employee_projects p2
WHERE p2.project_id = 2
  AND NOT EXISTS (
      SELECT 1
      FROM employee_projects p1
      WHERE p1.employee_id = p2.employee_id
        AND p1.project_id = 1
  )
ORDER BY p2.employee_id;

-- [다른 풀이 08] WITH로 부서별 집계를 만든 뒤 연결
-- 연결 문항: 과제 03
-- 먼저 직원만 부서별로 집계한 뒤 그 결과를 부서 목록에 LEFT JOIN한다.
-- 빈 부서는 집계 행이 없으므로 COALESCE로 실제 출력값을 0으로 표시한다.
-- 초기 데이터 확인 · 9행 · 앞 2행 (10, 경영지원팀, 6 / 20, 인사팀, 6)
WITH department_counts AS (
    SELECT department_id, COUNT(*) AS employee_count
    FROM employees
    WHERE department_id IS NOT NULL
    GROUP BY department_id
)
SELECT d.department_id, d.department_name,
       COALESCE(c.employee_count, 0) AS 직원수
FROM departments d
LEFT JOIN department_counts c
    ON d.department_id = c.department_id
ORDER BY d.department_id;

-- [다른 풀이 09] EXTRACT로 입사연도 비교
-- 연결 문항: 과제 01
-- 입사일에서 연도 부분을 꺼내 2026과 비교한다. 과제 01의 날짜 범위 방식과 결과가 같다.
-- 초기 데이터 확인 · 7행 · 앞 2행 (111, 다은, 2026-10-06, 경영지원팀 / 120, 재현, 2026-03-15, 재무팀)
SELECT e.employee_id, e.first_name, e.hire_date, d.department_name
FROM employees e
LEFT JOIN departments d
    ON e.department_id = d.department_id
WHERE EXTRACT(YEAR FROM e.hire_date) = 2026
ORDER BY e.employee_id
LIMIT 8;
