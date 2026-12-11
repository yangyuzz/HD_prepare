-- PostgreSQL 06장 | SQL JOIN | 실습 모범답안
-- 교안: PostgreSQL_06장_JOIN.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- SQL 작성 21문항과 개념 확인 4문항입니다. 수업 후 혼자 풀어 보는 연습 문제입니다.
-- 각 문항의 "교안 설명" 쪽을 먼저 다시 읽고 풀면 도움이 됩니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 67 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 JOIN 종류(INNER/LEFT) → ON 조건 → WHERE 조건 순서로 다시 확인합니다.

-- -----------------------------------------------------------------------------

-- [실습 01] 직원과 직무명
-- 교안 설명: 9~10, 14쪽
-- 문제: employees와 jobs를 연결해 사번, 이름, 직무명(job_title)을 조회하는 SQL을 작성하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, j.job_title
FROM public.employees e
JOIN public.jobs j ON e.job_id = j.job_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | job_title 순서인지 확인하세요.
-- ③ 모든 직원이 직무를 가지므로 69행이 나와야 합니다. 100번 민수의 직무명은 대표이사입니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | job_title
-- 100 | 민수 | 대표이사
-- 101 | 서연 | 팀장
-- 102 | 지훈 | 팀장
-- 103 | 수빈 | 팀장
-- 104 | 현우 | 팀장
-- 105 | 지은 | 팀장

-- 다른 풀이: JOIN public.jobs j USING (job_id)

-- -----------------------------------------------------------------------------

-- [실습 02] 부서와 도시
-- 교안 설명: 8, 13쪽
-- 문제: departments와 locations를 연결해 부서번호, 부서명, 도시(city), 지역(region)을 조회하는 SQL을 작성하시오.
-- 부서번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT d.department_id, d.department_name, l.city, l.region
FROM public.departments d
JOIN public.locations l ON d.location_id = l.location_id
ORDER BY d.department_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지 확인하세요.
-- ② 결과 표의 열이 department_id | department_name | city | region 순서인지 확인하세요.
-- ③ 부서 9개가 모두 나와야 합니다. 40·50번은 판교, 80번은 부산입니다.

-- 예상 실행 결과 | 총 9행
-- department_id | department_name | city | region
-- 10 | 경영지원팀 | 서울 | 서울특별시
-- 20 | 인사팀 | 서울 | 서울특별시
-- 30 | 재무팀 | 서울 | 서울특별시
-- 40 | 개발팀 | 판교 | 경기도
-- 50 | 데이터분석팀 | 판교 | 경기도
-- 60 | 영업팀 | 서울 | 서울특별시
-- 70 | 마케팅팀 | 서울 | 서울특별시
-- 80 | 고객지원팀 | 부산 | 부산광역시
-- 90 | 신사업기획팀 | 대전 | 대전광역시

-- -----------------------------------------------------------------------------

-- [실습 03] 개발팀 직원 목록
-- 교안 설명: 13 (4장 ORDER BY)쪽
-- 문제: 부서명이 개발팀인 직원의 사번, 이름, 급여, 부서명을 조회하는 SQL을 작성하시오.
-- 부서번호(40)가 아니라 부서명 조건을 쓰고, 급여 내림차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, e.salary, d.department_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
WHERE d.department_name = '개발팀'
ORDER BY e.salary DESC, e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 16행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | salary | department_name 순서인지 확인하세요.
-- ③ 16행이 나오고 첫 행이 104번 현우(8000000)이면 맞습니다.

-- 예상 실행 결과 | 총 16행 (처음 6행 표시)
-- employee_id | first_name | salary | department_name
-- 104 | 현우 | 8000000 | 개발팀
-- 124 | 민지 | 6800000 | 개발팀
-- 133 | 다현 | 6600000 | 개발팀
-- 130 | 하준 | 6500000 | 개발팀
-- 127 | 지원 | 6300000 | 개발팀
-- 126 | 은우 | 6000000 | 개발팀

