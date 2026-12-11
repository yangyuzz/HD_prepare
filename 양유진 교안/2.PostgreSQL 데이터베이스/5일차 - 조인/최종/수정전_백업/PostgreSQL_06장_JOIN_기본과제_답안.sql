-- PostgreSQL 06장 | SQL JOIN | 기본과제 모범답안
-- 교안: PostgreSQL_06장_JOIN.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 11·12·13·14·15번은 선택 도전이며, 나머지 10문항을 기본 제출합니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 67 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 JOIN 종류(INNER/LEFT) → ON 조건 → WHERE 조건 순서로 다시 확인합니다.

-- -----------------------------------------------------------------------------

-- [기본과제 01] 부서명별 직원 수와 평균 급여
-- 교안 설명: 9, 13 (4장 GROUP BY)쪽
-- 문제: 부서가 배정된 직원을 부서명별로 묶어 직원수와 평균급여(정수 반올림)를 조회하는 SQL을 작성하시오.
-- 직원수 내림차순, 부서명 오름차순으로 정렬하시오.

-- 모범답안

SELECT d.department_name, COUNT(*) AS 직원수,
       ROUND(AVG(e.salary), 0) AS 평균급여
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
GROUP BY d.department_name
ORDER BY 직원수 DESC, d.department_name;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지 확인하세요.
-- ② 결과 표의 열이 department_name | 직원수 | 평균급여 순서인지 확인하세요.
-- ③ 8행이 나오고 첫 행이 개발팀(16명)이면 맞습니다. 직원수를 모두 더하면 67입니다.

-- 예상 실행 결과 | 총 8행
-- department_name | 직원수 | 평균급여
-- 개발팀 | 16 | 5743750
-- 데이터분석팀 | 11 | 5381818
-- 영업팀 | 9 | 4888889
-- 마케팅팀 | 7 | 5100000
-- 경영지원팀 | 6 | 6133333
-- 고객지원팀 | 6 | 4216667
-- 인사팀 | 6 | 4350000
-- 재무팀 | 6 | 4866667

-- 참고: 부서명이 같은 부서가 여러 개일 수 있다면 GROUP BY d.department_id, d.department_name으로 묶는 편이 안전합니다.

-- -----------------------------------------------------------------------------

-- [기본과제 02] 모든 부서의 직원 수 (0명 포함)
-- 교안 설명: 15~17 (4장 COUNT)쪽
-- 문제: 모든 부서의 부서번호, 부서명, 직원수를 조회하는 SQL을 작성하시오. 직원이 없는 부서는 0으로 표시하시오.
-- 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS 직원수
FROM public.departments d
LEFT JOIN public.employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지 확인하세요.
-- ② 결과 표의 열이 department_id | department_name | 직원수 순서인지 확인하세요.
-- ③ 9행이 나오고 90번 신사업기획팀이 0이면 맞습니다. 1로 나오면 COUNT(*)를 쓴 것입니다.

-- 예상 실행 결과 | 총 9행
-- department_id | department_name | 직원수
-- 10 | 경영지원팀 | 6
-- 20 | 인사팀 | 6
-- 30 | 재무팀 | 6
-- 40 | 개발팀 | 16
-- 50 | 데이터분석팀 | 11
-- 60 | 영업팀 | 9
-- 70 | 마케팅팀 | 7
-- 80 | 고객지원팀 | 6
-- 90 | 신사업기획팀 | 0

-- -----------------------------------------------------------------------------

-- [기본과제 03] 도시별 직원 수 (3개 테이블)
-- 교안 설명: 8, 25~27쪽
-- 문제: employees → departments → locations를 연결해 도시별 직원수를 조회하는 SQL을 작성하시오.
-- 직원수 내림차순, 도시 오름차순으로 정렬하시오.

-- 모범답안

