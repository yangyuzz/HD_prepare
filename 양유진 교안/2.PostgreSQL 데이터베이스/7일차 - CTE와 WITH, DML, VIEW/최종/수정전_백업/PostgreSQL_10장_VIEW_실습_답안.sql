-- PostgreSQL 10장 | VIEW 기초 | 실습 모범답안
-- 교안: PostgreSQL_10장_VIEW.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 원본 hd 테이블(public)은 바꾸지 않고, view_lab 스키마에 조회용 VIEW만 만들었다가 지웁니다.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- SQL 작성 12문항과 개념 확인 3문항입니다. 수업 후 혼자 풀어 보는 연습 문제입니다.
-- 각 문항의 "교안 설명" 쪽을 먼저 다시 읽고 풀면 도움이 됩니다.
-- 뒤 문항이 앞 문항에서 만든 VIEW를 사용하므로 순서대로 푸세요. 맨 처음 [준비] SQL을 먼저 실행합니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다. 문장은 위에서부터 하나씩 실행하세요.
-- 2) SELECT는 결과 창 아래 행 수(예: 69 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교하고,
--    결과 표의 열 이름·순서와 처음 몇 행의 값을 예상 결과와 비교합니다.
-- 3) CREATE VIEW·DROP VIEW는 결과 표가 없습니다. 결과 창에 Statistics(통계) 탭이 나오고 오류 창이 없으면 성공입니다.
-- 4) "already exists"(이미 있음) 오류가 나면 같은 VIEW를 이미 만든 것입니다.
--    파일 맨 아래 [정리] SQL을 실행한 뒤 다시 하세요.
-- 5) CREATE VIEW 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [준비] VIEW를 담을 스키마 만들기 (이미 있으면 그냥 넘어갑니다)

CREATE SCHEMA IF NOT EXISTS view_lab;

-- -----------------------------------------------------------------------------

-- [실습 01] 직원·직무 VIEW 만들기
-- 교안 설명: 6쪽
-- 문제: 직원 사번·이름·직무명·급여를 보여 주는 VIEW view_lab.vw_staff_job을 생성하는 SQL을 작성하시오.
--       (employees와 jobs를 job_id로 연결) 생성 후 VIEW의 행 수를 확인하시오.

-- 모범답안

CREATE VIEW view_lab.vw_staff_job AS
SELECT e.employee_id, e.first_name, j.job_title, e.salary
FROM public.employees e
JOIN public.jobs j
  ON e.job_id = j.job_id;

SELECT COUNT(*) AS 행수
FROM view_lab.vw_staff_job;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ③ 행수가 69이면 맞습니다. 모든 직원이 직무를 가지고 있어 INNER JOIN이어도 빠지는 직원이 없습니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 행수
-- 69

-- 해설: VIEW 안의 SELECT 끝에는 세미콜론(;)을 한 번만 씁니다. CREATE VIEW ... AS SELECT ...; 전체가 한 문장입니다.

-- -----------------------------------------------------------------------------

-- [실습 02] VIEW에서 팀장만 조회
-- 교안 설명: 7쪽
-- 문제: vw_staff_job에서 직무명이 팀장인 직원의 사번·이름·급여를 급여가 높은 순으로 조회하는 SQL을 작성하시오.
--       급여가 같으면 사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM view_lab.vw_staff_job
WHERE job_title = '팀장'
ORDER BY salary DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지, 열이 employee_id | first_name | salary 순서인지 확인하세요.
-- ② 8행이 나오고 첫 행이 101번 서연(8200000)이면 맞습니다.

-- 예상 실행 결과 | 총 8행
-- employee_id | first_name | salary
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000
-- 106 | 도윤 | 7900000
-- 108 | 준호 | 7900000
-- 103 | 수빈 | 7800000
-- 105 | 지은 | 7800000
-- 107 | 하린 | 7600000

-- -----------------------------------------------------------------------------

-- [실습 03] VIEW로 직무별 직원 수 구하기
-- 교안 설명: 7쪽
-- 문제: vw_staff_job에서 직무명별 직원 수를 구하는 SQL을 작성하시오.
--       직원 수가 많은 순으로, 같으면 직무명 순으로 정렬하시오.

-- 모범답안

SELECT job_title, COUNT(*) AS 직원수
FROM view_lab.vw_staff_job
GROUP BY job_title
ORDER BY 직원수 DESC, job_title;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 11행인지, 열이 job_title | 직원수 순서인지 확인하세요.
-- ② 11행이 나오면 맞습니다. 직원수를 모두 더하면 69가 되어야 합니다.

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- job_title | 직원수
-- 소프트웨어 개발자 | 14
-- 데이터 분석가 | 9
-- 영업 담당자 | 8
-- 팀장 | 8
-- 마케팅 담당자 | 6
-- 경영지원 담당자 | 5

