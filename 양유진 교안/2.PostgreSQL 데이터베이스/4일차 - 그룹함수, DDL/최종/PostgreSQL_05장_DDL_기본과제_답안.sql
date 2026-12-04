-- PostgreSQL 05장 | DDL | 기본과제 모범답안
-- 교안: PostgreSQL_05장_DDL.pptx
-- 01~05번을 기본과제로 진행합니다. 06번은 과제를 확인한 뒤 사용할 선택 정리 문항입니다.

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

-- DROP TABLE IF EXISTS ddl_lab.ch05_answer_homework_notes;

-- -----------------------------------------------------------------------------

-- [기본과제 01] 학습 메모 테이블 만들기
-- 교안 설명: 09쪽, 11쪽, 12쪽, 13쪽, 15쪽
-- ddl_lab.ch05_answer_homework_notes을 만드는 SQL을 작성하시오. note_id INTEGER는 기본키입니다.
-- employee_id INTEGER는 필수 입력이며 public.employees(employee_id)를 참조합니다. memo VARCHAR(50)는 필수 입력입니다.
-- note_status VARCHAR(10)은 필수 입력이며 기본값은 '작성중'입니다.

-- 모범답안
CREATE TABLE ddl_lab.ch05_answer_homework_notes (
    note_id INTEGER PRIMARY KEY,
    employee_id INTEGER NOT NULL REFERENCES public.employees(employee_id),
    memo VARCHAR(50) NOT NULL,
    note_status VARCHAR(10) NOT NULL DEFAULT '작성중'
);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch05_answer_homework_notes'
ORDER BY ordinal_position;

SELECT CASE contype
           WHEN 'p' THEN 'PRIMARY KEY'
           WHEN 'u' THEN 'UNIQUE'
           WHEN 'f' THEN 'FOREIGN KEY'
           WHEN 'c' THEN 'CHECK'
       END AS 제약종류
FROM pg_constraint
WHERE conrelid = 'ddl_lab.ch05_answer_homework_notes'::regclass
  AND contype IN ('p', 'u', 'f', 'c')
ORDER BY 제약종류;

-- 확인할 결과
-- 열 4개가 note_id, employee_id, memo, note_status 순서로 표시됩니다. memo는 길이 50, note_status는 길이 10입니다.
-- is_nullable은 네 열 모두 NO이며, 제약종류에는 FOREIGN KEY와 PRIMARY KEY가 나옵니다.

-- -----------------------------------------------------------------------------

-- [기본과제 02] 기본값을 적용해 학습 메모 1행 넣기
-- 교안 설명: 13쪽
-- note_id=1, employee_id=123, memo='SQL 공부'인 1행을 INSERT하는 SQL을 작성하시오. note_status는 생략하시오.

-- 모범답안
INSERT INTO ddl_lab.ch05_answer_homework_notes (note_id, employee_id, memo)
VALUES (1, 123, 'SQL 공부');

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT note_id, employee_id, memo, note_status
FROM ddl_lab.ch05_answer_homework_notes
ORDER BY note_id;

-- 확인할 결과
-- INSERT의 영향 받은 행 수는 1입니다. 확인 SELECT 결과는 (1, 123, SQL 공부, 작성중)입니다.

-- -----------------------------------------------------------------------------

-- [기본과제 03] 입력한 메모를 조회해 검증
-- 교안 설명: 07쪽, 13쪽
-- note_id=1인 행의 note_id, employee_id, memo, note_status를 조회하는 SQL을 작성하시오.

-- 모범답안
SELECT note_id, employee_id, memo, note_status
FROM ddl_lab.ch05_answer_homework_notes
WHERE note_id = 1;

-- 확인할 결과
-- 조회 결과가 정확히 1행이며 (1, 123, SQL 공부, 작성중)으로 표시됩니다.

-- -----------------------------------------------------------------------------

-- [기본과제 04] 학습 날짜 열 추가 후 기존 행 확인
-- 교안 설명: 17쪽
-- study_date DATE 열을 추가하는 SQL을 작성하시오. 새 열은 NULL을 허용합니다.

-- 모범답안
ALTER TABLE ddl_lab.ch05_answer_homework_notes ADD COLUMN study_date DATE;

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch05_answer_homework_notes'
ORDER BY ordinal_position;

SELECT note_id, memo, study_date
FROM ddl_lab.ch05_answer_homework_notes
ORDER BY note_id;

-- 확인할 결과
-- 첫 번째 조회의 마지막 열은 study_date이며 자료형은 date입니다. 두 번째 조회에서 기존 메모는 그대로 나오고 study_date는 NULL입니다.

-- -----------------------------------------------------------------------------

-- [기본과제 05] 메모의 제약조건 위반 찾기
-- 교안 설명: 11쪽, 13쪽, 15쪽
-- 새 메모에서 employee_id가 99999인 경우, memo가 NULL인 경우, 이미 있는 note_id=1을 다시 넣는 경우에 위반되는 제약조건을 각각 쓰시오.

-- 정답 확인
-- 순서대로 FOREIGN KEY, NOT NULL, PRIMARY KEY 위반입니다. 각 예시는 적어 둔 제약 하나를 위반한다고 가정합니다.

-- -----------------------------------------------------------------------------

-- [기본과제 06] 숙제 테이블의 정리 | 선택 정리
-- 교안 설명: 19쪽
-- 과제 확인을 마친 후 ddl_lab.ch05_answer_homework_notes을 포함한 테이블 구조를 제거하는 SQL을 작성하시오.

-- 모범답안
DROP TABLE ddl_lab.ch05_answer_homework_notes;

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT to_regclass('ddl_lab.ch05_answer_homework_notes') AS 숙제테이블_존재;

-- 확인할 결과
-- 확인 SELECT의 숙제테이블_존재가 NULL이면 테이블이 제거된 것입니다.