SELECT l.city, COUNT(*) AS 직원수
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
JOIN public.locations l ON d.location_id = l.location_id
GROUP BY l.city
ORDER BY 직원수 DESC, l.city;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지 확인하세요.
-- ② 결과 표의 열이 city | 직원수 순서인지 확인하세요.
-- ③ 서울·판교·부산 3행이 나오고 직원수 합계가 67이면 맞습니다.
-- ④ 부서 미배정 2명은 도시를 알 수 없어 빠지고, 대전은 90번 부서에 직원이 없어 나오지 않습니다.

-- 예상 실행 결과 | 총 3행
-- city | 직원수
-- 서울 | 34
-- 판교 | 27
-- 부산 | 6

-- -----------------------------------------------------------------------------

-- [기본과제 04] 직무명별 재직 직원 수와 평균 급여
-- 교안 설명: 14 (4장 WHERE·AVG)쪽
-- 문제: 재직 직원만 대상으로 직무명별 직원수와 평균급여(만원 단위, 소수 첫째 자리)를 조회하는 SQL을 작성하시오.
-- 평균급여 내림차순, 직무명 오름차순으로 정렬하시오.

-- 모범답안

SELECT j.job_title, COUNT(*) AS 직원수,
       ROUND(AVG(e.salary) / 10000, 1) AS 평균급여_만원
FROM public.employees e
JOIN public.jobs j ON e.job_id = j.job_id
WHERE e.employment_status = '재직'
GROUP BY j.job_title
ORDER BY 평균급여_만원 DESC, j.job_title;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 11행인지 확인하세요.
-- ② 결과 표의 열이 job_title | 직원수 | 평균급여_만원 순서인지 확인하세요.
-- ③ 11행이 나오고 첫 행이 대표이사(1330.0)이면 맞습니다. 직원수 합계는 재직자 수 65입니다.

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_title | 직원수 | 평균급여_만원
-- 대표이사 | 1 | 1330.0
-- 팀장 | 8 | 790.0
-- 소프트웨어 개발자 | 13 | 593.1
-- 데이터 분석가 | 8 | 537.5
-- 마케팅 담당자 | 5 | 462.0
-- 영업 담당자 | 8 | 451.3

-- -----------------------------------------------------------------------------

-- [기본과제 05] 상사별 부하 직원 수와 평균 급여
-- 교안 설명: 23~24 (4장 AVG)쪽
-- 문제: SELF JOIN으로 상사 이름별 직속 부하 직원수와 부하 직원의 평균급여(정수 반올림)를 조회하는 SQL을 작성하시오.
-- 부하직원수 내림차순, 상사 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT m.employee_id AS 상사사번, m.first_name AS 상사,
       COUNT(*) AS 부하직원수,
       ROUND(AVG(e.salary), 0) AS 부하평균급여
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
GROUP BY m.employee_id, m.first_name
ORDER BY 부하직원수 DESC, 상사사번;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지 확인하세요.
-- ② 결과 표의 열이 상사사번 | 상사 | 부하직원수 | 부하평균급여 순서인지 확인하세요.
-- ③ 9행이 나오고 부하직원수 합계가 68이면 맞습니다. 평균급여는 부하(e)의 급여로 계산해야 합니다.

-- 예상 실행 결과 | 총 9행
-- 상사사번 | 상사 | 부하직원수 | 부하평균급여
-- 104 | 현우 | 16 | 5381250
-- 105 | 지은 | 10 | 5140000
-- 100 | 민수 | 8 | 7900000
-- 106 | 도윤 | 8 | 4512500
-- 102 | 지훈 | 6 | 3383333
-- 107 | 하린 | 6 | 4683333
-- 103 | 수빈 | 5 | 4280000
-- 108 | 준호 | 5 | 3480000
-- 101 | 서연 | 4 | 3825000

-- -----------------------------------------------------------------------------

-- [기본과제 06] 부서별 프로젝트 참여 건수와 참여 직원 수
-- 교안 설명: 29 (4장 COUNT DISTINCT)쪽
-- 문제: 부서명별로 프로젝트 참여 기록 수와 참여한 고유 직원 수를 조회하는 SQL을 작성하시오.
-- 참여기록수 내림차순, 부서명 오름차순으로 정렬하시오.

