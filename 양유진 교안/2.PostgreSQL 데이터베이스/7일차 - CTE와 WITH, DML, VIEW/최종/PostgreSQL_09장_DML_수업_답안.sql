-- PostgreSQL 09장 | DML | 수업 모범답안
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

-- 교안 09쪽 | 직원 한 명 추가
-- [핵심 실습 01] 직원 한 명 추가
-- 수업 진행: 교안 09쪽
-- 교안 설명: 07, 09, 22쪽
-- 문제: 사번 999, 이름 다솔, 급여 420만 원인 직원을 추가하시오. 열 이름을 명시하고 RETURNING으로 추가한 행의 모든 열을 확인하시오.

-- 모범답안

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (999, '다솔', 4200000)
RETURNING *;

-- 예상 실행 결과 | SQL 1 (INSERT) | 총 1행
-- employee_id | first_name | salary
-- 999 | 다솔 | 4200000

-- 풀이 확인: 16쪽에서 이 직원을 삭제합니다. 같은 사번을 두 번 입력하지 마세요.

-- -----------------------------------------------------------------------------

-- 교안 10쪽 | 한 번에 두 행 추가
-- [예제 01] 한 번에 두 행 추가 | 함께 채우기
-- 수업 진행: 교안 10쪽
-- 교안 설명: 09, 10쪽
-- 문제: 빈칸에 새 행의 값을 지정하는 키워드를 넣으세요. 두 직원의 사번과 이름이 모두 표시되는지 확인하세요.

-- 빈칸 정답(위에서부터): VALUES

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (997, '가람', 3500000),
       (998, '나현', 3600000)
RETURNING employee_id, first_name;

-- 예상 실행 결과 | SQL 1 (INSERT) | 총 2행
-- employee_id | first_name
-- 997 | 가람
-- 998 | 나현

-- 풀이 확인: VALUES는 한 번만 쓰고 각 행을 쉼표로 구분합니다.

-- -----------------------------------------------------------------------------

-- 교안 12쪽 | 기본 급여 적용
-- [예제 02] 기본 급여 적용 | 함께 채우기
-- 수업 진행: 교안 12쪽
-- 교안 설명: 11, 12쪽
-- 문제: 빈칸에 열의 기본값을 사용하는 키워드를 넣으세요. 윤아의 급여가 얼마로 입력되는지 확인하세요.

-- 빈칸 정답(위에서부터): DEFAULT

INSERT INTO pg_temp.employee_demo (employee_id, first_name, salary)
VALUES (996, '윤아', DEFAULT)
RETURNING *;

-- 예상 실행 결과 | SQL 1 (INSERT) | 총 1행
-- employee_id | first_name | salary
-- 996 | 윤아 | 0

-- 풀이 확인: 준비 단계에서 salary의 기본값을 0으로 지정했습니다.

-- 다른 풀이 | 급여 열을 생략해도 기본값이 적용됩니다. 같은 사번이므로 두 풀이 중 하나만 실행하세요.
-- INSERT INTO pg_temp.employee_demo (employee_id, first_name)
-- VALUES (996, '윤아')
-- RETURNING *;

-- -----------------------------------------------------------------------------

-- 교안 13쪽 | 한 사람의 급여 인상
-- [핵심 실습 02] 한 사람의 급여 인상
-- 수업 진행: 교안 13쪽
-- 교안 설명: 06, 13, 14, 15쪽
-- 문제: 101번 직원만 SELECT로 먼저 확인하시오. 같은 조건으로 기존 급여를 10만 원 올리고 RETURNING으로 변경 후 전체 열을 확인하시오.

-- 교안 14~15쪽은 별도의 설명 예시입니다. 이어서 실행하면 급여가 달라집니다.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 101;

UPDATE pg_temp.employee_demo
SET salary = salary + 100000
WHERE employee_id = 101
RETURNING *;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 101 | 서연 | 8200000

-- 예상 실행 결과 | SQL 2 (UPDATE) | 총 1행
-- employee_id | first_name | salary
-- 101 | 서연 | 8300000

-- 풀이 확인: 서연 한 명의 급여만 820만 원에서 830만 원으로 바뀝니다. 14~15쪽은 독립적인 설명 예시이므로 이어서 실행하지 마세요.

-- -----------------------------------------------------------------------------

-- 교안 16쪽 | 추가한 직원 삭제
-- [핵심 실습 03] 추가한 직원 삭제
-- 수업 진행: 교안 16쪽
-- 교안 설명: 06, 16, 22쪽
-- 문제: 핵심 실습 01에서 추가한 999번을 먼저 조회하시오. 같은 조건으로 삭제하면서 RETURNING으로 삭제된 행을 확인하시오. 다시 조회해 사라졌는지 확인하시오.

-- 모범답안

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 999;

DELETE FROM pg_temp.employee_demo
WHERE employee_id = 999
RETURNING *;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 999;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 999 | 다솔 | 4200000

-- 예상 실행 결과 | SQL 2 (DELETE) | 총 1행
-- employee_id | first_name | salary
-- 999 | 다솔 | 4200000

-- 예상 실행 결과 | SQL 3 (SELECT) | 총 0행
-- employee_id | first_name | salary
-- 열 이름만 보이고 데이터 행은 없습니다.

-- 풀이 확인: DELETE의 RETURNING에는 다솔이 보이고, 마지막 SELECT에는 남은 행이 없습니다.

-- -----------------------------------------------------------------------------

-- 교안 19쪽 | 급여 변경 취소
-- [예제 03] 급여 변경 취소 | 함께 채우기
-- 수업 진행: 교안 19쪽
-- 교안 설명: 19, 20, 21쪽
-- 문제: 100번 직원의 급여를 확인한 뒤 BEGIN부터 한 문장씩 실행하세요. 빈칸에 변경을 취소하는 명령을 넣고 마지막 SELECT로 원래 급여를 확인하세요.

-- 빈칸 정답(위에서부터): ROLLBACK

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 100;

BEGIN;

UPDATE pg_temp.employee_demo
SET salary = salary + 100000
WHERE employee_id = 100
RETURNING *;

ROLLBACK;

SELECT * FROM pg_temp.employee_demo
WHERE employee_id = 100;

-- 예상 실행 결과 | SQL 1 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000

-- 예상 실행 결과 | SQL 3 (UPDATE) | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13400000

-- 예상 실행 결과 | SQL 5 (SELECT) | 총 1행
-- employee_id | first_name | salary
-- 100 | 민수 | 13300000

-- 풀이 확인: 변경 직후에는 1,340만 원이고 취소 후에는 1,330만 원입니다.