-- 다른 풀이: INNER JOIN이므로 조건을 ON에 둬도 같은 결과입니다. (교안 32쪽)
-- JOIN ... ON e.department_id = d.department_id AND d.department_name = '개발팀'

-- -----------------------------------------------------------------------------

-- [실습 04] 부서명이 없으면 미배정으로 표시
-- 교안 설명: 15 (4장 COALESCE)쪽
-- 문제: 모든 직원의 사번, 이름, 부서명을 조회하는 SQL을 작성하시오.
-- 부서가 없는 직원은 부서명 자리에 미배정이 보이도록 하고, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name,
       COALESCE(d.department_name, '미배정') AS 부서명
FROM public.employees e
LEFT JOIN public.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | 부서명 순서인지 확인하세요.
-- ③ 69행이 나오고, 167·168번의 부서명이 미배정이면 맞습니다.
-- ④ INNER JOIN으로 쓰면 67행이 되어 미배정 직원이 사라집니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | 부서명
-- 100 | 민수 | 경영지원팀
-- 101 | 서연 | 경영지원팀
-- 102 | 지훈 | 인사팀
-- 103 | 수빈 | 재무팀
-- 104 | 현우 | 개발팀
-- 105 | 지은 | 데이터분석팀

-- -----------------------------------------------------------------------------

-- [실습 05] 부서가 없는 지역
-- 교안 설명: 16~17쪽
-- 문제: locations를 기준으로 LEFT JOIN해 부서가 하나도 없는 지역의 지역ID와 도시를 조회하는 SQL을 작성하시오.
-- 지역ID 오름차순으로 정렬하시오.

-- 모범답안

SELECT l.location_id, l.city
FROM public.locations l
LEFT JOIN public.departments d ON l.location_id = d.location_id
WHERE d.department_id IS NULL
ORDER BY l.location_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 2행인지 확인하세요.
-- ② 결과 표의 열이 location_id | city 순서인지 확인하세요.
-- ③ 인천, 광주 2행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 2행
-- location_id | city
-- 5 | 인천
-- 6 | 광주

-- 다른 풀이: EXCEPT (교안 42쪽) — 지역ID만 비교
-- SELECT location_id FROM public.locations EXCEPT SELECT location_id FROM public.departments ORDER BY location_id;

-- -----------------------------------------------------------------------------

-- [실습 06] 프로젝트 참여 기록이 없는 직원
-- 교안 설명: 16~17쪽
-- 문제: employee_projects에 참여 기록이 한 건도 없는 직원의 사번, 이름, 근무상태를 조회하는 SQL을 작성하시오.
-- LEFT JOIN과 IS NULL을 사용하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, e.employment_status
FROM public.employees e
LEFT JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE ep.employee_id IS NULL
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 10행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | employment_status 순서인지 확인하세요.
-- ③ 10행이 나오면 맞습니다. (전체 69명 − 참여 경험 59명)

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | employment_status
-- 100 | 민수 | 재직
-- 126 | 은우 | 재직
-- 128 | 정우 | 재직
-- 129 | 채원 | 재직
-- 135 | 혜진 | 재직
-- 136 | 현준 | 재직
-- 146 | 준혁 | 재직
-- 157 | 주아 | 재직
-- 167 | 소율 | 재직
-- 168 | 보라 | 재직

-- 다른 풀이 1: EXCEPT — 사번만 비교
-- SELECT employee_id FROM public.employees EXCEPT SELECT employee_id FROM public.employee_projects ORDER BY employee_id;
-- 다른 풀이 2: NOT EXISTS (서브쿼리 장에서 다룸)
-- SELECT e.employee_id, e.first_name, e.employment_status FROM public.employees e
-- WHERE NOT EXISTS (SELECT 1 FROM public.employee_projects ep WHERE ep.employee_id = e.employee_id)
-- ORDER BY e.employee_id;

-- -----------------------------------------------------------------------------