-- -----------------------------------------------------------------------------

-- [실습 04] VIEW에서 급여 상위 3명
-- 교안 설명: 7쪽
-- 문제: vw_staff_job에서 급여가 가장 높은 직원 3명의 이름·직무명·급여를 조회하는 SQL을 작성하시오.
--       급여가 같으면 사번 순으로 정렬하시오.

-- 모범답안

SELECT first_name, job_title, salary
FROM view_lab.vw_staff_job
ORDER BY salary DESC, employee_id
LIMIT 3;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 first_name | job_title | salary 순서인지 확인하세요.
-- ② 민수(대표이사, 13300000), 서연(8200000), 지훈(8000000) 순서면 맞습니다.
-- ③ 사번 정렬을 빼면 급여가 같은 지훈과 현우 중 누가 나올지 실행할 때마다 달라질 수 있습니다.

-- 예상 실행 결과 | 총 3행
-- first_name | job_title | salary
-- 민수 | 대표이사 | 13300000
-- 서연 | 팀장 | 8200000
-- 지훈 | 팀장 | 8000000

-- -----------------------------------------------------------------------------

-- [실습 05] 부서·지역 VIEW 만들기
-- 교안 설명: 6쪽
-- 문제: 부서 번호·부서명·도시를 보여 주는 VIEW view_lab.vw_dept_city를 생성하는 SQL을 작성하시오.
--       (departments와 locations를 location_id로 연결) 생성 후 VIEW 전체를 부서 번호 순으로 조회하시오.

-- 모범답안

CREATE VIEW view_lab.vw_dept_city AS
SELECT d.department_id, d.department_name, l.city
FROM public.departments d
JOIN public.locations l
  ON d.location_id = l.location_id;

SELECT *
FROM view_lab.vw_dept_city
ORDER BY department_id;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 9행인지, 열이 department_id | department_name | city 순서인지 확인하세요.
-- ③ 부서 9개가 모두 나오면 맞습니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 9행
-- department_id | department_name | city
-- 10 | 경영지원팀 | 서울
-- 20 | 인사팀 | 서울
-- 30 | 재무팀 | 서울
-- 40 | 개발팀 | 판교
-- 50 | 데이터분석팀 | 판교
-- 60 | 영업팀 | 서울
-- 70 | 마케팅팀 | 서울
-- 80 | 고객지원팀 | 부산
-- 90 | 신사업기획팀 | 대전

-- -----------------------------------------------------------------------------

-- [실습 06] VIEW에서 판교 부서 찾기
-- 교안 설명: 7쪽
-- 문제: vw_dept_city에서 도시가 판교인 부서의 부서 번호와 부서명을 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT department_id, department_name
FROM view_lab.vw_dept_city
WHERE city = '판교'
ORDER BY department_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 2행인지, 열이 department_id | department_name 순서인지 확인하세요.
-- ② 개발팀(40), 데이터분석팀(50) 2행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 2행
-- department_id | department_name
-- 40 | 개발팀
-- 50 | 데이터분석팀

-- -----------------------------------------------------------------------------

-- [실습 07] 재직 직원만 담은 VIEW 만들기
-- 교안 설명: 4, 6쪽
-- 문제: 재직 중(employment_status = '재직')인 직원의 사번·이름·부서명·급여·입사일을 보여 주는
--       VIEW view_lab.vw_active_staff를 생성하는 SQL을 작성하시오.
--       (부서가 없는 직원도 포함되도록 LEFT JOIN 사용) 생성 후 VIEW의 행 수를 확인하시오.

-- 모범답안

CREATE VIEW view_lab.vw_active_staff AS
SELECT e.employee_id, e.first_name, d.department_name, e.salary, e.hire_date
FROM public.employees e
LEFT JOIN public.departments d
  ON e.department_id = d.department_id
WHERE e.employment_status = '재직';

SELECT COUNT(*) AS 행수
FROM view_lab.vw_active_staff;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ③ 행수가 65이면 맞습니다. 전체 69명 중 휴직 2명, 퇴사 2명이 빠졌습니다.
-- ④ VIEW 안에 WHERE를 넣으면 이 VIEW를 쓰는 모든 SQL이 "재직자 기준"으로 같아집니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 행수
-- 65

-- -----------------------------------------------------------------------------

-- [실습 08] VIEW로 부서별 재직자 평균 급여
-- 교안 설명: 7쪽
-- 문제: vw_active_staff에서 부서명별 재직 직원 수와 평균 급여(정수로 반올림)를 구하는 SQL을 작성하시오.
--       부서가 없는 직원은 제외하고, 평균 급여가 높은 순으로 정렬하시오.

