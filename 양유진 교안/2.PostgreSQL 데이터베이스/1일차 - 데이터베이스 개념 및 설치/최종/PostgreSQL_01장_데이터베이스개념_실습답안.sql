-- PostgreSQL 01장 | 데이터베이스 개념 | 실습 | 답안 (12문항)
-- 실행 환경: PostgreSQL / DBeaver, UTF-8
-- 준비: hd에 연결한 뒤 hd_sample_data.sql 적재가 완료되었는지 확인하세요.
-- 예상 결과의 NULL은 값이 비어 있음을 뜻합니다.
-- 수업 01~07번을 복습합니다. 01~03번은 개념, 04~12번은 한 테이블을 조회하는 문제입니다.
-- 문항에 해당하는 SQL을 선택하여 실행하고 아래 결과와 비교하세요.

-- -----------------------------------------------------------------------------
-- [실습 01] 데이터베이스 용어 확인
-- 데이터베이스와 DBMS의 역할을 hd와 PostgreSQL을 예로 들어 설명하시오.

-- 모범답안
-- hd는 테이블과 데이터를 담는 데이터베이스이다. PostgreSQL은 데이터베이스를 관리하는 DBMS이다.

-- -----------------------------------------------------------------------------
-- [실습 02] PK와 FK 구분
-- departments.department_id와 employees.department_id가 각 테이블에서 어떤 키인지 쓰시오.

-- 모범답안
-- departments의 department_id는 부서를 구별하는 PK이다.
-- employees의 department_id는 departments의 해당 부서를 가리키는 FK이다.

-- -----------------------------------------------------------------------------
-- [실습 03] CRUD의 명령어
-- 데이터 생성·조회·수정·삭제에 해당하는 SQL 명령어를 순서대로 쓰시오.

-- 모범답안
-- 생성 INSERT, 조회 SELECT, 수정 UPDATE, 삭제 DELETE.

-- -----------------------------------------------------------------------------
-- [실습 04] 직원 이름 네 명 확인
-- employees에서 사번, 성, 이름을 사번이 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- employee_id | last_name | first_name
-- 100 | 박 | 민수
-- 101 | 임 | 서연
-- 102 | 안 | 지훈
-- 103 | 이 | 수빈

-- 모범답안
SELECT employee_id, last_name, first_name
FROM employees
ORDER BY employee_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [실습 05] 직원 한 명 찾기
-- employees에서 사번이 108인 직원의 사번, 성, 이름, 입사일을 조회하는 SQL을 작성하시오.

-- 예상 결과 | 1행
-- employee_id | last_name | first_name | hire_date
-- 108 | 권 | 준호 | 2018-04-18

-- 모범답안
SELECT employee_id, last_name, first_name, hire_date
FROM employees
WHERE employee_id = 108;

-- -----------------------------------------------------------------------------
-- [실습 06] 부서 기본 정보 읽기
-- departments에서 부서번호(department_id)와 부서명(department_name)을
-- 부서번호가 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- department_id | department_name
-- 10 | 경영지원팀
-- 20 | 인사팀
-- 30 | 재무팀
-- 40 | 개발팀

-- 모범답안
SELECT department_id, department_name
FROM departments
ORDER BY department_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [실습 07] 데이터분석팀 소속 직원
-- employees에서 부서번호가 50인 직원의 사번, 이름, 부서번호를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | first_name | department_id
-- 105 | 지은 | 50
-- 138 | 주원 | 50
-- 139 | 혜원 | 50

-- 모범답안
SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id = 50
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [실습 08] 고용상태로 검색
-- employees에서 고용상태가 휴직인 직원의 사번, 이름, 고용상태를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 2행
-- employee_id | first_name | employment_status
-- 120 | 재현 | 휴직
-- 142 | 승현 | 휴직

-- 모범답안
SELECT employee_id, first_name, employment_status
FROM employees
WHERE employment_status = '휴직'
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [실습 09] 부서가 비어 있는 직원
-- employees에서 부서번호가 NULL인 직원의 사번과 부서번호를
-- 사번이 작은 순서로 조회하는 SQL을 작성하시오.

-- 예상 결과 | 2행
-- employee_id | department_id
-- 167 | NULL
-- 168 | NULL

-- 모범답안
SELECT employee_id, department_id
FROM employees
WHERE department_id IS NULL
ORDER BY employee_id;

-- -----------------------------------------------------------------------------
-- [실습 10] 입사일과 급여 확인
-- employees에서 2025년 1월 1일부터 입사한 직원의 사번, 입사일, 급여를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | hire_date | salary
-- 111 | 2026-10-06 | 3400000
-- 113 | 2025-04-06 | 3800000
-- 116 | 2025-04-12 | 3500000

-- 모범답안
SELECT employee_id, hire_date, salary
FROM employees
WHERE hire_date >= DATE '2025-01-01'
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [실습 11] 급여가 높은 직원
-- employees에서 사번, 이름, 급여를 급여가 높은 순서로 처음 4행 조회하는 SQL을 작성하시오.
-- 급여가 같으면 사번이 작은 직원이 먼저 오도록 하시오.

-- 예상 결과 | 4행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000
-- 104 | 현우 | 8000000

-- 모범답안
SELECT employee_id, first_name, salary
FROM employees
ORDER BY salary DESC, employee_id ASC
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [실습 12] 개발팀 프로젝트 찾기
-- projects에서 개발팀(부서번호 40)이 맡은 프로젝트의 번호(project_id)와
-- 이름(project_name)을 프로젝트번호가 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- project_id | project_name
-- 1 | 고객관리 CRM 개선
-- 4 | 전자결재 고도화
-- 10 | 모바일 서비스 개편

-- 모범답안
SELECT project_id, project_name
FROM projects
WHERE department_id = 40
ORDER BY project_id
LIMIT 3;

-- 문서 끝