-- [실습 07] 지역별 부서 수 (0개 포함)
-- 교안 설명: 17 (4장 GROUP BY)쪽
-- 문제: 모든 지역의 도시와 그 지역에 있는 부서 수를 조회하는 SQL을 작성하시오.
-- 부서가 없는 지역은 0으로 표시하고, 부서 수 내림차순, 지역ID 오름차순으로 정렬하시오.

-- 모범답안

SELECT l.location_id, l.city, COUNT(d.department_id) AS 부서수
FROM public.locations l
LEFT JOIN public.departments d ON l.location_id = d.location_id
GROUP BY l.location_id, l.city
ORDER BY 부서수 DESC, l.location_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 6행인지 확인하세요.
-- ② 결과 표의 열이 location_id | city | 부서수 순서인지 확인하세요.
-- ③ 6행이 나오고 서울이 5개로 첫 행이면 맞습니다. 부서 수를 모두 더하면 9입니다.
-- ④ COUNT(*)로 쓰면 인천·광주가 0이 아니라 1이 됩니다.

-- 예상 실행 결과 | 총 6행
-- location_id | city | 부서수
-- 1 | 서울 | 5
-- 2 | 판교 | 2
-- 3 | 부산 | 1
-- 4 | 대전 | 1
-- 5 | 인천 | 0
-- 6 | 광주 | 0

-- -----------------------------------------------------------------------------

-- [실습 08] FULL OUTER JOIN에서 짝이 없는 행만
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

-- [실습 09] 102번 지훈의 직속 부하 직원
-- 교안 설명: 23~24쪽
-- 문제: SELF JOIN으로 상사 이름이 지훈(102번)인 직원의 사번, 이름, 부서번호를 조회하는 SQL을 작성하시오.
-- 상사 조건은 m.employee_id = 102로 쓰고, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, e.department_id
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
WHERE m.employee_id = 102
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 6행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_id 순서인지 확인하세요.
-- ③ 6행이 나오면 맞습니다. 부서가 없는 인턴 167번도 지훈의 부하 직원으로 포함됩니다.

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | department_id
-- 113 | 유진 | 20
-- 114 | 지민 | 20
-- 115 | 나윤 | 20
-- 116 | 건우 | 20
-- 117 | 소연 | 20
-- 167 | 소율 | NULL

-- 다른 풀이: 상사 이름만 필요 없다면 JOIN 없이 WHERE e.manager_id = 102로도 같은 직원을 찾을 수 있습니다.
-- SELF JOIN은 상사의 이름·부서 등 상사 쪽 정보가 필요할 때 씁니다.

-- -----------------------------------------------------------------------------

-- [실습 10] 부하 직원이 8명 이상인 상사
-- 교안 설명: 23~24 (4장 HAVING)쪽
-- 문제: SELF JOIN과 GROUP BY로 상사별 직속 부하 직원 수를 구하고, 8명 이상인 상사만 조회하는 SQL을 작성하시오.
-- 상사 사번, 상사 이름, 부하직원수를 조회하고 부하직원수 내림차순, 상사 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT m.employee_id AS 상사사번, m.first_name AS 상사,
       COUNT(*) AS 부하직원수
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
GROUP BY m.employee_id, m.first_name
HAVING COUNT(*) >= 8
ORDER BY 부하직원수 DESC, 상사사번;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지 확인하세요.
-- ② 결과 표의 열이 상사사번 | 상사 | 부하직원수 순서인지 확인하세요.
-- ③ 첫 행이 104번 현우(16명)이면 맞습니다. HAVING을 빼면 9명의 상사가 모두 나옵니다.

-- 예상 실행 결과 | 총 4행
-- 상사사번 | 상사 | 부하직원수
-- 104 | 현우 | 16
-- 105 | 지은 | 10
-- 100 | 민수 | 8
-- 106 | 도윤 | 8

-- -----------------------------------------------------------------------------

-- [실습 11] 상사와 부서가 다른 직원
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