-- 모범답안

SELECT department_name, COUNT(*) AS 직원수, ROUND(AVG(salary)) AS 평균급여
FROM view_lab.vw_active_staff
WHERE department_name IS NOT NULL
GROUP BY department_name
ORDER BY 평균급여 DESC;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지, 열이 department_name | 직원수 | 평균급여 순서인지 확인하세요.
-- ② 8행이 나오고 첫 행이 경영지원팀(6명, 6133333)이면 맞습니다.
-- ③ 9행이면 WHERE department_name IS NOT NULL이 빠진 것입니다.

-- 예상 실행 결과 | 총 8행
-- department_name | 직원수 | 평균급여
-- 경영지원팀 | 6 | 6133333
-- 개발팀 | 15 | 5766667
-- 데이터분석팀 | 10 | 5400000
-- 마케팅팀 | 6 | 5116667
-- 재무팀 | 5 | 5060000
-- 영업팀 | 9 | 4888889
-- 인사팀 | 6 | 4350000
-- 고객지원팀 | 6 | 4216667

-- -----------------------------------------------------------------------------

-- [실습 09] VIEW에서 2020년 이후 입사한 재직자
-- 교안 설명: 7쪽
-- 문제: vw_active_staff에서 2020년 1월 1일 이후에 입사한 직원의 사번·이름·입사일을 입사일 순으로 조회하는 SQL을 작성하시오.
--       입사일이 같으면 사번 순으로 정렬하시오.

-- 모범답안

SELECT employee_id, first_name, hire_date
FROM view_lab.vw_active_staff
WHERE hire_date >= '2020-01-01'
ORDER BY hire_date, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 44행인지, 열이 employee_id | first_name | hire_date 순서인지 확인하세요.
-- ② 44행이 나오고 첫 행이 148번 동현(2020-01-14)이면 맞습니다.
-- ③ 날짜는 '2020-01-01'처럼 작은따옴표 안에 연-월-일 형식으로 씁니다.

-- 예상 실행 결과 | 총 44행 (처음 6행 표시)
-- employee_id | first_name | hire_date
-- 148 | 동현 | 2020-01-14
-- 151 | 유림 | 2020-01-20
-- 154 | 성준 | 2020-01-26
-- 110 | 태현 | 2020-08-04
-- 119 | 서윤 | 2020-11-13
-- 122 | 지아 | 2020-11-19

-- -----------------------------------------------------------------------------

-- [실습 10] 프로젝트 참여 VIEW 만들기 (3개 테이블)
-- 교안 설명: 4, 6쪽
-- 문제: 프로젝트 참여 기록마다 프로젝트명·직원 이름·역할(project_role)을 보여 주는 VIEW view_lab.vw_project_member를 생성하는 SQL을 작성하시오.
--       (employee_projects를 중심으로 employees, projects를 연결) 생성 후 VIEW의 행 수를 확인하시오.

-- 모범답안

CREATE VIEW view_lab.vw_project_member AS
SELECT p.project_id, p.project_name, e.employee_id, e.first_name, ep.project_role
FROM public.employee_projects ep
JOIN public.employees e
  ON ep.employee_id = e.employee_id
JOIN public.projects p
  ON ep.project_id = p.project_id;

SELECT COUNT(*) AS 행수
FROM view_lab.vw_project_member;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ③ 행수가 102이면 맞습니다. 참여 기록(employee_projects) 1건이 VIEW 1행입니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 행수
-- 102

-- 해설: 3개 테이블 JOIN처럼 긴 SQL일수록 VIEW로 저장해 두는 효과가 큽니다.

-- -----------------------------------------------------------------------------

-- [실습 11] VIEW로 프로젝트별 참여 인원 구하기
-- 교안 설명: 7쪽
-- 문제: vw_project_member에서 프로젝트명별 참여 인원을 구하는 SQL을 작성하시오.
--       참여 인원이 많은 순으로, 같으면 프로젝트 번호 순으로 정렬하시오.

-- 모범답안

SELECT project_id, project_name, COUNT(*) AS 참여인원
FROM view_lab.vw_project_member
GROUP BY project_id, project_name
ORDER BY 참여인원 DESC, project_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 14행인지, 열이 project_id | project_name | 참여인원 순서인지 확인하세요.
-- ② 14행이 나오면 맞습니다. 15번 프로젝트는 참여 기록이 없어 VIEW에 없습니다.
-- ③ 참여인원을 모두 더하면 102입니다.

