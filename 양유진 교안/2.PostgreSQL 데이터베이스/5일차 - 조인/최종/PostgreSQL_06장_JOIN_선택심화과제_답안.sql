-- PostgreSQL 06장 | SQL JOIN | 선택심화과제 모범답안
-- 교안: PostgreSQL_06장_JOIN.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 실습과 기본과제를 마친 뒤 더 연습하고 싶은 학생이 골라서 푸는 선택심화과제 7문항입니다.
-- FULL OUTER JOIN, SELF JOIN 응용, 1:N JOIN 뒤 합계가 부풀려지는 문제, EXCEPT 응용을 다룹니다.
-- "원래 위치"는 이 문항이 원래 들어 있던 실습·기본과제 번호입니다(수정 전 파일 기준).
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 67 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 JOIN 종류(INNER/LEFT) → ON 조건 → WHERE 조건 순서로 다시 확인합니다.

-- -----------------------------------------------------------------------------

-- [선택심화 01] FULL OUTER JOIN에서 짝이 없는 행만
-- 원래 위치: 실습 08
-- 교안 설명: 19쪽
-- 문제: employees와 departments를 FULL OUTER JOIN한 결과에서 짝이 없는 행만 조회하는 SQL을 작성하시오.
-- 사번, 이름, 부서번호(d), 부서명을 조회하고, 사번 오름차순(NULL은 마지막)으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, d.department_id, d.department_name
FROM public.employees e
FULL OUTER JOIN public.departments d ON e.department_id = d.department_id
WHERE e.employee_id IS NULL
   OR d.department_id IS NULL
ORDER BY e.employee_id NULLS LAST;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_id | department_name 순서인지 확인하세요.
-- ③ 3행이 나오면 맞습니다. 직원만 있는 행 2개(167, 168) + 부서만 있는 행 1개(90번 신사업기획팀)

-- 예상 실행 결과 | 총 3행
-- employee_id | first_name | department_id | department_name
-- 167 | 소율 | NULL | NULL
-- 168 | 보라 | NULL | NULL
-- NULL | NULL | 90 | 신사업기획팀

-- -----------------------------------------------------------------------------

-- [선택심화 02] FULL JOIN 매칭 상태별 건수
-- 원래 위치: 기본과제 14
-- 교안 설명: 19 (4장 CASE·GROUP BY)쪽
-- 문제: employees와 departments를 FULL OUTER JOIN하고, 각 행을 매칭/직원만/부서만으로 분류해 상태별 건수를 조회하는 SQL을 작성하시오.
-- 건수 내림차순으로 정렬하시오.

-- 모범답안

SELECT CASE
         WHEN e.employee_id IS NULL THEN '부서만'
         WHEN d.department_id IS NULL THEN '직원만'
         ELSE '매칭'
       END AS 매칭상태,
       COUNT(*) AS 건수
FROM public.employees e
FULL OUTER JOIN public.departments d ON e.department_id = d.department_id
GROUP BY 매칭상태
ORDER BY 건수 DESC;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지 확인하세요.
-- ② 결과 표의 열이 매칭상태 | 건수 순서인지 확인하세요.
-- ③ 매칭 67, 직원만 2, 부서만 1 — 합계 70이면 맞습니다.

-- 예상 실행 결과 | 총 3행
-- 매칭상태 | 건수
-- 매칭 | 67
-- 직원만 | 2
-- 부서만 | 1

-- 다른 풀이: 한 행으로 보고 싶다면 COUNT(*) FILTER (교안 19쪽, 수업 예제 11)

-- -----------------------------------------------------------------------------

-- [선택심화 03] 상사와 부서가 다른 직원
-- 원래 위치: 실습 11
-- 교안 설명: 23~24쪽
-- 문제: SELF JOIN으로 직원의 부서번호와 상사의 부서번호가 다른 직원을 조회하는 SQL을 작성하시오.
-- 사번, 직원 이름, 직원 부서, 상사 이름, 상사 부서를 조회하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name AS 직원, e.department_id AS 직원부서,
       m.first_name AS 상사, m.department_id AS 상사부서
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
WHERE e.department_id <> m.department_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 7행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | 직원 | 직원부서 | 상사 | 상사부서 순서인지 확인하세요.
-- ③ 7행(팀장 102~108번)이 나오면 맞습니다.
-- ④ 부서가 없는 167·168번은 NULL <> 값 비교가 UNKNOWN이라 결과에서 빠집니다.

-- 예상 실행 결과 | 총 7행
-- employee_id | 직원 | 직원부서 | 상사 | 상사부서
-- 102 | 지훈 | 20 | 민수 | 10
-- 103 | 수빈 | 30 | 민수 | 10
-- 104 | 현우 | 40 | 민수 | 10
-- 105 | 지은 | 50 | 민수 | 10
-- 106 | 도윤 | 60 | 민수 | 10
-- 107 | 하린 | 70 | 민수 | 10
-- 108 | 준호 | 80 | 민수 | 10

-- 다른 풀이: NULL도 "다르다"로 보고 싶다면 IS DISTINCT FROM을 씁니다. → 9행
-- WHERE e.department_id IS DISTINCT FROM m.department_id

-- -----------------------------------------------------------------------------

