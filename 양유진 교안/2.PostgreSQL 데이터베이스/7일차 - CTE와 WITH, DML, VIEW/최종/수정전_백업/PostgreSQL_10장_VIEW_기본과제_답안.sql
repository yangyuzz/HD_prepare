-- PostgreSQL 10장 | VIEW 기초 | 기본과제 모범답안
-- 교안: PostgreSQL_10장_VIEW.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 원본 hd 테이블(public)은 바꾸지 않고, view_lab 스키마에 조회용 VIEW만 만들었다가 지웁니다.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- 09·10번은 선택 도전이며, 나머지 8문항을 기본 제출합니다.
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

-- [기본과제 01] 분석용 직원 VIEW 만들기
-- 교안 설명: 4, 6쪽
-- 문제: 직원 사번·이름·부서명·직무명·급여·재직상태(employment_status)를 보여 주는 VIEW view_lab.vw_hw_staff를 생성하는 SQL을 작성하시오.
--       부서가 없는 직원도 포함되도록 departments는 LEFT JOIN, jobs는 JOIN으로 연결하시오.
--       생성 후 VIEW의 행 수를 확인하시오.

-- 모범답안

CREATE VIEW view_lab.vw_hw_staff AS
SELECT e.employee_id, e.first_name, d.department_name, j.job_title,
       e.salary, e.employment_status
FROM public.employees e
LEFT JOIN public.departments d
  ON e.department_id = d.department_id
JOIN public.jobs j
  ON e.job_id = j.job_id;

SELECT COUNT(*) AS 행수
FROM view_lab.vw_hw_staff;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ③ 행수가 69이면 맞습니다. 67이면 departments를 LEFT JOIN이 아닌 JOIN으로 연결한 것입니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 행수
-- 69

-- -----------------------------------------------------------------------------

-- [기본과제 02] 데이터분석팀 직원 목록
-- 교안 설명: 7쪽
-- 문제: vw_hw_staff에서 데이터분석팀 직원의 이름·직무명·급여를 급여가 높은 순으로 조회하는 SQL을 작성하시오.
--       급여가 같으면 사번 순으로 정렬하시오.

-- 모범답안

SELECT first_name, job_title, salary
FROM view_lab.vw_hw_staff
WHERE department_name = '데이터분석팀'
ORDER BY salary DESC, employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 11행인지, 열이 first_name | job_title | salary 순서인지 확인하세요.
-- ② 11행이 나오고 첫 행이 지은(7800000)이면 맞습니다.

-- 예상 실행 결과 | 총 11행 (처음 6행 표시)
-- first_name | job_title | salary
-- 지은 | 팀장 | 7800000
-- 준혁 | 소프트웨어 개발자 | 6800000
-- 유나 | 데이터 분석가 | 6300000
-- 연우 | 데이터 분석가 | 6200000
-- 혜원 | 데이터 분석가 | 5500000
-- 승현 | 데이터 분석가 | 5200000

-- -----------------------------------------------------------------------------

-- [기본과제 03] 부서별 직원 수와 평균 급여
-- 교안 설명: 7쪽
-- 문제: vw_hw_staff에서 부서명별 직원 수와 평균 급여(정수로 반올림)를 구하는 SQL을 작성하시오.
--       부서가 없는 직원은 제외하고, 직원 수가 많은 순으로(같으면 부서명 순) 정렬하시오.

-- 모범답안

SELECT department_name, COUNT(*) AS 직원수, ROUND(AVG(salary)) AS 평균급여
FROM view_lab.vw_hw_staff
WHERE department_name IS NOT NULL
GROUP BY department_name
ORDER BY 직원수 DESC, department_name;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 8행인지, 열이 department_name | 직원수 | 평균급여 순서인지 확인하세요.
-- ② 8행이 나오고 첫 행이 개발팀(16명)이면 맞습니다. 직원수를 모두 더하면 67입니다.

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

-- -----------------------------------------------------------------------------

