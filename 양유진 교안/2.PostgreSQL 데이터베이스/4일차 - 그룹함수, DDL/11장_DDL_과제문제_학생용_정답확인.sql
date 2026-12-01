-- PostgreSQL 11장 DDL | 과제문제 학생용 정답 및 확인 | 5문항
-- DBeaver에서 hd에 연결한 뒤 준비 문장과 01~05를 순서대로 실행하세요.
-- 정답 실행에는 ddl_lab.ch11_answer_homework_notes를 사용합니다.
-- 본인 테이블을 확인하려면 각 SELECT의 테이블 이름을
-- ddl_lab.ch11_homework_notes로 바꿔 조회 문장만 실행하세요.

DO $hd_only$
BEGIN
    IF current_database() <> 'hd' THEN
        RAISE EXCEPTION '실습 중단: 현재 연결된 DB는 % 입니다. hd에 연결하세요.', current_database();
    END IF;
END;
$hd_only$;

CREATE SCHEMA IF NOT EXISTS ddl_lab;

-- [과제 01] 숙제 테이블 만들기
-- 결과 확인 | note_id, employee_id, memo가 차례대로 나오고, memo의 문자 길이는 50입니다.
-- note_id는 테이블의 기본키입니다.
DROP TABLE IF EXISTS ddl_lab.ch11_answer_homework_notes;

CREATE TABLE ddl_lab.ch11_answer_homework_notes (
    note_id INTEGER PRIMARY KEY,
    employee_id INTEGER,
    memo VARCHAR(50)
);

SELECT column_name, data_type, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch11_answer_homework_notes'
ORDER BY ordinal_position;

-- [과제 02] 직원 123의 메모 입력
-- 결과 확인 | DBeaver의 실행 결과에 삽입된 행이 1개로 표시됩니다.
INSERT INTO ddl_lab.ch11_answer_homework_notes
    (note_id, employee_id, memo)
VALUES (1, 123, 'SQL 공부');

-- [과제 03] 입력한 메모 조회
-- 결과 확인 | (1, 123, SQL 공부) 1행.
SELECT note_id, employee_id, memo
FROM ddl_lab.ch11_answer_homework_notes
ORDER BY note_id;

-- [과제 04] 학습일 열 추가
-- 결과 확인 | study_date가 date 형식으로 추가됩니다. 기존 메모 1행은 유지되고 study_date는 NULL입니다.
ALTER TABLE ddl_lab.ch11_answer_homework_notes
    ADD COLUMN study_date DATE;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch11_answer_homework_notes'
  AND column_name = 'study_date';

SELECT note_id, memo, study_date
FROM ddl_lab.ch11_answer_homework_notes
ORDER BY note_id;

-- [과제 05] 숙제 테이블 삭제
-- 결과 확인 | 삭제후가 NULL이면 테이블이 사라진 것입니다.
DROP TABLE ddl_lab.ch11_answer_homework_notes;
SELECT to_regclass('ddl_lab.ch11_answer_homework_notes') AS 삭제후;
