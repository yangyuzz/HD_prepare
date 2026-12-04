-- PostgreSQL 05장 | DDL | 수업 모범답안
-- 교안: PostgreSQL_05장_DDL.pptx
-- 핵심 실습 2문항은 CREATE TABLE 또는 ALTER TABLE부터 직접 작성하세요.
-- 예제 5개에는 실행하거나 결과를 관찰할 SQL이 제공됩니다.

-- -----------------------------------------------------------------------------

-- 준비 다음 SQL을 순서대로 실행합니다. 현재_데이터베이스에 hd가 표시되는지 확인하세요.
-- DBeaver 자동 커밋 모드에서 진행하세요. BEGIN과 ROLLBACK이 있는 예제는 해당 블록 전체를 실행합니다.
-- DBeaver에서 SQL을 실행한 후 아래에 제공된 확인 SELECT를 실행해 결과 그리드를 확인하세요.
-- 연습 객체는 모두 ddl_lab 스키마에 둡니다. public 테이블은 조회 또는 FK 참조에 사용합니다.
-- 처음부터 다시 할 때만 아래 초기화 문장의 주석을 풀고 실행하세요.

DO $hd_only$
BEGIN
    IF current_database() <> 'hd' THEN
        RAISE EXCEPTION '현재 연결된 DB는 %입니다. hd에 연결하세요.', current_database();
    END IF;
END;
$hd_only$;

SELECT current_database() AS 현재_데이터베이스;
CREATE SCHEMA IF NOT EXISTS ddl_lab;

-- DROP TABLE IF EXISTS ddl_lab.ch05_answer_employee_training;

-- -----------------------------------------------------------------------------

-- [예제 01] 기존 인사 테이블에서 참조할 직원 확인
-- 교안 설명: 07쪽
-- 학습 기록에서 참조할 두 직원이 실제로 있는지 조회합니다.

SELECT employee_id, first_name, department_id
FROM public.employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;

-- 확인할 결과
-- 2행. 123번 시우와 124번 민지가 나오며, 두 직원 모두 부서번호가 40입니다.

-- -----------------------------------------------------------------------------

-- [핵심 실습 01] 교육 기록 테이블의 구조와 제약조건 정의
-- 교안 설명: 09쪽, 11쪽, 12쪽, 13쪽, 14쪽, 15쪽, 17쪽
-- ddl_lab.ch05_answer_employee_training 테이블을 생성하는 SQL을 작성하시오.
-- training_id는 INTEGER 기본키, employee_id는 INTEGER 필수값으로 public.employees(employee_id)를 참조합니다.
-- course_name은 필수 VARCHAR(60), score는 INTEGER이며 입력값은 0~100만 허용하고 NULL은 허용합니다.
-- training_status는 VARCHAR(10) 필수값으로 기본값을 '수강중'으로 지정합니다.
-- 같은 직원이 동일 과정에 두 번 등록할 수 없도록 employee_id와 course_name의 조합에 UNIQUE를 지정하시오.

-- 모범답안
CREATE TABLE ddl_lab.ch05_answer_employee_training (
    training_id INTEGER PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES public.employees(employee_id),
    course_name VARCHAR(60) NOT NULL,
    score INTEGER CHECK (score BETWEEN 0 AND 100),
    training_status VARCHAR(10) NOT NULL DEFAULT '수강중',
    UNIQUE (employee_id, course_name)
);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch05_answer_employee_training'
ORDER BY ordinal_position;

SELECT CASE contype
           WHEN 'p' THEN 'PRIMARY KEY'
           WHEN 'u' THEN 'UNIQUE'
           WHEN 'f' THEN 'FOREIGN KEY'
           WHEN 'c' THEN 'CHECK'
       END AS 제약종류
FROM pg_constraint
WHERE conrelid = 'ddl_lab.ch05_answer_employee_training'::regclass
  AND contype IN ('p', 'u', 'f', 'c')
ORDER BY 제약종류;

-- 확인할 결과
-- 첫 번째 조회에는 training_id, employee_id, course_name, score, training_status가 순서대로 나옵니다.
-- course_name의 최대 길이는 60, training_status는 10입니다. score의 is_nullable은 YES, 나머지는 NO입니다.
-- 두 번째 조회에서는 CHECK, FOREIGN KEY, PRIMARY KEY, UNIQUE가 각각 한 행씩 나옵니다.

-- -----------------------------------------------------------------------------

-- [예제 02] 제약조건을 통과하는 표본 등록
-- 교안 설명: 11쪽, 13쪽, 14쪽
-- 제공된 INSERT로 유효한 교육 기록을 넣습니다. 상태 열을 생략했을 때와 선택 입력인 점수를 NULL로 뒀을 때를 비교합니다.

INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
VALUES (1, 123, 'SQL 기초', 95),
       (2, 124, 'SQL 기초', 88),
       (3, 123, 'DDL 복습', NULL);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT training_id, employee_id, course_name, score, training_status
FROM ddl_lab.ch05_answer_employee_training
ORDER BY training_id;

-- 확인할 결과
-- 3행입니다. 상태는 세 행 모두 수강중이며, 3번 교육 기록의 score는 NULL입니다.
-- training_id | employee_id | course_name | score | training_status
-- 1 | 123 | SQL 기초 | 95 | 수강중
-- 2 | 124 | SQL 기초 | 88 | 수강중
-- 3 | 123 | DDL 복습 | NULL | 수강중