-- [실습 12] 2번 프로젝트 참여자 명단
-- 교안 설명: 25~27쪽
-- 문제: employees, employee_projects, projects를 연결해 2번 프로젝트 참여자의 사번, 이름, 역할, 투입률, 프로젝트명을 조회하는 SQL을 작성하시오.
-- 투입률 내림차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, ep.project_role, ep.allocation_pct, p.project_name
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
JOIN public.projects p ON ep.project_id = p.project_id
WHERE p.project_id = 2
ORDER BY ep.allocation_pct DESC, e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | project_role | allocation_pct | project_name 순서인지 확인하세요.
-- ③ 8행이 나오면 맞습니다. 프로젝트명은 모두 통합 인사정보 시스템입니다.

-- 예상 실행 결과 | 총 8행
-- employee_id | first_name | project_role | allocation_pct | project_name
-- 113 | 유진 | 참여 | 70 | 통합 인사정보 시스템
-- 114 | 지민 | 참여 | 70 | 통합 인사정보 시스템
-- 123 | 시우 | 개발 | 70 | 통합 인사정보 시스템
-- 117 | 소연 | 참여 | 50 | 통합 인사정보 시스템
-- 102 | 지훈 | PM | 30 | 통합 인사정보 시스템
-- 116 | 건우 | 참여 | 30 | 통합 인사정보 시스템
-- 124 | 민지 | 개발 | 30 | 통합 인사정보 시스템
-- 115 | 나윤 | 참여 | 20 | 통합 인사정보 시스템

-- -----------------------------------------------------------------------------

-- [실습 13] 데이터분석팀 직원의 참여 프로젝트
-- 교안 설명: 25~27쪽
-- 문제: 4개 테이블(employees, departments, employee_projects, projects)을 연결해
-- 데이터분석팀 직원의 이름, 프로젝트명, 역할을 조회하는 SQL을 작성하시오. 사번, 프로젝트번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, p.project_id, p.project_name, ep.project_role
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
JOIN public.projects p ON ep.project_id = p.project_id
WHERE d.department_name = '데이터분석팀'
ORDER BY e.employee_id, p.project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 26행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | project_id | project_name | project_role 순서인지 확인하세요.
-- ③ 첫 행이 105번 지은의 3번 프로젝트(PM)이면 맞습니다.
-- ④ 데이터분석팀 직원은 11명이지만 결과 행 수는 참여 기록 수라서 더 많습니다. (1:N)

-- 예상 실행 결과 | 총 26행 (처음 6행 표시)
-- employee_id | first_name | project_id | project_name | project_role
-- 105 | 지은 | 3 | 생산 데이터 대시보드 | PM
-- 105 | 지은 | 8 | 월별 매출 예측 | PM
-- 105 | 지은 | 14 | 수요 예측 실증 | PM
-- 138 | 주원 | 3 | 생산 데이터 대시보드 | 분석
-- 138 | 주원 | 4 | 전자결재 고도화 | 분석
-- 138 | 주원 | 6 | 해외 영업시장 조사 | 분석

-- -----------------------------------------------------------------------------

-- [실습 14] 3개 이상 프로젝트에 참여한 직원
-- 교안 설명: 28~29 (4장 HAVING)쪽
-- 문제: 직원별 참여 프로젝트 수를 구하고, 3개 이상 참여한 직원만 조회하는 SQL을 작성하시오.
-- 사번, 이름, 참여수를 조회하고 참여수 내림차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, COUNT(*) AS 참여수
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name
HAVING COUNT(*) >= 3
ORDER BY 참여수 DESC, e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | 참여수 순서인지 확인하세요.
-- ③ 첫 행이 123번 시우(8건)이면 맞습니다.

-- 예상 실행 결과 | 총 8행
-- employee_id | first_name | 참여수
-- 123 | 시우 | 8
-- 124 | 민지 | 5
-- 138 | 주원 | 5
-- 139 | 혜원 | 5
-- 140 | 연우 | 5
-- 104 | 현우 | 3
-- 105 | 지은 | 3
-- 134 | 성민 | 3

-- -----------------------------------------------------------------------------