-- 모범답안

SELECT d.department_name,
       COUNT(*) AS 참여기록수,
       COUNT(DISTINCT e.employee_id) AS 참여직원수
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
GROUP BY d.department_name
ORDER BY 참여기록수 DESC, d.department_name;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지 확인하세요.
-- ② 결과 표의 열이 department_name | 참여기록수 | 참여직원수 순서인지 확인하세요.
-- ③ 참여기록수 합계가 102이면 맞습니다. 참여기록수가 참여직원수보다 큰 부서는 여러 프로젝트에 참여한 직원이 있는 부서입니다.

-- 예상 실행 결과 | 총 8행
-- department_name | 참여기록수 | 참여직원수
-- 개발팀 | 30 | 11
-- 데이터분석팀 | 26 | 10
-- 영업팀 | 12 | 9
-- 인사팀 | 11 | 6
-- 고객지원팀 | 6 | 6
-- 마케팅팀 | 6 | 6
-- 재무팀 | 6 | 6
-- 경영지원팀 | 5 | 5

-- -----------------------------------------------------------------------------

-- [기본과제 07] 10번 프로젝트 참여·미참여 인원
-- 교안 설명: 33~36 (4장 FILTER)쪽
-- 문제: 전체 직원을 기준으로 10번 프로젝트의 참여 인원과 미참여 인원을 한 행으로 조회하는 SQL을 작성하시오.
-- LEFT JOIN의 ON에 프로젝트 조건을 두고, 인원은 COUNT(*) FILTER로 계산하시오.

-- 모범답안

SELECT COUNT(*) AS 전체직원,
       COUNT(*) FILTER (WHERE ep.employee_id IS NOT NULL) AS 참여,
       COUNT(*) FILTER (WHERE ep.employee_id IS NULL) AS 미참여
FROM public.employees e
LEFT JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 10;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지 확인하세요.
-- ② 결과 표의 열이 전체직원 | 참여 | 미참여 순서인지 확인하세요.
-- ③ 69 | 8 | 61이 나오면 맞습니다. 참여 + 미참여 = 전체직원이어야 합니다.

-- 예상 실행 결과 | 총 1행
-- 전체직원 | 참여 | 미참여
-- 69 | 8 | 61

-- 다른 풀이: CASE WHEN (4장 24쪽)
-- SUM(CASE WHEN ep.employee_id IS NOT NULL THEN 1 ELSE 0 END) AS 참여
-- 참고: 참여 인원은 COUNT(ep.employee_id)로도 구할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [기본과제 08] 직원별 최근 급여 변경일과 변경 횟수
-- 교안 설명: 15, 45 (4장 MAX·COUNT)쪽
-- 문제: 모든 직원의 사번, 이름, 급여변경횟수, 최근변경일을 조회하는 SQL을 작성하시오.
-- 이력이 없는 직원은 변경횟수 0으로 표시하고, 변경횟수 오름차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name,
       COUNT(s.history_id) AS 변경횟수,
       MAX(s.change_date) AS 최근변경일
FROM public.employees e
LEFT JOIN public.salary_history s ON e.employee_id = s.employee_id
GROUP BY e.employee_id, e.first_name
ORDER BY 변경횟수, e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | 변경횟수 | 최근변경일 순서인지 확인하세요.
-- ③ 69행이 나오고, 앞쪽 7행은 변경횟수 0·최근변경일 NULL이면 맞습니다. 변경횟수 합계는 167입니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | 변경횟수 | 최근변경일
-- 111 | 다은 | 0 | NULL
-- 120 | 재현 | 0 | NULL
-- 149 | 서아 | 0 | NULL
-- 152 | 시윤 | 0 | NULL
-- 155 | 다솜 | 0 | NULL
-- 167 | 소율 | 0 | NULL