-- [기본과제 04] 재직 상태별 인원
-- 교안 설명: 7쪽
-- 문제: vw_hw_staff에서 재직상태(employment_status)별 직원 수를 구하는 SQL을 작성하시오.
--       직원 수가 많은 순으로 정렬하시오.

-- 모범답안

SELECT employment_status, COUNT(*) AS 직원수
FROM view_lab.vw_hw_staff
GROUP BY employment_status
ORDER BY 직원수 DESC, employment_status;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 employment_status | 직원수 순서인지 확인하세요.
-- ② 재직 65, 퇴사 2, 휴직 2 — 3행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 3행
-- employment_status | 직원수
-- 재직 | 65
-- 퇴사 | 2
-- 휴직 | 2

-- -----------------------------------------------------------------------------

-- [기본과제 05] 부서별 인원 집계 VIEW 만들기
-- 교안 설명: 6~7쪽
-- 문제: 부서 번호·부서명·직원 수를 보여 주는 VIEW view_lab.vw_hw_dept_count를 생성하는 SQL을 작성하시오.
--       직원이 없는 부서도 0명으로 나오도록 departments를 기준으로 LEFT JOIN 하시오.
--       생성 후 VIEW 전체를 부서 번호 순으로 조회하시오.

-- 모범답안

CREATE VIEW view_lab.vw_hw_dept_count AS
SELECT d.department_id, d.department_name, COUNT(e.employee_id) AS 직원수
FROM public.departments d
LEFT JOIN public.employees e
  ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name;

SELECT *
FROM view_lab.vw_hw_dept_count
ORDER BY department_id;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 9행인지, 열이 department_id | department_name | 직원수 순서인지 확인하세요.
-- ③ 9행이 나오고 90번 신사업기획팀이 0이면 맞습니다. 1로 나오면 COUNT(*)를 쓴 것입니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 9행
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

-- 해설: VIEW 안에 GROUP BY 집계를 넣어 두면, 다음부터는 집계된 표처럼 바로 조회할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [기본과제 06] 직원이 10명 이상인 부서
-- 교안 설명: 7쪽
-- 문제: vw_hw_dept_count에서 직원 수가 10명 이상인 부서명과 직원 수를 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT department_name, 직원수
FROM view_lab.vw_hw_dept_count
WHERE 직원수 >= 10
ORDER BY 직원수 DESC;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 2행인지, 열이 department_name | 직원수 순서인지 확인하세요.
-- ② 개발팀(16), 데이터분석팀(11) 2행이 나오면 맞습니다.

-- 예상 실행 결과 | 총 2행
-- department_name | 직원수
-- 개발팀 | 16
-- 데이터분석팀 | 11

-- 해설: VIEW 안에서 이미 집계가 끝났으므로, 바깥 SELECT에서는 HAVING이 아니라 WHERE로 거를 수 있습니다.

-- -----------------------------------------------------------------------------

-- [기본과제 07] 급여 변경 이력 VIEW 만들기
-- 교안 설명: 6~7쪽
-- 문제: 급여 변경 기록마다 사번·이름·변경일·변경 사유·이전 급여·새 급여·인상액(새 급여 − 이전 급여)을 보여 주는
--       VIEW view_lab.vw_hw_salary_change를 생성하는 SQL을 작성하시오. (salary_history와 employees 연결)
--       생성 후 이 VIEW로 변경 사유(change_reason)별 변경 건수와 평균 인상액(정수로 반올림)을 건수가 많은 순으로 조회하시오.

-- 모범답안

CREATE VIEW view_lab.vw_hw_salary_change AS
SELECT e.employee_id, e.first_name, s.change_date, s.change_reason,
       s.old_salary, s.new_salary,
       s.new_salary - s.old_salary AS 인상액
FROM public.salary_history s
JOIN public.employees e
  ON s.employee_id = e.employee_id;