-- 예상 실행 결과 | 총 14행 (처음 6행 표시)
-- project_id | project_name | 참여인원
-- 3 | 생산 데이터 대시보드 | 9
-- 2 | 통합 인사정보 시스템 | 8
-- 6 | 해외 영업시장 조사 | 8
-- 7 | 고객 문의 자동 분류 | 8
-- 10 | 모바일 서비스 개편 | 8
-- 14 | 수요 예측 실증 | 8

-- -----------------------------------------------------------------------------

-- [실습 12] 실습에서 만든 VIEW 모두 삭제
-- 교안 설명: 8쪽
-- 문제: 실습 01·05·07·10에서 만든 VIEW 4개를 모두 삭제하는 SQL을 작성하시오.
--       삭제 후 information_schema.views에서 4개 VIEW가 남아 있는지 확인하시오.

-- 모범답안

DROP VIEW view_lab.vw_staff_job;

DROP VIEW view_lab.vw_dept_city;

DROP VIEW view_lab.vw_active_staff;

DROP VIEW view_lab.vw_project_member;

SELECT COUNT(*) AS 남은_view_수
FROM information_schema.views
WHERE table_schema = 'view_lab'
  AND table_name IN ('vw_staff_job', 'vw_dept_city', 'vw_active_staff', 'vw_project_member');

-- 결과 확인 방법
-- ① 1~4번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 5번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 남은_view_수인지 확인하세요.
-- ③ 남은_view_수가 0이면 모두 삭제된 것입니다.
-- ④ 원본 테이블은 그대로입니다. SELECT COUNT(*) FROM public.employees; 를 실행하면 여전히 69입니다.

-- 실행 결과 1 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 2 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 3 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 4 | DROP VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 5 | 총 1행
-- 남은_view_수
-- 0

-- 다른 풀이: VIEW 이름을 쉼표로 나열하면 한 문장으로 여러 VIEW를 지울 수 있습니다.
-- DROP VIEW view_lab.vw_staff_job, view_lab.vw_dept_city, view_lab.vw_active_staff, view_lab.vw_project_member;

-- -----------------------------------------------------------------------------

-- [실습 13] VIEW는 무엇을 저장할까? | 개념 확인
-- 교안 설명: 5쪽
-- 문제: VIEW는 조회 결과(데이터)를 저장하는지, SELECT 문을 저장하는지 쓰시오.
--       원본 employees의 급여가 바뀐 뒤 VIEW를 조회하면 바뀌기 전과 후 중 어느 급여가 보이는지 쓰시오.

-- 모범답안

-- VIEW는 결과가 아니라 SELECT 문 자체를 저장합니다.
-- VIEW를 조회할 때마다 저장된 SELECT가 원본 테이블을 다시 읽으므로, 바뀐 뒤의 급여가 보입니다.

-- -----------------------------------------------------------------------------

-- [실습 14] CTE(WITH)와 VIEW의 차이 | 개념 확인
-- 교안 설명: 5쪽
-- 문제: CTE(WITH)와 VIEW의 공통점 1가지와 차이점 1가지를 쓰시오.

-- 모범답안

-- 공통점: 복잡한 SQL에 이름을 붙여 읽기 쉽게 만듭니다.
-- 차이점: CTE 이름은 그 SQL 한 문장 안에서만 쓰고 문장이 끝나면 사라집니다.
--         VIEW는 DB 객체로 저장되어 삭제 전까지 다른 SQL에서도 계속 쓸 수 있습니다.

-- -----------------------------------------------------------------------------

-- [실습 15] DROP VIEW와 MATERIALIZED VIEW | 개념 확인
-- 교안 설명: 8~9쪽
-- 문제: (1) DROP VIEW를 실행하면 VIEW가 사용하던 원본 테이블은 어떻게 되는지 쓰시오.
--       (2) 일반 VIEW와 MATERIALIZED VIEW의 차이를 한 문장으로 쓰시오.

-- 모범답안

-- (1) 원본 테이블은 그대로 남습니다. DROP VIEW는 VIEW 객체(저장된 SELECT)만 지웁니다.
-- (2) 일반 VIEW는 SELECT만 저장해 조회할 때마다 최신 결과를 보여 주고,
--     MATERIALIZED VIEW는 조회 결과를 저장하므로 원본이 바뀌어도 자동으로 갱신되지 않습니다.

-- -----------------------------------------------------------------------------

-- [정리] 처음부터 다시 실습하고 싶을 때 실행하세요. (VIEW가 없어도 오류가 나지 않습니다)

DROP VIEW IF EXISTS view_lab.vw_staff_job;
DROP VIEW IF EXISTS view_lab.vw_dept_city;
DROP VIEW IF EXISTS view_lab.vw_active_staff;
DROP VIEW IF EXISTS view_lab.vw_project_member;
