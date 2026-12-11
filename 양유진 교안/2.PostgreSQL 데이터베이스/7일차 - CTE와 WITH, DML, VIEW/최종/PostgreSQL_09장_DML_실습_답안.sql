-- PostgreSQL 09장 | DML | 실습 모범답안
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

-- [실습 01] 새 직원 등록
-- 교안에서 찾기: 교안 09쪽
-- 교안 설명: 09, 22쪽
-- 문제: 사번 901, 이름 하늘, 급여 390만 원인 직원을 추가하시오. 추가한 행의 모든 열을 RETURNING으로 확인하시오.

-- 모범답안

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (901, '하늘', 3900000)
RETURNING *;

-- 예상 실행 결과 | SQL 1 (INSERT) | 총 1행
-- employee_id | first_name | salary
-- 901 | 하늘 | 3900000

-- 풀이 확인: 뒤의 실습 02와 03에서도 901번을 사용합니다.

-- -----------------------------------------------------------------------------

-- [실습 02] 등록한 직원의 급여 조정
-- 교안에서 찾기: 교안 13쪽
-- 교안 설명: 06, 13, 15쪽
-- 문제: 901번을 먼저 조회하시오. 기존 급여를 20만 원 올리고 RETURNING으로 변경 후 모든 열을 확인하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 901;

UPDATE pg_temp.employee_demo
SET salary = salary + 200000
WHERE employee_id = 901
RETURNING *;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 901 | 하늘 | 3900000

-- 예상 실행 결과 | SQL 2 (UPDATE) | 총 1행
-- employee_id | first_name | salary
-- 901 | 하늘 | 4100000

-- 풀이 확인: 기존 급여에 200000을 더하면 410만 원입니다.

-- -----------------------------------------------------------------------------

-- [실습 03] 직원 등록 취소
-- 교안에서 찾기: 교안 16쪽
-- 교안 설명: 06, 16, 22쪽
-- 문제: 901번을 먼저 조회하시오. 같은 조건으로 삭제한 행의 모든 열을 RETURNING으로 출력하고, 다시 조회해 삭제 여부를 확인하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 901;

DELETE FROM pg_temp.employee_demo
WHERE employee_id = 901
RETURNING *;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 901;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 901 | 하늘 | 4100000

-- 예상 실행 결과 | SQL 2 (DELETE) | 총 1행
-- employee_id | first_name | salary
-- 901 | 하늘 | 4100000

-- 예상 실행 결과 | SQL 3 (SELECT) | 총 0행
-- employee_id | first_name | salary
-- 열 이름만 보이고 데이터 행은 없습니다.

-- 풀이 확인: 마지막 조회 결과는 0행입니다.

-- -----------------------------------------------------------------------------

-- [실습 04] 삭제한 행 되돌리기
-- 교안에서 찾기: 교안 19쪽
-- 교안 설명: 16, 19, 20쪽
-- 문제: 102번 직원을 먼저 조회하시오. BEGIN으로 시작하여 해당 직원만 삭제하고 RETURNING으로 모든 열을 확인하시오. 삭제 직후와 ROLLBACK 후에 각각 같은 사번을 조회하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 102;

BEGIN;

DELETE FROM pg_temp.employee_demo
WHERE employee_id = 102
RETURNING *;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 102;

ROLLBACK;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 102;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 102 | 지훈 | 8000000

-- 예상 실행 결과 | SQL 3 (DELETE) | 총 1행
-- employee_id | first_name | salary
-- 102 | 지훈 | 8000000

-- 예상 실행 결과 | SQL 4 (SELECT) | 총 0행
-- employee_id | first_name | salary
-- 열 이름만 보이고 데이터 행은 없습니다.

-- 예상 실행 결과 | SQL 6 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 102 | 지훈 | 8000000

-- 풀이 확인: 삭제 직후에는 0행이지만 취소하면 지훈의 행이 다시 보입니다.