-- -----------------------------------------------------------------------------

-- [예제 03] 잘못된 입력을 거부하는 제약조건 비교
-- 교안 설명: 11쪽, 12쪽, 13쪽, 14쪽, 15쪽
-- 입력마다 어떤 제약조건이 적용되는지 먼저 예측합니다. 오류를 확인하려면 해당 INSERT 하나의 주석만 해제해 실행하세요.

-- 테스트 문장은 하나씩 선택해 실행합니다. DBeaver에서 자동 커밋 모드인지 확인하세요.
-- 오류 메시지 또는 상세 정보의 SQLSTATE를 아래 예상과 비교합니다.

-- 기본키 중복 → 23505
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
-- VALUES (1, 124, '기본키 검증', 80);

-- 참조할 직원 없음 → 23503
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
-- VALUES (91, 99999, '외래키 검증', 80);

-- 필수 열에 NULL → 23502
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
-- VALUES (92, 123, NULL, 80);

-- 점수 범위 벗어남 → 23514
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
-- VALUES (93, 123, '범위 검증', 120);

-- 직원·과정 조합 중복 → 23505
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, score)
-- VALUES (94, 123, 'SQL 기초', 80);

-- 기본값이 있는 필수 열에 NULL 명시 → 23502
-- INSERT INTO ddl_lab.ch05_answer_employee_training (training_id, employee_id, course_name, training_status)
-- VALUES (95, 123, '기본값 검증', NULL);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT COUNT(*) AS 남은_교육_기록 FROM ddl_lab.ch05_answer_employee_training;

-- 교안 12쪽 그림에 나오는 실제 프로젝트 배정 두 건을 조회하세요.
SELECT employee_id, project_id
FROM public.employee_projects
WHERE employee_id = 123 AND project_id IN (1, 2)
ORDER BY project_id;

-- 확인할 결과
-- 각 INSERT는 바로 위에 적은 오류 유형으로 거부됩니다. 첫 번째 SELECT의 남은_교육_기록은 3입니다.
-- 두 번째 SELECT는 (123, 1), (123, 2) 두 행을 반환합니다. 직원 번호가 같아도 기본키 조합은 서로 다릅니다.
-- DEFAULT는 열을 생략할 때 적용됩니다. training_status에 NULL을 명시하면 NOT NULL 오류가 납니다.

-- -----------------------------------------------------------------------------

-- [핵심 실습 02] 기존 열과 행을 유지하면서 메모 열 추가
-- 교안 설명: 17쪽
-- ddl_lab.ch05_answer_employee_training에 instructor_note VARCHAR(60) 열을 추가하는 SQL을 작성하시오. 새 열은 NULL을 허용합니다.

-- 모범답안
ALTER TABLE ddl_lab.ch05_answer_employee_training
    ADD COLUMN instructor_note VARCHAR(60);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch05_answer_employee_training'
ORDER BY ordinal_position;

SELECT training_id, instructor_note
FROM ddl_lab.ch05_answer_employee_training
ORDER BY training_id;

-- 확인할 결과
-- 첫 번째 조회의 마지막 행에 instructor_note가 추가됩니다. 자료형은 character varying, 길이는 60, is_nullable은 YES입니다.
-- 두 번째 조회에서 기존 3행이 모두 나오고 메모 값은 각각 NULL입니다.

-- -----------------------------------------------------------------------------

-- [예제 04] TRUNCATE와 DROP 비교
-- 교안 설명: 08쪽, 19쪽
-- 선택 실행 예제입니다. BEGIN부터 마지막 SELECT까지 선택하고 SQL 스크립트로 실행하세요. 실행 중 보이는 세 결과를 비교합니다.

BEGIN;
TRUNCATE TABLE ddl_lab.ch05_answer_employee_training;
SELECT COUNT(*) AS 행을_비운_뒤 FROM ddl_lab.ch05_answer_employee_training;
DROP TABLE ddl_lab.ch05_answer_employee_training;
SELECT to_regclass('ddl_lab.ch05_answer_employee_training') AS 구조를_삭제한_뒤;
ROLLBACK;
SELECT COUNT(*) AS 원복_뒤_행수 FROM ddl_lab.ch05_answer_employee_training;

-- 확인할 결과
-- TRUNCATE 뒤에는 테이블이 남아 조회가 가능하고 행 수는 0입니다. DROP 뒤에는 객체 확인 결과가 NULL입니다. ROLLBACK 뒤에는 원래 3행이 돌아옵니다.

-- -----------------------------------------------------------------------------

-- [예제 05] 테이블 생성 후 ROLLBACK 관찰
-- 교안 설명: 20쪽
-- 선택 실행 예제입니다. BEGIN부터 마지막 SELECT까지 한 번에 SQL 스크립트로 실행하세요.

BEGIN;
CREATE TABLE ddl_lab.ch05_answer_rollback_demo (demo_id INTEGER PRIMARY KEY);
SELECT to_regclass('ddl_lab.ch05_answer_rollback_demo') AS 생성_직후;
ROLLBACK;
SELECT to_regclass('ddl_lab.ch05_answer_rollback_demo') AS 롤백_직후;

-- 확인할 결과
-- 생성 직후에는 ch05_rollback_demo 계열 테이블명이 표시됩니다. 롤백 직후에는 NULL이 표시됩니다.