-- [실습 15] 프로젝트별 참여 인원과 평균 투입률
-- 교안 설명: 29 (4장 AVG·COUNT)쪽
-- 문제: 모든 프로젝트의 프로젝트명, 참여 인원, 평균 투입률(소수 첫째 자리)을 조회하는 SQL을 작성하시오.
-- 참여자가 없는 프로젝트도 포함하고 프로젝트번호 오름차순으로 정렬하시오.

-- 모범답안

SELECT p.project_id, p.project_name,
       COUNT(ep.employee_id) AS 참여인원,
       ROUND(AVG(ep.allocation_pct), 1) AS 평균투입률
FROM public.projects p
LEFT JOIN public.employee_projects ep ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name
ORDER BY p.project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 15행인지 확인하세요.
-- ② 결과 표의 열이 project_id | project_name | 참여인원 | 평균투입률 순서인지 확인하세요.
-- ③ 15행이 나오고, 15번 프로젝트의 참여인원 0, 평균투입률 NULL이면 맞습니다.
-- ④ 참여자가 없으면 AVG는 0이 아니라 NULL입니다. (4장 11쪽)

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | project_name | 참여인원 | 평균투입률
-- 1 | 고객관리 CRM 개선 | 7 | 52.9
-- 2 | 통합 인사정보 시스템 | 8 | 46.3
-- 3 | 생산 데이터 대시보드 | 9 | 42.2
-- 4 | 전자결재 고도화 | 6 | 38.3
-- 5 | 온라인 채용 플랫폼 | 7 | 55.7
-- 6 | 해외 영업시장 조사 | 8 | 53.8

-- -----------------------------------------------------------------------------

-- [실습 16] 전체 직원의 2번 프로젝트 참여 여부
-- 교안 설명: 33~35 (4장 CASE)쪽
-- 문제: 모든 직원의 사번, 이름과 2번 프로젝트 참여여부(참여/미참여)를 조회하는 SQL을 작성하시오.
-- LEFT JOIN을 쓰고 2번 프로젝트 조건은 ON에 두시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name,
       CASE WHEN ep.employee_id IS NULL THEN '미참여' ELSE '참여' END AS 참여여부
FROM public.employees e
LEFT JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 2
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | 참여여부 순서인지 확인하세요.
-- ③ 69행이 나와야 합니다. 참여여부가 참여인 행은 8개입니다. (102, 113, 114, 115, 116, 117, 123, 124)
-- ④ 조건을 WHERE로 옮기면 8행만 남아 미참여 직원이 사라집니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | 참여여부
-- 100 | 민수 | 미참여
-- 101 | 서연 | 미참여
-- 102 | 지훈 | 참여
-- 103 | 수빈 | 미참여
-- 104 | 현우 | 미참여
-- 105 | 지은 | 미참여

-- -----------------------------------------------------------------------------

-- [실습 17] 2번 프로젝트에 참여하지 않은 개발팀 직원
-- 교안 설명: 36쪽
-- 문제: 개발팀 직원 중 2번 프로젝트에 참여하지 않은 직원의 사번과 이름을 조회하는 SQL을 작성하시오.
-- 참여 조건은 ON에, 부서 조건과 IS NULL 조건은 WHERE에 두시오.

-- 모범답안

SELECT e.employee_id, e.first_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
LEFT JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 2
WHERE d.department_name = '개발팀'
  AND ep.employee_id IS NULL
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 14행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name 순서인지 확인하세요.
-- ③ 14행이 나오면 맞습니다. 개발팀 16명 중 2번 프로젝트에 참여한 직원은 123·124번 2명뿐입니다.
-- ④ 확인용: 부서명을 인사팀으로 바꾸면 0행입니다. 인사팀 6명이 모두 2번 프로젝트에 참여하기 때문입니다.

-- 예상 실행 결과 | 총 14행 (처음 6행 표시)
-- employee_id | first_name
-- 104 | 현우
-- 125 | 윤서
-- 126 | 은우
-- 127 | 지원
-- 128 | 정우
-- 129 | 채원

-- -----------------------------------------------------------------------------

