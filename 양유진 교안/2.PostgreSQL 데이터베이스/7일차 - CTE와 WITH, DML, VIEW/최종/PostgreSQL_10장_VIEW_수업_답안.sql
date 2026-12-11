-- PostgreSQL 10장 | VIEW 기초 | 수업 모범답안
-- 교안: PostgreSQL_10장_VIEW.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- 원본 hd 테이블(public)은 바꾸지 않고, view_lab 스키마에 조회용 VIEW만 만들었다가 지웁니다.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 5개는 CREATE·SELECT·DROP을 직접 작성하세요.
-- 빈칸 예제 10개 중 함께 채우기 6개를 먼저 풉니다. 선택 참고 4개는 필요한 경우 활용하세요.
-- 교안 각 쪽 아래의 "수업 SQL에서 찾기" 번호를 Ctrl+F로 검색하면 해당 문항으로 이동합니다.
-- 문항은 앞 문항에서 만든 VIEW를 이어서 사용하므로, 위에서부터 순서대로 실행하세요.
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

-- 교안 04쪽 | 왜 VIEW가 필요할까?
-- [예제 01] VIEW 없이 직원·부서 JOIN 실행하기 | 함께 채우기
-- 수업 진행: 교안 04쪽
-- 교안 설명: 4쪽
-- 문제: 직원의 사번, 이름, 부서명, 급여를 사번 순으로 조회한다.
--       VIEW로 저장하기 전, 매번 다시 써야 하는 원래 SQL이다.

-- 빈칸 정답(위에서부터): LEFT JOIN

SELECT e.employee_id, e.first_name, d.department_name, e.salary
FROM public.employees e
LEFT JOIN public.departments d
  ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | department_name | salary
-- 100 | 민수 | 경영지원팀 | 13300000
-- 101 | 서연 | 경영지원팀 | 8200000
-- 102 | 지훈 | 인사팀 | 8000000
-- 103 | 수빈 | 재무팀 | 7800000
-- 104 | 현우 | 개발팀 | 8000000
-- 105 | 지은 | 데이터분석팀 | 7800000

-- 이 긴 SQL을 분석할 때마다 다시 쓰는 대신, 6쪽에서 VIEW로 저장합니다.
-- LEFT JOIN이므로 부서가 없는 직원(167, 168번)도 부서명 NULL로 남아 69행입니다.

-- -----------------------------------------------------------------------------

-- 교안 05쪽 | VIEW는 무엇을 저장할까?
-- [예제 02] CTE(WITH)로 같은 SQL에 이름 붙이기 | 선택 참고
-- 수업 진행: 교안 05쪽
-- 교안 설명: 5쪽
-- 문제: 직원·부서 JOIN에 emp_info라는 이름을 WITH로 붙이고, 개발팀 직원만 조회한다.
--       VIEW와 비교하기 위한 예제다. CTE 이름은 이 SQL 한 문장 안에서만 쓸 수 있다.

-- 빈칸 정답(위에서부터): AS / emp_info

WITH emp_info AS (
  SELECT e.employee_id, e.first_name, d.department_name, e.salary
  FROM public.employees e
  LEFT JOIN public.departments d
    ON e.department_id = d.department_id
)
SELECT employee_id, first_name, salary
FROM emp_info
WHERE department_name = '개발팀'
ORDER BY employee_id;

-- 예상 실행 결과 | 총 16행 (처음 6행 표시)
-- employee_id | first_name | salary
-- 104 | 현우 | 8000000
-- 123 | 시우 | 5900000
-- 124 | 민지 | 6800000
-- 125 | 윤서 | 4800000
-- 126 | 은우 | 6000000
-- 127 | 지원 | 6300000

-- emp_info는 이 문장이 끝나면 사라집니다. 다음 문장에서 FROM emp_info를 쓰면 오류가 납니다.
-- VIEW는 DB에 저장되므로 DROP VIEW로 지우기 전까지 어느 SQL에서나 쓸 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 06쪽 | CREATE VIEW: 이름 붙여 저장
-- [핵심 실습 01] 직원·부서 VIEW 만들기
-- 수업 진행: 교안 06쪽
-- 교안 설명: 5~6쪽
-- 문제: view_lab 스키마를 만들고, 직원 사번·이름·부서명·급여를 보여 주는
--       VIEW view_lab.vw_employee_info를 생성한 뒤, VIEW의 행 수를 확인하시오.
--       (VIEW 안의 SELECT는 예제 01의 SQL에서 ORDER BY만 뺀 것과 같습니다.)