SELECT change_reason, COUNT(*) AS 변경건수, ROUND(AVG(인상액)) AS 평균인상액
FROM view_lab.vw_hw_salary_change
GROUP BY change_reason
ORDER BY 변경건수 DESC;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 2행인지, 열이 change_reason | 변경건수 | 평균인상액 순서인지 확인하세요.
-- ③ 정기 연봉 조정 105건, 연봉 인상 62건이 나오면 맞습니다. 두 건수를 더하면 급여 이력 전체 167건입니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 2행
-- change_reason | 변경건수 | 평균인상액
-- 정기 연봉 조정 | 105 | 198857
-- 연봉 인상 | 62 | 200000

-- 해설: 계산식(인상액)도 VIEW에 열로 저장해 두면 매번 빼기 식을 다시 쓰지 않아도 됩니다.

-- -----------------------------------------------------------------------------

-- [기본과제 08] 과제 VIEW 삭제
-- 교안 설명: 8쪽
-- 문제: 기본과제 01·05·07에서 만든 VIEW 3개를 삭제하는 SQL을 작성하시오.
--       삭제 후 information_schema.views에서 이름이 vw_hw_로 시작하는 VIEW가 남아 있는지 확인하시오.

-- 모범답안

DROP VIEW view_lab.vw_hw_staff;

DROP VIEW view_lab.vw_hw_dept_count;

DROP VIEW view_lab.vw_hw_salary_change;

SELECT COUNT(*) AS 남은_view_수
FROM information_schema.views
WHERE table_schema = 'view_lab'
  AND table_name LIKE 'vw_hw_%';

-- 결과 확인 방법
-- ① 1~3번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 4번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 남은_view_수인지 확인하세요.
-- ③ 남은_view_수가 0이면 맞습니다.

-- 실행 결과 1 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 2 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 3 | DROP VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 4 | 총 1행
-- 남은_view_수
-- 0

-- 다른 풀이: 한 문장으로 여러 VIEW 삭제
-- DROP VIEW view_lab.vw_hw_staff, view_lab.vw_hw_dept_count, view_lab.vw_hw_salary_change;

-- -----------------------------------------------------------------------------

-- [기본과제 09] 프로젝트 요약 VIEW로 진행 프로젝트 보기 | 선택 도전
-- 교안 설명: 6~8쪽
-- 문제: 프로젝트 번호·프로젝트명·상태(project_status)·참여 인원·평균 투입률(allocation_pct, 소수 첫째 자리 반올림)을 보여 주는
--       VIEW view_lab.vw_hw_project를 생성하시오. 참여자가 없는 프로젝트도 포함되도록 projects 기준 LEFT JOIN 하시오.
--       이 VIEW에서 상태가 진행인 프로젝트를 참여 인원이 많은 순(같으면 프로젝트 번호 순)으로 조회한 뒤, VIEW를 삭제하시오.

-- 모범답안

CREATE VIEW view_lab.vw_hw_project AS
SELECT p.project_id, p.project_name, p.project_status,
       COUNT(ep.employee_id) AS 참여인원,
       ROUND(AVG(ep.allocation_pct), 1) AS 평균투입률
FROM public.projects p
LEFT JOIN public.employee_projects ep
  ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name, p.project_status;

SELECT project_id, project_name, 참여인원, 평균투입률
FROM view_lab.vw_hw_project
WHERE project_status = '진행'
ORDER BY 참여인원 DESC, project_id;

DROP VIEW view_lab.vw_hw_project;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 8행인지, 열이 project_id | project_name | 참여인원 | 평균투입률 순서인지 확인하세요.
-- ③ 3번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ④ 진행 프로젝트 8개가 모두 나오면 맞습니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 8행
-- project_id | project_name | 참여인원 | 평균투입률
-- 3 | 생산 데이터 대시보드 | 9 | 42.2
-- 6 | 해외 영업시장 조사 | 8 | 53.8
-- 7 | 고객 문의 자동 분류 | 8 | 45.0
-- 10 | 모바일 서비스 개편 | 8 | 47.5
-- 5 | 온라인 채용 플랫폼 | 7 | 55.7
-- 13 | 파트너 영업 포털 | 7 | 44.3
-- 8 | 월별 매출 예측 | 6 | 48.3
-- 12 | 정보보안 점검 체계 | 6 | 61.7

