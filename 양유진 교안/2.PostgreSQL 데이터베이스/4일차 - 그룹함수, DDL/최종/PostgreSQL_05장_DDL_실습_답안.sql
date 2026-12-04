-- PostgreSQL 05장 | DDL | 실습 모범답안
-- 교안: PostgreSQL_05장_DDL.pptx
-- 개념 확인 6문항과 직접 작성 1문항입니다. 04번에 나온 제공 SQL은 먼저 실행하세요.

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

-- DROP TABLE IF EXISTS ddl_lab.ch05_answer_review;

-- -----------------------------------------------------------------------------

-- [실습 01] 새 테이블의 정의를 만드는 SQL
-- 교안 설명: 06쪽, 09쪽
-- 테이블을 처음 생성할 때 사용할 DDL 명령어를 적으시오.

-- 정답 확인
-- CREATE TABLE입니다. 열 이름, 자료형과 필요한 제약조건을 지정합니다.

-- -----------------------------------------------------------------------------

-- [실습 02] 기본키와 고유 제약조건 비교
-- 교안 설명: 11쪽, 12쪽, 13쪽
-- PRIMARY KEY가 중복이나 NULL을 허용하는지, 여러 열을 한 기본키로 묶을 수 있는지 설명하시오.
-- UNIQUE(employee_id, course_name)에서 같은 직원이 서로 다른 과정에 등록할 수 있는지도 판단하시오.

-- 정답 확인
-- PRIMARY KEY는 중복과 NULL을 허용하지 않습니다. 테이블당 PK 제약조건은 하나이며 기본키에 여러 열을 지정할 수 있습니다.
-- 과정명이 다르면 직원·과정의 조합이 다르므로 UNIQUE(employee_id, course_name)를 위반하지 않습니다.

-- -----------------------------------------------------------------------------

-- [실습 03] 필수 열과 점수 범위 비교
-- 교안 설명: 11쪽, 14쪽
-- course_name을 필수로 입력하게 하는 규칙을 쓰시오. CHECK (score BETWEEN 0 AND 100)만 지정했을 때 120과 NULL이 각각 저장되는지 쓰시오.

-- 정답 확인
-- course_name에는 NOT NULL을 지정합니다. 120은 CHECK 위반으로 거부됩니다. NULL은 CHECK만 있으면 허용되며, 이를 막으려면 NOT NULL이 필요합니다.

-- -----------------------------------------------------------------------------

-- [실습 04] 기존 테이블에 메모 열 추가
-- 교안 설명: 17쪽
-- 아래 제공 SQL을 먼저 실행해 연습 테이블을 준비한 뒤, ddl_lab.ch05_answer_review에 memo VARCHAR(50) 열을 추가하는 SQL을 작성하시오.

-- 제공 SQL · 먼저 실행
CREATE TABLE IF NOT EXISTS ddl_lab.ch05_answer_review (
    review_id INTEGER PRIMARY KEY
);

-- 모범답안
ALTER TABLE ddl_lab.ch05_answer_review ADD COLUMN memo VARCHAR(50);

-- 확인 SELECT · 위 SQL 실행 뒤에 선택해 실행하세요.
SELECT column_name, data_type, is_nullable, character_maximum_length
FROM information_schema.columns
WHERE table_schema = 'ddl_lab'
  AND table_name = 'ch05_answer_review'
ORDER BY ordinal_position;

-- 확인할 결과
-- review_id와 memo가 순서대로 나옵니다. memo는 character varying, 길이 50, is_nullable은 YES입니다.

-- -----------------------------------------------------------------------------

-- [실습 05] 열 생략과 NULL 명시의 차이
-- 교안 설명: 13쪽
-- training_status에 NOT NULL DEFAULT '수강중'이 적용되어 있습니다. INSERT에서 이 열을 생략한 경우와 NULL을 넣은 경우의 결과를 각각 쓰시오.

-- 정답 확인
-- 생략하면 수강중이 저장됩니다. NULL을 명시하면 DEFAULT가 적용되지 않아 NOT NULL 제약조건 위반으로 거부됩니다.

-- -----------------------------------------------------------------------------

-- [실습 06] 존재하지 않는 직원 번호 참조
-- 교안 설명: 15쪽
-- 교육 기록의 employee_id에 외래키가 걸려 있습니다. public.employees에 없는 번호 99999를 입력하면 어떤 일이 일어나는지 설명하시오.

-- 정답 확인
-- 외래키 제약조건 위반입니다. 기존 employees에 존재하는 키만 저장할 수 있으므로 교육 기록은 등록되지 않습니다.

-- -----------------------------------------------------------------------------

-- [실습 07] 데이터 삭제와 구조 삭제 구분
-- 교안 설명: 08쪽, 19쪽
-- TRUNCATE와 DROP을 실행한 뒤 테이블의 구조와 행이 각각 어떻게 되는지 쓰시오.

-- 정답 확인
-- TRUNCATE는 모든 행을 비우고 테이블 구조를 유지합니다. DROP은 테이블 객체를 제거합니다.