-- 모범답안

CREATE SCHEMA IF NOT EXISTS view_lab;

CREATE VIEW view_lab.vw_employee_info AS
SELECT e.employee_id, e.first_name, d.department_name, e.salary
FROM public.employees e
LEFT JOIN public.departments d
  ON e.department_id = d.department_id;

SELECT COUNT(*) AS 행수
FROM view_lab.vw_employee_info;

-- 결과 확인 방법
-- ① 1번 문장(CREATE SCHEMA) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ③ 3번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 행수인지 확인하세요.
-- ④ 행수가 69이면 맞습니다. 예제 01을 실행했을 때와 행 수가 같습니다.
-- ⑤ DBeaver 왼쪽 탐색 창에서 hd > Schemas를 선택하고 F5(새로고침)를 누르면 view_lab > Views 아래에 vw_employee_info가 보입니다.

-- 실행 결과 1 | CREATE SCHEMA 완료 (결과 표 없음)

-- 실행 결과 2 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 3 | 총 1행
-- 행수
-- 69

-- -----------------------------------------------------------------------------

-- [예제 03] 만든 VIEW 목록 확인하기 | 함께 채우기
-- 수업 진행: 교안 06쪽
-- 교안 설명: 6쪽
-- 문제: view_lab 스키마에 어떤 VIEW가 있는지 조회한다.

-- 빈칸 정답(위에서부터): views / 'view_lab'

SELECT table_schema, table_name
FROM information_schema.views
WHERE table_schema = 'view_lab';

-- 예상 실행 결과 | 총 1행
-- table_schema | table_name
-- view_lab | vw_employee_info

-- information_schema.views는 DB에 저장된 VIEW 목록을 보여 주는 시스템 VIEW입니다.
-- 조회 결과가 아니라 "VIEW라는 객체가 저장되어 있다"는 사실을 확인하는 SQL입니다.

-- -----------------------------------------------------------------------------

-- [예제 04] 같은 이름으로 다시 만들면? | 선택 참고
-- 수업 진행: 교안 06쪽
-- 교안 설명: 6쪽
-- 문제: 이미 있는 이름(vw_employee_info)으로 VIEW를 한 번 더 만들어 보고 어떤 오류가 나는지 확인한다.

-- 빈칸 정답(위에서부터): vw_employee_info

CREATE VIEW view_lab.vw_employee_info AS
SELECT employee_id, first_name
FROM public.employees;

-- 예상 실행 결과 | 오류 발생 (정상입니다)
-- ERROR:  relation "vw_employee_info" already exists

-- 같은 스키마에 같은 이름의 VIEW가 있으면 만들 수 없습니다. DBeaver에서는 SQL Error [42P07]로 보입니다.
-- 고치는 방법: DROP VIEW로 먼저 지운 뒤(8쪽) 다시 CREATE VIEW를 실행합니다.
-- 참고: CREATE OR REPLACE VIEW 문법도 있지만, 기존 열을 빼거나 순서를 바꾸면 오류가 납니다.
--       그래서 이번 장에서는 "DROP 후 CREATE" 방식만 사용합니다.

-- -----------------------------------------------------------------------------

-- 교안 07쪽 | SELECT: VIEW를 테이블처럼 사용
-- [핵심 실습 02] VIEW 조회 및 정렬
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: vw_employee_info에서 사번 순으로 처음 4명의 사번·이름·부서명·급여를 조회하시오.

-- 모범답안

SELECT employee_id, first_name,
       department_name, salary
FROM view_lab.vw_employee_info
ORDER BY employee_id
LIMIT 4;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지, 열이 employee_id | first_name | department_name | salary 순서인지 확인하세요.
-- ② 100번 민수(경영지원팀, 13300000)부터 103번 수빈까지 나오면 교안 7쪽 표와 같습니다.
-- ③ FROM에 JOIN을 쓰지 않았는데 부서명이 나오는 것이 VIEW의 효과입니다.

-- 예상 실행 결과 | 총 4행
-- employee_id | first_name | department_name | salary
-- 100 | 민수 | 경영지원팀 | 13300000
-- 101 | 서연 | 경영지원팀 | 8200000
-- 102 | 지훈 | 인사팀 | 8000000
-- 103 | 수빈 | 재무팀 | 7800000

-- -----------------------------------------------------------------------------

-- [핵심 실습 03] VIEW에 WHERE 조건 적용
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: vw_employee_info에서 개발팀 직원의 사번·이름·급여를 사번 순으로 조회하시오.

