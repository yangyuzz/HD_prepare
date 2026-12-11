-- PostgreSQL 09장 | DML | 기본과제 모범답안
-- 교안: PostgreSQL_09장_DML.pptx
-- hd_sample_data.sql을 적재한 hd에서 이 파일 전용으로 새 연결을 열고 Auto-commit 상태에서 시작하세요.
-- 준비부터 마지막 문항까지 같은 연결에서 순서대로 한 번씩 실행하세요. 다시 시작하려면 새 연결에서 준비부터 실행하세요.
-- 이미 처리한 문장을 다시 실행하지 마세요. 준비 중 오류가 나면 멈추고 새 연결에서 시작하세요.
-- 한 문장에 커서를 두고 Ctrl+Enter로 실행하세요. 교안의 예시 SQL은 따로 실행하지 마세요.
-- 교안의 employee_demo 앞에 pg_temp.를 붙이면 현재 연결의 임시 테이블만 지정할 수 있습니다.
-- 변경 대상은 임시 테이블 pg_temp.employee_demo입니다. 원본 employees는 준비할 때 읽기만 합니다.
-- UPDATE와 DELETE 전에는 SELECT 결과를 확인하세요. 예상과 다르면 다음 문장을 실행하지 마세요.
-- BEGIN 뒤에는 같은 연결에서 결과를 확인하고 지정된 COMMIT 또는 ROLLBACK까지 실행하세요.
-- BEGIN 이후 결과가 다르거나 오류가 나면 COMMIT하지 말고 ROLLBACK을 실행하세요.
-- 결과는 사번, 값, 행 수로 비교하세요. 여러 행의 표시 순서는 달라도 됩니다.
-- 아래 모범답안을 순서대로 실행하세요. 주석 처리한 다른 풀이는 비교용입니다.

-- -----------------------------------------------------------------------------

-- [실습 준비] 교안 07쪽 | 아래 세 문장을 순서대로 실행하세요.

CREATE TEMP TABLE employee_demo (
    employee_id INT PRIMARY KEY,
    first_name VARCHAR(30),
    salary INT DEFAULT 0
);

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
SELECT employee_id, first_name, salary
FROM employees
WHERE employee_id IN (100, 101, 102);

SELECT * FROM pg_temp.employee_demo ORDER BY employee_id;

-- 초기 결과 | 총 3행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000
-- 101 | 서연 | 8200000
-- 102 | 지훈 | 8000000

-- -----------------------------------------------------------------------------

-- [기본과제 01] 급여 미정 직원 등록
-- 교안에서 찾기: 교안 12쪽
-- 교안 설명: 09, 11, 12쪽
-- 문제: 사번 910, 이름 수아인 직원을 추가하시오. 급여에는 테이블의 기본값을 적용하고 RETURNING으로 전체 열을 확인하시오.

-- 모범답안

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (910, '수아', DEFAULT)
RETURNING *;

-- 예상 실행 결과 | SQL 1 (INSERT) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 0

-- 풀이 확인: 기본값을 지정한 열은 입력 목록에서 생략해도 됩니다.

-- 다른 풀이 | 급여 열을 생략해도 기본값이 적용됩니다. 같은 사번이므로 두 풀이 중 하나만 실행하세요.
-- INSERT INTO pg_temp.employee_demo (employee_id, first_name)
-- VALUES (910, '수아')
-- RETURNING *;

-- -----------------------------------------------------------------------------

-- [기본과제 02] 급여 입력 후 확정
-- 교안에서 찾기: 교안 20쪽
-- 교안 설명: 06, 13, 19, 20, 21쪽
-- 문제: 910번을 먼저 조회하시오. BEGIN으로 시작하여 이 직원의 급여를 380만 원으로 지정하고 RETURNING으로 전체 열을 확인하시오. 결과가 맞으면 COMMIT한 뒤 같은 직원을 다시 조회하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 910;

BEGIN;

UPDATE pg_temp.employee_demo
SET salary = 3800000
WHERE employee_id = 910
RETURNING *;

COMMIT;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 910;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 0

-- 예상 실행 결과 | SQL 3 (UPDATE) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 3800000

-- 예상 실행 결과 | SQL 5 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 3800000

-- 풀이 확인: 확정한 급여는 다음 트랜잭션을 취소해도 유지됩니다. 임시 테이블 자체는 연결을 닫으면 사라집니다.

-- -----------------------------------------------------------------------------

-- [기본과제 03] 삭제 취소 후 확정한 급여 확인
-- 교안에서 찾기: 교안 19쪽
-- 교안 설명: 16, 19, 20쪽
-- 문제: 910번을 먼저 조회하시오. 새 트랜잭션에서 이 직원만 삭제하고 RETURNING으로 모든 열을 확인하시오. 다시 조회한 후 삭제를 취소하고, 마지막으로 해당 직원의 급여가 과제 02에서 확정한 값인지 전체 열을 조회해 확인하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 910;

BEGIN;

DELETE FROM pg_temp.employee_demo
WHERE employee_id = 910
RETURNING *;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 910;

ROLLBACK;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 910;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 3800000

-- 예상 실행 결과 | SQL 3 (DELETE) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 3800000

-- 예상 실행 결과 | SQL 4 (SELECT) | 총 0행
-- employee_id | first_name | salary
-- 열 이름만 보이고 데이터 행은 없습니다.

-- 예상 실행 결과 | SQL 6 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 910 | 수아 | 3800000

-- 풀이 확인: 이번 삭제만 취소됩니다. 급여가 0으로 돌아가지 않고 380만 원으로 남습니다.

