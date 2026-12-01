-- PostgreSQL 11장 DDL | 실습문제 학생용 정답 및 확인 | 8문항
-- DBeaver에서 hd에 연결한 뒤 준비 문장과 01~08을 순서대로 실행하세요.
-- 정답 실행에는 ddl_lab.ch11_answer_* 테이블을 사용합니다.
-- 본인 실습과 비교할 때는 각 문항의 '결과 확인'을 먼저 읽으세요.
-- 02번을 다시 실행하면 정답용 교육 테이블이 새로 만들어집니다.
-- 07번은 BEGIN부터 마지막 SELECT까지 선택해 SQL 스크립트로 실행하세요.

DO $hd_only$
BEGIN
    IF current_database() <> 'hd' THEN
        RAISE EXCEPTION '실습 중단: 현재 연결된 DB는 % 입니다. hd에 연결하세요.', current_database();
    END IF;
END;
$hd_only$;

CREATE SCHEMA IF NOT EXISTS ddl_lab;

-- [실습 01] 기존 직원의 부서 확인
-- 결과 확인 | 직원 123과 124가 2행으로 나오고, 두 사람의 department_id는 40입니다.
SELECT employee_id, first_name, department_id
FROM public.employees
WHERE employee_id IN (123, 124)
ORDER BY employee_id;

-- [실습 02] 교육 테이블 만들기
-- 정답 | training_id INTEGER PRIMARY KEY
-- 결과 확인 | 열 5개가 순서대로 나오고 training_id가 기본키입니다.
DROP TABLE IF EXISTS ddl_lab.ch11_answer_employee_training;

CREATE TABLE ddl_lab.ch11_answer_employee_training (
    training_id INTEGER PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES public.employees(employee_id),
    course_name VARCHAR(60) NOT NULL,
    score INTEGER CHECK (score BETWEEN 0 AND 100),
    training_status VARCHAR(10) NOT NULL DEFAULT '수강중',
    CONSTRAINT uq_ch11_answer_employee_course UNIQUE (employee_id, course_name)
);

SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch11_answer_employee_training'
ORDER BY ordinal_position;

-- [실습 03] 교육 기록 두 건 넣기
-- 결과 확인 | (1, 123, SQL 기초, 95, 수강중), (2, 124, SQL 기초, 88, 수강중).
-- INSERT에서 training_status를 생략하면 DEFAULT 값인 '수강중'이 들어갑니다.
INSERT INTO ddl_lab.ch11_answer_employee_training
    (training_id, employee_id, course_name, score)
VALUES (1, 123, 'SQL 기초', 95),
       (2, 124, 'SQL 기초', 88);

SELECT training_id, employee_id, course_name, score, training_status
FROM ddl_lab.ch11_answer_employee_training
ORDER BY training_id;

-- [실습 04] 제약조건의 역할 (읽고 확인)
-- PRIMARY KEY | training_id는 중복 및 NULL 불가.
-- FOREIGN KEY | public.employees에 있는 직원 번호만 저장 가능.
-- NOT NULL | course_name과 같이 필수인 열에는 NULL 불가.
-- CHECK | 입력한 점수는 0~100만 허용. 점수를 비워 NULL로 두는 것은 가능.
-- DEFAULT | training_status 입력을 생략하면 '수강중'이 들어감.
-- UNIQUE | 같은 직원이 같은 과정명으로 중복 등록할 수 없음.

-- [실습 05] 강사 메모 열 추가
-- 정답 | ADD COLUMN instructor_note VARCHAR(60)
-- 결과 확인 | instructor_note는 길이 60의 문자 열이고, 기존 2행의 메모는 NULL입니다.
ALTER TABLE ddl_lab.ch11_answer_employee_training
    ADD COLUMN instructor_note VARCHAR(60);

SELECT column_name, data_type, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch11_answer_employee_training'
  AND column_name = 'instructor_note';

SELECT training_id, instructor_note
FROM ddl_lab.ch11_answer_employee_training
ORDER BY training_id;

-- [실습 06] TRUNCATE로 행만 비우기
-- 결과 확인 | 삭제 전 2행, 삭제 후 0행. 삭제 직후에도 COUNT(*)로 테이블을 조회할 수 있습니다.
SELECT COUNT(*) AS 삭제전_행수 FROM ddl_lab.ch11_answer_employee_training;
TRUNCATE TABLE ddl_lab.ch11_answer_employee_training;
SELECT COUNT(*) AS 삭제후_행수 FROM ddl_lab.ch11_answer_employee_training;

-- [실습 07] ROLLBACK으로 테이블 생성 취소
-- 결과 확인 | 만들었을 때는 테이블 이름이 표시되고, 롤백 후에는 NULL이 표시됩니다.
BEGIN;
CREATE TABLE ddl_lab.ch11_answer_rollback_demo (
    demo_id INTEGER PRIMARY KEY
);
SELECT to_regclass('ddl_lab.ch11_answer_rollback_demo') AS 만들었을때;
ROLLBACK;
SELECT to_regclass('ddl_lab.ch11_answer_rollback_demo') AS 롤백후;

-- [실습 08] DROP TABLE로 테이블 삭제
-- 결과 확인 | 테이블존재확인이 NULL이면 테이블 구조까지 삭제된 것입니다.
DROP TABLE ddl_lab.ch11_answer_employee_training;
SELECT to_regclass('ddl_lab.ch11_answer_employee_training') AS 테이블존재확인;

-- [읽고 확인] TRUNCATE ... RESTART IDENTITY는 테이블과 연결된 자동 증가 번호도 초기화합니다.
-- TRUNCATE ... CASCADE는 참조하는 테이블의 행도 비웁니다.
-- DROP TABLE ... CASCADE는 의존하는 객체나 제약조건까지 제거할 수 있습니다.