-- [선택심화 04] 상사와 입사 연도 차이가 큰 직원 TOP 5
-- 원래 위치: 기본과제 12
-- 교안 설명: 23~24 (4장 ORDER BY·LIMIT)쪽
-- 문제: SELF JOIN으로 직원과 상사의 입사 연도 차이(직원 입사 연도 − 상사 입사 연도)를 구하고, 차이가 큰 직원 5명을 조회하는 SQL을 작성하시오.
-- 사번, 직원, 상사, 연도차이를 조회하고 연도차이 내림차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name AS 직원, m.first_name AS 상사,
       EXTRACT(YEAR FROM e.hire_date) - EXTRACT(YEAR FROM m.hire_date) AS 연도차이
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
ORDER BY 연도차이 DESC, e.employee_id
LIMIT 5;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 5행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | 직원 | 상사 | 연도차이 순서인지 확인하세요.
-- ③ 5행이 나오면 맞습니다. 연도차이 동점이 많으므로 사번 정렬까지 맞춰야 예상 결과와 같습니다.

-- 예상 실행 결과 | 총 5행
-- employee_id | 직원 | 상사 | 연도차이
-- 111 | 다은 | 서연 | 11
-- 167 | 소율 | 지훈 | 11
-- 113 | 유진 | 지훈 | 10
-- 116 | 건우 | 지훈 | 10
-- 120 | 재현 | 수빈 | 10

-- -----------------------------------------------------------------------------

-- [선택심화 05] 부서별 프로젝트 투입 급여 합계
-- 원래 위치: 기본과제 11
-- 교안 설명: 26 (4장 SUM)쪽
-- 문제: 부서명별로 프로젝트 투입급여 합계(급여 × 투입률 ÷ 100, 정수 반올림)를 조회하는 SQL을 작성하시오.
-- 투입급여합계 내림차순으로 정렬하시오.

-- 모범답안

SELECT d.department_name,
       ROUND(SUM(e.salary * ep.allocation_pct / 100.0), 0) AS 투입급여합계
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
GROUP BY d.department_name
ORDER BY 투입급여합계 DESC;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지 확인하세요.
-- ② 결과 표의 열이 department_name | 투입급여합계 순서인지 확인하세요.
-- ③ 첫 행이 개발팀이면 맞습니다. 투입급여는 참여 기록 1건마다 계산하므로 참여 기록 단위로 더하는 것이 맞습니다.

-- 예상 실행 결과 | 총 8행
-- department_name | 투입급여합계
-- 개발팀 | 84150000
-- 데이터분석팀 | 69010000
-- 인사팀 | 27730000
-- 영업팀 | 25810000
-- 경영지원팀 | 14960000
-- 마케팅팀 | 14800000
-- 재무팀 | 14020000
-- 고객지원팀 | 9940000

-- -----------------------------------------------------------------------------

-- [선택심화 06] JOIN 후 급여 합계가 부풀려지는 문제
-- 원래 위치: 기본과제 13
-- 교안 설명: 45~47 (4장 SUM)쪽
-- 문제: 개발팀(40번) 직원의 급여 합계를 (1) employees만으로, (2) employee_projects와 JOIN한 뒤 구하는 SQL 2개를 작성하시오.
-- 두 값이 다른 이유를 주석으로 쓰시오.

-- 모범답안

SELECT SUM(e.salary) AS 직원기준_급여합계
FROM public.employees e
WHERE e.department_id = 40;

SELECT SUM(e.salary) AS 조인후_급여합계
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE e.department_id = 40;

-- 결과 확인 방법
-- ① 결과 1은 1행, 결과 2은 1행인지 확인하세요. (SQL을 하나씩 실행)
-- ② 각 결과 표의 열 이름이 예상 결과 첫 줄과 같은지 확인하세요.
-- ③ (1) 91900000, (2) 179600000이 나오면 문제를 재현한 것입니다.

-- 예상 실행 결과 1 | 총 1행
-- 직원기준_급여합계
-- 91900000

-- 예상 실행 결과 2 | 총 1행
-- 조인후_급여합계
-- 179600000

-- 해설: 직원 1명이 여러 프로젝트에 참여하면 JOIN 후 그 직원의 행이 반복되어 급여가 여러 번 더해집니다.
--       또 참여 기록이 없는 직원은 INNER JOIN에서 빠져 합계에서 누락됩니다.
--       직원 단위 합계는 JOIN 전에 employees에서 구하고, 참여 단위 분석이 필요할 때만 JOIN합니다.

-- -----------------------------------------------------------------------------

-- [선택심화 07] 진행 중 프로젝트에 참여하지 않은 재직 직원
-- 원래 위치: 기본과제 15
-- 교안 설명: 16, 36, 42쪽
-- 문제: 재직 직원 중 상태가 진행인 프로젝트에 한 번도 참여하지 않은 직원 사번을 조회하는 SQL을 작성하시오.
-- 집합 연산 EXCEPT를 사용하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id
FROM public.employees e
WHERE e.employment_status = '재직'
EXCEPT
SELECT ep.employee_id
FROM public.employee_projects ep
JOIN public.projects p ON ep.project_id = p.project_id
WHERE p.project_status = '진행'
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 25행인지 확인하세요.
-- ② 결과 표의 열이 employee_id 순서인지 확인하세요.
-- ③ 결과의 각 사번이 진행 프로젝트(3, 5, 6, 7, 8, 10, 12, 13번) 참여 기록에 없는지 몇 명만 골라 확인해 보세요.

-- 예상 실행 결과 | 총 25행 (처음 6행 표시)
-- employee_id
-- 100
-- 103
-- 107
-- 116
-- 118
-- 119

-- 다른 풀이: LEFT JOIN + IS NULL — 진행 프로젝트 조건을 ON 안에 넣습니다.
-- SELECT e.employee_id FROM public.employees e
-- LEFT JOIN (public.employee_projects ep JOIN public.projects p ON ep.project_id = p.project_id AND p.project_status = '진행')
--        ON e.employee_id = ep.employee_id
-- WHERE e.employment_status = '재직' AND ep.employee_id IS NULL
-- ORDER BY e.employee_id;
-- 다른 풀이: NOT EXISTS (서브쿼리 장에서 다룸)