-- [실습 18] 3번 또는 4번 프로젝트 참여자 (UNION)
-- 교안 설명: 38~41쪽
-- 문제: 3번 또는 4번 프로젝트에 참여한 직원 사번을 중복 없이 조회하는 SQL을 작성하시오. 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT employee_id FROM public.employee_projects WHERE project_id = 3
UNION
SELECT employee_id FROM public.employee_projects WHERE project_id = 4
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 13행인지 확인하세요.
-- ② 결과 표의 열이 employee_id 순서인지 확인하세요.
-- ③ 13행이 나오면 맞습니다. UNION ALL로 바꾸면 15행입니다. (두 프로젝트 모두 참여한 2명이 중복)

-- 예상 실행 결과 | 총 13행 (처음 6행 표시)
-- employee_id
-- 104
-- 105
-- 123
-- 124
-- 130
-- 131

-- 다른 풀이: 집합 연산 없이 IN과 DISTINCT로도 같은 결과입니다.
-- SELECT DISTINCT employee_id FROM public.employee_projects WHERE project_id IN (3, 4) ORDER BY employee_id;

-- -----------------------------------------------------------------------------

-- [실습 19] 3번과 4번 모두 참여 (INTERSECT)
-- 교안 설명: 39~42쪽
-- 문제: 3번과 4번 프로젝트에 모두 참여한 직원 사번을 INTERSECT로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id FROM public.employee_projects WHERE project_id = 3
INTERSECT
SELECT employee_id FROM public.employee_projects WHERE project_id = 4
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 2행인지 확인하세요.
-- ② 결과 표의 열이 employee_id 순서인지 확인하세요.
-- ③ 124, 138 두 행이 나오면 맞습니다. 실습 18의 UNION ALL과 UNION 차이(2)와 같습니다.

-- 예상 실행 결과 | 총 2행
-- employee_id
-- 124
-- 138

-- 다른 풀이: 참여 기록을 두 번 JOIN
-- SELECT a.employee_id FROM public.employee_projects a JOIN public.employee_projects b ON a.employee_id = b.employee_id
-- WHERE a.project_id = 3 AND b.project_id = 4 ORDER BY a.employee_id;

-- -----------------------------------------------------------------------------

-- [실습 20] 급여 변경 이력이 없는 직원 (EXCEPT)
-- 교안 설명: 42쪽
-- 문제: 전체 직원 사번에서 salary_history에 있는 사번을 빼서, 급여 변경 이력이 없는 직원 사번을 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id FROM public.employees
EXCEPT
SELECT employee_id FROM public.salary_history
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 7행인지 확인하세요.
-- ② 결과 표의 열이 employee_id 순서인지 확인하세요.
-- ③ 7행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 7행
-- employee_id
-- 111
-- 120
-- 149
-- 152
-- 155
-- 167
-- 168

-- 다른 풀이: LEFT JOIN + IS NULL (교안 16쪽) — 이름도 함께 보고 싶을 때
-- SELECT DISTINCT e.employee_id, e.first_name FROM public.employees e
-- LEFT JOIN public.salary_history s ON e.employee_id = s.employee_id
-- WHERE s.employee_id IS NULL ORDER BY e.employee_id;

-- -----------------------------------------------------------------------------

-- [실습 21] 연결 키에 따른 행 수 차이
-- 교안 설명: 45~46쪽
-- 문제: 개발팀(40번) 직원을 기준으로 두 가지 연결의 행 수를 각각 구하는 SQL 2개를 작성하시오.
-- (1) 같은 부서 프로젝트와 부서 ID로 연결한 행 수  (2) 실제 참여 기록으로 연결한 행 수

-- 모범답안

SELECT COUNT(*) AS 부서키연결
FROM public.employees e
JOIN public.projects p ON e.department_id = p.department_id
WHERE e.department_id = 40;

SELECT COUNT(*) AS 실제참여연결
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE e.department_id = 40;