-- 모범답안

SELECT employee_id, first_name, salary
FROM view_lab.vw_employee_info
WHERE department_name = '개발팀'
ORDER BY employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 16행인지, 열이 employee_id | first_name | salary 순서인지 확인하세요.
-- ② 16행이 나오면 맞습니다. 교안 7쪽의 "개발팀 직원만 조회 (16행)"과 같습니다.
-- ③ 0행이면 따옴표 안의 부서명(개발팀) 철자와 공백을 확인하세요.

-- 예상 실행 결과 | 총 16행 (처음 6행 표시)
-- employee_id | first_name | salary
-- 104 | 현우 | 8000000
-- 123 | 시우 | 5900000
-- 124 | 민지 | 6800000
-- 125 | 윤서 | 4800000
-- 126 | 은우 | 6000000
-- 127 | 지원 | 6300000

-- -----------------------------------------------------------------------------

-- [예제 05] VIEW로 부서별 직원 수 집계 | 함께 채우기
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: vw_employee_info를 부서명으로 묶어 부서별 직원 수를 구하고, 직원 수가 많은 순으로 정렬한다.

-- 빈칸 정답(위에서부터): GROUP BY

SELECT department_name, COUNT(*) AS 직원수
FROM view_lab.vw_employee_info
GROUP BY department_name
ORDER BY 직원수 DESC, department_name;

-- 예상 실행 결과 | 총 9행
-- department_name | 직원수
-- 개발팀 | 16
-- 데이터분석팀 | 11
-- 영업팀 | 9
-- 마케팅팀 | 7
-- 경영지원팀 | 6
-- 고객지원팀 | 6
-- 인사팀 | 6
-- 재무팀 | 6
-- NULL | 2

-- department_name이 NULL인 행(2명)은 부서가 없는 직원입니다.
-- VIEW를 LEFT JOIN으로 만들었기 때문에 이 직원들도 VIEW에 남아 있습니다.

-- -----------------------------------------------------------------------------

-- [예제 06] VIEW에서 급여 상위 5명 | 함께 채우기
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: vw_employee_info에서 급여가 높은 순으로 5명을 조회한다. 급여가 같으면 사번 순으로 정렬한다.

-- 빈칸 정답(위에서부터): DESC / 5

SELECT employee_id, first_name, department_name, salary
FROM view_lab.vw_employee_info
ORDER BY salary DESC, employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name | department_name | salary
-- 100 | 민수 | 경영지원팀 | 13300000
-- 101 | 서연 | 경영지원팀 | 8200000
-- 102 | 지훈 | 인사팀 | 8000000
-- 104 | 현우 | 개발팀 | 8000000
-- 106 | 도윤 | 영업팀 | 7900000

-- 102번 지훈과 104번 현우는 급여가 8000000으로 같아서, 사번 순 정렬로 순서를 정했습니다.

-- -----------------------------------------------------------------------------

-- [예제 07] VIEW에서 부서가 없는 직원 찾기 | 선택 참고
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: vw_employee_info에서 부서명이 비어 있는(NULL) 직원을 조회한다.

-- 빈칸 정답(위에서부터): IS NULL

SELECT employee_id, first_name, department_name
FROM view_lab.vw_employee_info
WHERE department_name IS NULL;

-- 예상 실행 결과 | 총 2행
-- employee_id | first_name | department_name
-- 167 | 소율 | NULL
-- 168 | 보라 | NULL

-- = NULL로 쓰면 0행이 나옵니다. NULL은 IS NULL로 비교합니다.

-- -----------------------------------------------------------------------------

-- 교안 08쪽 | DROP VIEW: 사용한 VIEW 삭제
-- [핵심 실습 04] VIEW 삭제하기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: vw_employee_info VIEW를 삭제하고, view_lab 스키마에 남은 VIEW 수를 확인하시오.

-- 모범답안

DROP VIEW view_lab.vw_employee_info;

SELECT COUNT(*) AS 남은_view_수
FROM information_schema.views
WHERE table_schema = 'view_lab';

-- 결과 확인 방법
-- ① 1번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 1행인지, 열 이름이 남은_view_수인지 확인하세요.
-- ③ 남은_view_수가 0이면 VIEW가 삭제된 것입니다.
-- ④ DBeaver 탐색 창에서 F5로 새로고침하면 view_lab > Views 아래가 비어 있습니다.

-- 실행 결과 1 | DROP VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 남은_view_수
-- 0

