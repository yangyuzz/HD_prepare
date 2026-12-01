-- PostgreSQL 11장 DDL | 복습문제 학생용 정답 및 확인 | 5문항
-- 01~03과 05는 본인 설명을 주석과 대조하세요.
-- 04를 실행하려면 DBeaver에서 hd에 연결하고 준비 문장부터 실행하세요.
-- 정답 실행에는 ddl_lab.ch11_answer_review를 사용합니다.

DO $hd_only$
BEGIN
    IF current_database() <> 'hd' THEN
        RAISE EXCEPTION '실습 중단: 현재 연결된 DB는 % 입니다. hd에 연결하세요.', current_database();
    END IF;
END;
$hd_only$;

CREATE SCHEMA IF NOT EXISTS ddl_lab;

-- [복습 01] 새 테이블을 만드는 명령어
-- 정답 | CREATE TABLE.

-- [복습 02] 기본키의 중복 허용 여부
-- 정답 | 아니요. PRIMARY KEY는 중복과 NULL을 모두 허용하지 않습니다.

-- [복습 03] 과정명 필수 입력
-- 정답 | NOT NULL. 예를 들어 course_name VARCHAR(60) NOT NULL.

-- [복습 04] 기존 테이블에 메모 열 추가
-- 정답 | ALTER TABLE ... ADD COLUMN memo VARCHAR(50).
-- 결과 확인 | 결과에 review_id와 memo가 차례대로 나타나고, memo의 문자 길이는 50입니다.
-- BEGIN부터 ROLLBACK까지 함께 실행하면 정답 연습 테이블은 생성 이전 상태로 돌아갑니다.
BEGIN;

CREATE TABLE ddl_lab.ch11_answer_review (
    review_id INTEGER PRIMARY KEY
);

ALTER TABLE ddl_lab.ch11_answer_review
    ADD COLUMN memo VARCHAR(50);

SELECT column_name, data_type, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch11_answer_review'
ORDER BY ordinal_position;

ROLLBACK;

-- 내 테이블 기준으로 확인하려면 위 SELECT에서 table_name을
-- 'ch11_review'로 바꿔 SELECT만 실행하세요.

-- [복습 05] 행을 지워도 테이블 구조를 남기는 명령어
-- 정답 | TRUNCATE TABLE. 행을 모두 비웁니다. DROP TABLE은 구조까지 삭제합니다.