-- -----------------------------------------------------------------------------

-- [기본과제 09] PM 담당 직원과 프로젝트
-- 교안 설명: 25~27쪽
-- 문제: 프로젝트에서 역할이 PM인 직원의 프로젝트명, 프로젝트상태, PM 이름, PM 부서명을 조회하는 SQL을 작성하시오.
-- 프로젝트번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT p.project_id, p.project_name, p.project_status,
       e.first_name AS 책임자, d.department_name AS 책임자부서
FROM public.projects p
JOIN public.employee_projects ep ON p.project_id = ep.project_id
JOIN public.employees e ON ep.employee_id = e.employee_id
JOIN public.departments d ON e.department_id = d.department_id
WHERE ep.project_role = 'PM'
ORDER BY p.project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 14행인지 확인하세요.
-- ② 결과 표의 열이 project_id | project_name | project_status | 책임자 | 책임자부서 순서인지 확인하세요.
-- ③ 14행이 나오면 맞습니다. 15번 프로젝트는 참여자가 없어 PM도 없습니다.

-- 예상 실행 결과 | 총 14행 (처음 6행 표시)
-- project_id | project_name | project_status | 책임자 | 책임자부서
-- 1 | 고객관리 CRM 개선 | 완료 | 현우 | 개발팀
-- 2 | 통합 인사정보 시스템 | 완료 | 지훈 | 인사팀
-- 3 | 생산 데이터 대시보드 | 진행 | 지은 | 데이터분석팀
-- 4 | 전자결재 고도화 | 완료 | 현우 | 개발팀
-- 5 | 온라인 채용 플랫폼 | 진행 | 지훈 | 인사팀
-- 6 | 해외 영업시장 조사 | 진행 | 도윤 | 영업팀

-- -----------------------------------------------------------------------------

-- [기본과제 10] 1번과 10번 프로젝트 비교
-- 교안 설명: 39~42쪽
-- 문제: (1) 1번과 10번 프로젝트에 모두 참여한 직원 사번, (2) 1번에는 참여했지만 10번에는 참여하지 않은 직원 사번을
-- 각각 집합 연산으로 조회하는 SQL 2개를 작성하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
INTERSECT
SELECT employee_id FROM public.employee_projects WHERE project_id = 10
ORDER BY employee_id;

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
EXCEPT
SELECT employee_id FROM public.employee_projects WHERE project_id = 10
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 결과 1은 5행, 결과 2은 2행인지 확인하세요. (SQL을 하나씩 실행)
-- ② 각 결과 표의 열 이름이 예상 결과 첫 줄과 같은지 확인하세요.
-- ③ (1)과 (2)의 행 수를 더하면 1번 프로젝트 참여자 수 7이 되어야 합니다.

-- 예상 실행 결과 1 | 총 5행
-- employee_id
-- 104
-- 123
-- 132
-- 134
-- 140

-- 예상 실행 결과 2 | 총 2행
-- employee_id
-- 130
-- 137

-- 다른 풀이 (2): LEFT JOIN + IS NULL
-- SELECT a.employee_id FROM public.employee_projects a
-- LEFT JOIN public.employee_projects b ON a.employee_id = b.employee_id AND b.project_id = 10
-- WHERE a.project_id = 1 AND b.employee_id IS NULL ORDER BY a.employee_id;

-- -----------------------------------------------------------------------------

-- [기본과제 11] 부서별 프로젝트 투입 급여 합계 | 선택 도전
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

-- [기본과제 12] 상사와 입사 연도 차이가 큰 직원 TOP 5 | 선택 도전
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

-- [기본과제 13] JOIN 후 급여 합계가 부풀려지는 문제 | 선택 도전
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

-- [기본과제 14] FULL JOIN 매칭 상태별 건수 | 선택 도전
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

-- [기본과제 15] 진행 중 프로젝트에 참여하지 않은 재직 직원 | 선택 도전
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

-- -----------------------------------------------------------------------------