-- -----------------------------------------------------------------------------

-- [예제 08] 삭제한 VIEW를 조회하면? | 함께 채우기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: 삭제한 vw_employee_info를 조회해 보고 어떤 오류가 나는지 확인한다.

-- 빈칸 정답(위에서부터): vw_employee_info

SELECT *
FROM view_lab.vw_employee_info;

-- 예상 실행 결과 | 오류 발생 (정상입니다)
-- ERROR:  relation "view_lab.vw_employee_info" does not exist

-- 오류가 나는 것이 정상입니다. DBeaver에서는 SQL Error [42P01]로 보입니다.
-- PostgreSQL이 한국어로 설정되어 있으면 "릴레이션이 없습니다"처럼 한국어로 보일 수 있습니다.

-- -----------------------------------------------------------------------------

-- [예제 09] 원본 테이블은 그대로인지 확인 | 함께 채우기
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: VIEW를 지운 뒤에도 원본 직원·부서 테이블의 행 수가 그대로인지 확인한다.

-- 빈칸 정답(위에서부터): employees / departments

SELECT COUNT(*) AS 직원수
FROM public.employees;

SELECT COUNT(*) AS 부서수
FROM public.departments;

-- 예상 실행 결과 1 | 총 1행
-- 직원수
-- 69

-- 예상 실행 결과 2 | 총 1행
-- 부서수
-- 9

-- 직원 69명, 부서 9개가 그대로입니다. DROP VIEW는 VIEW 객체만 지웁니다.

-- -----------------------------------------------------------------------------

-- [예제 10] 없는 VIEW를 오류 없이 지우기 | 선택 참고
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: 이미 지운 vw_employee_info를 IF EXISTS를 붙여 다시 지워 본다.

-- 빈칸 정답(위에서부터): IF EXISTS

DROP VIEW IF EXISTS view_lab.vw_employee_info;

-- 실행 결과 | DROP VIEW 완료 (결과 표 없음)
-- NOTICE:  view "vw_employee_info" does not exist, skipping

-- VIEW가 없어도 오류 대신 알림(NOTICE)만 나옵니다.
-- 파일을 처음부터 다시 실행할 때 "없으면 넘어가고, 있으면 지우기"로 편리하게 쓸 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 09쪽 | 10장 핵심 정리
-- [핵심 실습 05] CREATE → SELECT → DROP 한 번에
-- 수업 진행: 교안 09쪽
-- 교안 설명: 6~9쪽
-- 문제: 직원 사번·이름·직무명·급여를 보여 주는 VIEW view_lab.vw_employee_job을 만드시오. (employees와 jobs를 job_id로 연결)
--       만든 VIEW에서 직무명이 팀장인 직원의 사번·이름·급여를 사번 순으로 조회한 뒤, VIEW를 삭제하시오.

-- 모범답안

CREATE VIEW view_lab.vw_employee_job AS
SELECT e.employee_id, e.first_name, j.job_title, e.salary
FROM public.employees e
JOIN public.jobs j
  ON e.job_id = j.job_id;

SELECT employee_id, first_name, salary
FROM view_lab.vw_employee_job
WHERE job_title = '팀장'
ORDER BY employee_id;

DROP VIEW view_lab.vw_employee_job;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ② 2번 문장 후 결과 창 아래 행 수가 8행인지, 열이 employee_id | first_name | salary 순서인지 확인하세요.
-- ③ 3번 문장(DROP VIEW) 후 결과 창에 Statistics 탭이 나오고 오류 창이 없으면 성공입니다.
-- ④ 조회 결과가 101번 서연부터 108번 준호까지 8행이면 맞습니다.
-- ⑤ 세 문장을 순서대로 하나씩 실행하세요. DROP을 먼저 실행하면 조회에서 오류가 납니다.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 8행
-- employee_id | first_name | salary
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 103 | 수빈 | 7800000
-- 104 | 현우 | 8000000
-- 105 | 지은 | 7800000
-- 106 | 도윤 | 7900000
-- 107 | 하린 | 7600000
-- 108 | 준호 | 7900000

-- 실행 결과 3 | DROP VIEW 완료 (결과 표 없음)

-- -----------------------------------------------------------------------------

-- [정리] 처음부터 다시 실습하고 싶을 때 실행하세요. (VIEW가 없어도 오류가 나지 않습니다)

DROP VIEW IF EXISTS view_lab.vw_employee_info;
DROP VIEW IF EXISTS view_lab.vw_employee_job;
