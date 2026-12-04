-- PostgreSQL 01장 | 데이터베이스 개념 | 기본과제 | 답안 (12문항)
-- 실행 환경: PostgreSQL / DBeaver, UTF-8
-- 준비: hd에 연결한 뒤 hd_sample_data.sql 적재가 완료되었는지 확인하세요.
-- 예상 결과의 NULL은 값이 비어 있음을 뜻합니다.
-- 수업 03~07번의 SELECT, WHERE, ORDER BY, LIMIT을 사용합니다.
-- 제출 시 문항 아래에 작성한 SQL이 포함된 파일을 제출하세요.
-- 문항에 해당하는 SQL을 선택하여 실행하고 아래 결과와 비교하세요.

-- -----------------------------------------------------------------------------
-- [기본과제 01] 부서 이름 확인
-- departments에서 부서번호가 40인 부서의 번호와 이름을 조회하는 SQL을 작성하시오.

-- 예상 결과 | 1행
-- department_id | department_name
-- 40 | 개발팀

-- 모범답안
SELECT department_id, department_name
FROM departments
WHERE department_id = 40;

-- -----------------------------------------------------------------------------
-- [기본과제 02] 직원 기본 정보 확인
-- employees에서 사번이 123인 직원의 사번, 성, 이름, 급여를 조회하는 SQL을 작성하시오.

-- 예상 결과 | 1행
-- employee_id | last_name | first_name | salary
-- 123 | 임 | 시우 | 5900000

-- 모범답안
SELECT employee_id, last_name, first_name, salary
FROM employees
WHERE employee_id = 123;

-- -----------------------------------------------------------------------------
-- [기본과제 03] 인사팀 사원 조회
-- employees에서 인사팀(부서번호 20) 직원의 사번, 이름, 부서번호를
-- 사번이 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- employee_id | first_name | department_id
-- 102 | 지훈 | 20
-- 113 | 유진 | 20
-- 114 | 지민 | 20
-- 115 | 나윤 | 20

-- 모범답안
SELECT employee_id, first_name, department_id
FROM employees
WHERE department_id = 20
ORDER BY employee_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [기본과제 04] 개발 직무 검색
-- employees에서 직무 ID(job_id)가 DEV인 직원의 사번, 이름, 직무 ID를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | first_name | job_id
-- 123 | 시우 | DEV
-- 124 | 민지 | DEV
-- 125 | 윤서 | DEV

-- 모범답안
SELECT employee_id, first_name, job_id
FROM employees
WHERE job_id = 'DEV'
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [기본과제 05] 퇴사 기록 확인
-- employees에서 고용상태가 퇴사인 직원의 사번, 이름, 고용상태를
-- 사번이 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 2행
-- employee_id | first_name | employment_status
-- 131 | 은지 | 퇴사
-- 158 | 도현 | 퇴사

-- 모범답안
SELECT employee_id, first_name, employment_status
FROM employees
WHERE employment_status = '퇴사'
ORDER BY employee_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [기본과제 06] 연락처 누락 확인
-- employees에서 전화번호가 없는 직원의 사번, 성, 이름, 전화번호를
-- 사번이 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- employee_id | last_name | first_name | phone_number
-- 108 | 권 | 준호 | NULL
-- 117 | 오 | 소연 | NULL
-- 126 | 장 | 은우 | NULL
-- 135 | 강 | 혜진 | NULL

-- 모범답안
SELECT employee_id, last_name, first_name, phone_number
FROM employees
WHERE phone_number IS NULL
ORDER BY employee_id
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [기본과제 07] 4백만 원 미만 급여 확인
-- employees에서 급여가 4000000원 미만인 직원의 사번, 이름, 급여를
-- 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | first_name | salary
-- 109 | 예린 | 3900000
-- 111 | 다은 | 3400000
-- 113 | 유진 | 3800000

-- 모범답안
SELECT employee_id, first_name, salary
FROM employees
WHERE salary < 4000000
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [기본과제 08] 조건 두 개 함께 적용
-- employees에서 개발팀(부서번호 40) 소속이면서 재직 상태인 직원의
-- 사번, 부서번호, 고용상태를 사번이 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- employee_id | department_id | employment_status
-- 104 | 40 | 재직
-- 123 | 40 | 재직
-- 124 | 40 | 재직

-- 모범답안
SELECT employee_id, department_id, employment_status
FROM employees
WHERE department_id = 40
  AND employment_status = '재직'
ORDER BY employee_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [기본과제 09] 최근 입사자 먼저 보기
-- employees에서 2026년 1월 1일부터 입사한 직원의 사번과 입사일을
-- 입사일이 최근인 순서로 처음 4행 조회하시오. 입사일이 같으면 사번이 작은 직원이 먼저 오도록 하시오.

-- 예상 결과 | 4행
-- employee_id | hire_date
-- 111 | 2026-10-06
-- 168 | 2026-09-01
-- 167 | 2026-07-01
-- 152 | 2026-05-22

-- 모범답안
SELECT employee_id, hire_date
FROM employees
WHERE hire_date >= DATE '2026-01-01'
ORDER BY hire_date DESC, employee_id ASC
LIMIT 4;

-- -----------------------------------------------------------------------------
-- [기본과제 10] 부서 50의 급여 순위
-- employees에서 부서번호가 50인 직원의 사번, 이름, 급여를
-- 급여가 높은 순서로 처음 3행 조회하시오. 급여가 같으면 사번이 작은 직원이 먼저 오도록 하시오.

-- 예상 결과 | 3행
-- employee_id | first_name | salary
-- 105 | 지은 | 7800000
-- 146 | 준혁 | 6800000
-- 143 | 유나 | 6300000

-- 모범답안
SELECT employee_id, first_name, salary
FROM employees
WHERE department_id = 50
ORDER BY salary DESC, employee_id ASC
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [기본과제 11] 지역 정보 조회
-- locations에서 지역번호(location_id), 도시(city), 지역(region)을
-- 지역번호가 작은 순서로 처음 3행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 3행
-- location_id | city | region
-- 1 | 서울 | 서울특별시
-- 2 | 판교 | 경기도
-- 3 | 부산 | 부산광역시

-- 모범답안
SELECT location_id, city, region
FROM locations
ORDER BY location_id
LIMIT 3;

-- -----------------------------------------------------------------------------
-- [기본과제 12] 진행 중인 프로젝트 조회
-- projects에서 상태(project_status)가 진행인 프로젝트의 번호, 이름, 상태를
-- 프로젝트번호가 작은 순서로 처음 4행 조회하는 SQL을 작성하시오.

-- 예상 결과 | 4행
-- project_id | project_name | project_status
-- 3 | 생산 데이터 대시보드 | 진행
-- 5 | 온라인 채용 플랫폼 | 진행
-- 6 | 해외 영업시장 조사 | 진행
-- 7 | 고객 문의 자동 분류 | 진행

-- 모범답안
SELECT project_id, project_name, project_status
FROM projects
WHERE project_status = '진행'
ORDER BY project_id
LIMIT 4;

-- 문서 끝