-- 실행 결과 3 | DROP VIEW 완료 (결과 표 없음)

-- -----------------------------------------------------------------------------

-- [기본과제 10] VIEW에 열 추가하기 (DROP 후 다시 CREATE) | 선택 도전
-- 교안 설명: 6, 8쪽
-- 문제: (1) 부서명별 직원 수를 보여 주는 VIEW view_lab.vw_hw_dept_stat를 만드시오. (employees와 departments를 JOIN)
--       (2) 같은 이름의 VIEW에 평균 급여(정수로 반올림) 열을 추가하려고 한다. DROP VIEW IF EXISTS로 지운 뒤 다시 만드시오.
--       (3) 새 VIEW 전체를 직원 수가 많은 순(같으면 부서명 순)으로 조회한 뒤, VIEW를 삭제하시오.

-- 모범답안

CREATE VIEW view_lab.vw_hw_dept_stat AS
SELECT d.department_name, COUNT(*) AS 직원수
FROM public.employees e
JOIN public.departments d
  ON e.department_id = d.department_id
GROUP BY d.department_name;

DROP VIEW IF EXISTS view_lab.vw_hw_dept_stat;

CREATE VIEW view_lab.vw_hw_dept_stat AS
SELECT d.department_name, COUNT(*) AS 직원수,
       ROUND(AVG(e.salary)) AS 평균급여
FROM public.employees e
JOIN public.departments d
  ON e.department_id = d.department_id
GROUP BY d.department_name;

SELECT *
FROM view_lab.vw_hw_dept_stat
ORDER BY 직원수 DESC, department_name;

DROP VIEW view_lab.vw_hw_dept_stat;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ③ 3번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ④ 4번 문장 후 결과 창 아래 행 수가 8행인지, 열이 department_name | 직원수 | 평균급여 순서인지 확인하세요.
-- ⑤ 5번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ⑥ 조회 결과에 평균급여 열이 생기고 8행이 나오면 맞습니다.
-- ⑦ (2)에서 DROP 없이 바로 CREATE VIEW를 실행하면 "already exists" 오류가 납니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 실행 결과 2 | DROP VIEW 완료 (결과 표 없음)

-- 실행 결과 3 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 4 | 총 8행
-- department_name | 직원수 | 평균급여
-- 개발팀 | 16 | 5743750
-- 데이터분석팀 | 11 | 5381818
-- 영업팀 | 9 | 4888889
-- 마케팅팀 | 7 | 5100000
-- 경영지원팀 | 6 | 6133333
-- 고객지원팀 | 6 | 4216667
-- 인사팀 | 6 | 4350000
-- 재무팀 | 6 | 4866667

-- 실행 결과 5 | DROP VIEW 완료 (결과 표 없음)

-- 다른 풀이(참고): CREATE OR REPLACE VIEW를 쓰면 DROP 없이 바꿀 수 있습니다.
-- 단, 기존 열(department_name, 직원수)의 이름·순서·자료형을 그대로 두고 새 열을 맨 뒤에 붙일 때만 됩니다.
-- CREATE OR REPLACE VIEW view_lab.vw_hw_dept_stat AS
-- SELECT d.department_name, COUNT(*) AS 직원수,
--        ROUND(AVG(e.salary)) AS 평균급여
-- FROM public.employees e
-- JOIN public.departments d
--   ON e.department_id = d.department_id
-- GROUP BY d.department_name;

-- -----------------------------------------------------------------------------

-- [정리] 처음부터 다시 실습하고 싶을 때 실행하세요. (VIEW가 없어도 오류가 나지 않습니다)

DROP VIEW IF EXISTS view_lab.vw_hw_staff;
DROP VIEW IF EXISTS view_lab.vw_hw_dept_count;
DROP VIEW IF EXISTS view_lab.vw_hw_salary_change;
DROP VIEW IF EXISTS view_lab.vw_hw_project;
DROP VIEW IF EXISTS view_lab.vw_hw_dept_stat;