-- 결과 확인 방법
-- ① 결과 1은 1행, 결과 2은 1행인지 확인하세요. (SQL을 하나씩 실행)
-- ② 각 결과 표의 열 이름이 예상 결과 첫 줄과 같은지 확인하세요.
-- ③ (1)의 값 48 = 개발팀 16명 × 개발팀 프로젝트 3개 (참여 여부와 상관없는 모든 조합)
-- ④ (2)의 값 30 = 개발팀 직원의 실제 참여 기록 수 (다른 부서 프로젝트 참여 포함). 두 값이 다르므로 부서 ID 연결은 "참여"를 뜻하지 않습니다.

-- 예상 실행 결과 1 | 총 1행
-- 부서키연결
-- 48

-- 예상 실행 결과 2 | 총 1행
-- 실제참여연결
-- 30

-- -----------------------------------------------------------------------------

-- [실습 22] INNER와 LEFT 선택 기준 | 개념 확인
-- 교안 설명: 12, 21쪽
-- 문제: "모든 부서의 직원 수"와 "직원이 있는 부서의 직원 수"를 구할 때 각각 어떤 JOIN을 써야 하는지 이유와 함께 쓰시오.

-- 모범답안

-- 모든 부서가 결과에 남아야 하면 departments를 기준으로 LEFT JOIN합니다. 직원이 없는 부서도 0으로 남습니다.
-- 직원이 있는 부서만 필요하면 INNER JOIN으로 충분합니다. 짝이 없는 부서는 결과에서 빠집니다.
-- 판단 기준: "어떤 테이블의 행을 반드시 남겨야 하는가?" (교안 21쪽)

-- -----------------------------------------------------------------------------

-- [실습 23] LEFT JOIN에서 WHERE 조건의 위험 | 개념 확인
-- 교안 설명: 33~35쪽
-- 문제: LEFT JOIN 후 WHERE에 오른쪽 테이블 조건(예: ep.project_id = 1)을 쓰면 왜 INNER JOIN처럼 동작하는지 설명하시오.

-- 모범답안

-- 매칭되지 않은 왼쪽 행은 오른쪽 열이 NULL입니다. NULL = 1은 UNKNOWN이고, WHERE는 TRUE인 행만 통과시킵니다.
-- 그래서 매칭되지 않은 행이 모두 제거되어 INNER JOIN과 같은 결과가 됩니다.
-- 왼쪽 행을 유지하면서 특정 조건으로만 연결하려면 그 조건을 ON에 둡니다.

-- -----------------------------------------------------------------------------

-- [실습 24] JOIN과 집합 연산의 방향 | 개념 확인
-- 교안 설명: 38~39쪽
-- 문제: JOIN과 UNION의 결과가 늘어나는 방향을 비교하고, UNION과 UNION ALL의 차이를 쓰시오.

-- 모범답안

-- JOIN은 같은 키의 행을 가로로 연결해 열이 늘어납니다.
-- UNION·UNION ALL은 두 SELECT 결과를 세로로 이어 붙여 행이 늘어납니다. 열 수와 위치별 타입이 맞아야 합니다.
-- UNION은 중복 행을 제거하고, UNION ALL은 중복을 그대로 유지합니다.

-- -----------------------------------------------------------------------------

-- [실습 25] 1:N JOIN 후 행 수 검증 | 개념 확인
-- 교안 설명: 28~29, 47쪽
-- 문제: employees와 employee_projects를 JOIN한 뒤 COUNT(*)와 COUNT(DISTINCT e.employee_id)가 다른 이유와,
-- 이 상태에서 SUM(e.salary)를 구하면 어떤 문제가 생기는지 쓰시오.

-- 모범답안

-- 직원 1명이 여러 프로젝트에 참여하면 직원 행이 참여 건수만큼 반복됩니다. 그래서 COUNT(*)(102)가 고유 직원 수(59)보다 큽니다.
-- 반복된 행의 급여가 여러 번 더해져 급여 합계가 부풀려집니다.
-- JOIN 전에 분석 단위(직원 1명 / 참여 기록 1건)를 먼저 정하고, JOIN 전후 행 수를 비교합니다. (교안 47쪽)

-- -----------------------------------------------------------------------------
