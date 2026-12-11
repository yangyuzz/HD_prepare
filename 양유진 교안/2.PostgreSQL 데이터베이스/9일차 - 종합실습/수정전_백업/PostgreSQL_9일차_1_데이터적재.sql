-- PostgreSQL 9일차 | 종합실습 | 1단계 데이터 적재
-- 데이터: 같은 폴더의 데이터 폴더에 있는 CSV 5개
--         ai4i2020.csv (종합실습), PdM_machines.csv · PdM_failures.csv · PdM_maint.csv · PdM_errors.csv (선택심화)
-- hd에 연결하세요. 지금까지 쓴 public 스키마의 직원 데이터는 건드리지 않습니다.
-- 제조 데이터는 새 스키마 두 곳에 나눠 담습니다.
--   mfg : AI4I 2020 예측 정비 데이터(공정 1건 = 1행)와 코드표
--   pdm : Microsoft Azure 예측 정비 데이터 중 기계·고장·정비·오류 기록 (센서 기록 telemetry는 쓰지 않습니다)
--
-- [오늘의 순서]
-- 1) 이 파일 전체를 실행합니다. (Alt+X = 스크립트 전체 실행) → 스키마·빈 테이블·코드표·VIEW가 만들어집니다.
-- 2) 파일 아래쪽 [CSV 가져오기 안내]를 보며 DBeaver로 CSV 5개를 테이블에 넣습니다.
-- 3) PostgreSQL_9일차_2_적재검증.sql을 실행해 행 수와 값을 확인합니다.
-- 4) 검증이 끝나면 PostgreSQL_9일차_3_종합실습_AI4I.sql을 풉니다.
-- CSV 가져오기가 계속 실패하면 2) 대신 PostgreSQL_9일차_1B_적재대체_INSERT.sql을 Alt+X로 실행하세요.
--
-- [다시 실행해도 괜찮나요?]
-- 이 파일은 여러 번 실행해도 오류가 나지 않게 IF NOT EXISTS, OR REPLACE를 썼습니다.
-- 이미 만든 테이블과 넣어 둔 데이터는 그대로 남습니다.
--
-- [AI4I 원본을 한 테이블로 두는 이유]
-- 파이썬·통계·머신러닝 수업에서도 ai4i2020.csv를 그대로 씁니다.
-- 그래서 mfg.ai4i_raw는 CSV와 똑같이 10,000행 14열로 두고 열 이름만 SQL에서 쓰기 쉽게 바꿨습니다.
-- 코드표와 VIEW는 원본 옆에 "더한" 것이라 원본 숫자는 어디에서 보든 같습니다.
-- 원본 열 이름과 SQL 열 이름의 대응은 데이터 폴더의 AI4I_열이름_대응표.csv에 있습니다.


-- -----------------------------------------------------------------------------
-- [1] 스키마 만들기

CREATE SCHEMA IF NOT EXISTS mfg;
CREATE SCHEMA IF NOT EXISTS pdm;


-- -----------------------------------------------------------------------------
-- [2] AI4I 원본 테이블 (CSV 1행 = 테이블 1행 = 공정 1건)
-- 0/1 열은 1이면 "해당함"입니다. 예) twf = 1 → 공구 마모 고장이 기록된 공정

CREATE TABLE IF NOT EXISTS mfg.ai4i_raw (
    udi                  INTEGER      PRIMARY KEY,  -- UDI : 공정 일련번호
    product_id           VARCHAR(10)  NOT NULL,     -- Product ID : 제품 번호
    product_type         CHAR(1)      NOT NULL CHECK (product_type IN ('L', 'M', 'H')),  -- Type : 제품 등급
    air_temp_k           NUMERIC(5,1) NOT NULL,     -- Air temperature [K] : 공기 온도(켈빈)
    process_temp_k       NUMERIC(5,1) NOT NULL,     -- Process temperature [K] : 공정 온도(켈빈)
    rotational_speed_rpm INTEGER      NOT NULL,     -- Rotational speed [rpm] : 회전 속도
    torque_nm            NUMERIC(5,1) NOT NULL,     -- Torque [Nm] : 토크
    tool_wear_min        INTEGER      NOT NULL,     -- Tool wear [min] : 공구 사용 시간(분)
    machine_failure      INTEGER      NOT NULL CHECK (machine_failure IN (0, 1)),  -- Machine failure : 고장 여부
    twf                  INTEGER      NOT NULL CHECK (twf IN (0, 1)),  -- 공구 마모 고장
    hdf                  INTEGER      NOT NULL CHECK (hdf IN (0, 1)),  -- 방열 고장
    pwf                  INTEGER      NOT NULL CHECK (pwf IN (0, 1)),  -- 동력 고장
    osf                  INTEGER      NOT NULL CHECK (osf IN (0, 1)),  -- 과부하 고장
    rnf                  INTEGER      NOT NULL CHECK (rnf IN (0, 1))   -- 무작위 고장
);


-- -----------------------------------------------------------------------------
-- [3] PdM 테이블 4개
-- 열 이름을 CSV 첫 줄과 같게 지어 DBeaver가 자동으로 연결합니다. (machineID → machineid처럼 대소문자만 다름)
-- 기본키는 같은 CSV를 두 번 가져오는 실수를 막아 줍니다. 두 번째 가져오기는 중복 오류로 멈춥니다.

CREATE TABLE IF NOT EXISTS pdm.machines (
    machineid INTEGER     PRIMARY KEY,  -- 기계 번호
    model     VARCHAR(10) NOT NULL,     -- 기계 모델 (model1~model4)
    age       INTEGER     NOT NULL      -- 사용 연수(년)
);

CREATE TABLE IF NOT EXISTS pdm.failures (
    datetime  TIMESTAMP   NOT NULL,     -- 고장 시각
    machineid INTEGER     NOT NULL,     -- 기계 번호
    failure   VARCHAR(10) NOT NULL,     -- 고장 난 부품 (comp1~comp4)
    PRIMARY KEY (datetime, machineid, failure)
);

CREATE TABLE IF NOT EXISTS pdm.maint (
    datetime  TIMESTAMP   NOT NULL,     -- 부품 교체 시각 (정기 교체 + 고장 후 교체)
    machineid INTEGER     NOT NULL,
    comp      VARCHAR(10) NOT NULL,     -- 교체한 부품 (comp1~comp4)
    PRIMARY KEY (datetime, machineid, comp)
);

CREATE TABLE IF NOT EXISTS pdm.errors (
    datetime  TIMESTAMP   NOT NULL,     -- 오류 발생 시각
    machineid INTEGER     NOT NULL,
    errorid   VARCHAR(10) NOT NULL,     -- 오류 종류 (error1~error5)
    PRIMARY KEY (datetime, machineid, errorid)
);


-- -----------------------------------------------------------------------------
-- [4] AI4I 코드표 2개 (원본에 한글 이름을 붙이기 위한 작은 표)
-- ON CONFLICT DO NOTHING : 같은 코드가 이미 있으면 넣지 않고 넘어갑니다. (다시 실행해도 중복되지 않음)

CREATE TABLE IF NOT EXISTS mfg.product_type_code (
    product_type CHAR(1)     PRIMARY KEY,
    type_name_ko VARCHAR(20) NOT NULL,
    type_name_en VARCHAR(20) NOT NULL
);

INSERT INTO mfg.product_type_code (product_type, type_name_ko, type_name_en) VALUES
    ('L', '저품질', 'Low'),
    ('M', '중품질', 'Medium'),
    ('H', '고품질', 'High')
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS mfg.failure_mode_code (
    mode_code    VARCHAR(3)  PRIMARY KEY,
    mode_name_ko VARCHAR(20) NOT NULL,
    mode_name_en VARCHAR(40) NOT NULL,
    sort_order   INTEGER     NOT NULL
);

INSERT INTO mfg.failure_mode_code (mode_code, mode_name_ko, mode_name_en, sort_order) VALUES
    ('TWF', '공구 마모 고장', 'Tool Wear Failure', 1),
    ('HDF', '방열 고장', 'Heat Dissipation Failure', 2),
    ('PWF', '동력 고장', 'Power Failure', 3),
    ('OSF', '과부하 고장', 'Overstrain Failure', 4),
    ('RNF', '무작위 고장', 'Random Failure', 5)
ON CONFLICT DO NOTHING;


-- -----------------------------------------------------------------------------
-- [5] 고장 유형 VIEW (공정 1건 : 고장 유형 여러 건)
-- 원본은 고장 유형이 twf~rnf 다섯 열에 0/1로 흩어져 있어 "유형별 건수"를 세기 불편합니다.
-- 1인 칸만 골라 (udi, mode_code) 한 행씩 세로로 쌓은 VIEW입니다.
-- 한 공정에 유형이 2개 이상 기록된 경우가 있어서 이 VIEW의 행 수는 고장 공정 수보다 많습니다. (종합실습 03~05에서 확인)

CREATE OR REPLACE VIEW mfg.v_ai4i_failure_mode AS
SELECT udi, 'TWF' AS mode_code FROM mfg.ai4i_raw WHERE twf = 1
UNION ALL
SELECT udi, 'HDF' FROM mfg.ai4i_raw WHERE hdf = 1
UNION ALL
SELECT udi, 'PWF' FROM mfg.ai4i_raw WHERE pwf = 1
UNION ALL
SELECT udi, 'OSF' FROM mfg.ai4i_raw WHERE osf = 1
UNION ALL
SELECT udi, 'RNF' FROM mfg.ai4i_raw WHERE rnf = 1;


-- -----------------------------------------------------------------------------
-- [CSV 가져오기 안내 | DBeaver 기준] 위 SQL을 모두 실행한 다음 진행하세요.
--
-- ① 왼쪽 Database Navigator에서 hd → 스키마(Schemas)를 새로고침(F5)합니다. mfg와 pdm이 보여야 합니다.
-- ② mfg → 테이블(Tables) → ai4i_raw를 오른쪽 클릭 → 데이터 가져오기(Import Data)를 누릅니다.
-- ③ 가져올 형식으로 CSV를 고르고, 데이터 폴더의 ai4i2020.csv를 선택합니다.
-- ④ 가져오기 설정(Importer settings)에서 아래 세 가지를 확인합니다.
--    - 인코딩(Encoding) : UTF-8
--    - 열 구분자(Column delimiter) : , (쉼표)
--    - 헤더(Header) : top (첫 줄이 열 이름)
-- ⑤ 열 연결(Tables mapping) 화면에서 ai4i_raw 줄을 펼쳐 14개 열이 모두 existing인지 확인합니다.
--    existing이 아닌 열은 오른쪽 Target 칸을 눌러 아래 대응표의 열 이름을 직접 고릅니다.
--    new로 남겨 두면 테이블에 엉뚱한 열이 새로 생기니 반드시 고쳐야 합니다.
--
--    CSV 열 이름                → 테이블 열 이름
--    UDI                        → udi
--    Product ID                 → product_id
--    Type                       → product_type
--    Air temperature [K]        → air_temp_k
--    Process temperature [K]    → process_temp_k
--    Rotational speed [rpm]     → rotational_speed_rpm
--    Torque [Nm]                → torque_nm
--    Tool wear [min]            → tool_wear_min
--    Machine failure            → machine_failure
--    TWF, HDF, PWF, OSF, RNF    → twf, hdf, pwf, osf, rnf
--
-- ⑥ 데이터 적재 설정(Data load settings)에서 테이블을 새로 만들거나 지우는 옵션은 체크하지 않습니다.
--    처음 가져올 때는 "적재 전 테이블 비우기(Truncate target table before load)"도 체크하지 않습니다.
-- ⑦ 진행(Proceed)을 눌러 끝까지 실행합니다.
-- ⑧ pdm 테이블 4개도 같은 방법으로 가져옵니다. 열 이름이 같아서 연결은 자동으로 됩니다.
--    machines ← PdM_machines.csv / failures ← PdM_failures.csv / maint ← PdM_maint.csv / errors ← PdM_errors.csv
--    날짜 열(datetime)이 오류로 멈추면 설정의 타임스탬프 형식(Timestamp format)을 yyyy-MM-dd HH:mm:ss로 맞춥니다.
-- ⑨ PostgreSQL_9일차_2_적재검증.sql로 넘어갑니다.


-- -----------------------------------------------------------------------------
-- [다시 가져와야 할 때] 가져오기가 중간에 멈췄거나 행 수가 틀릴 때만 사용합니다.
-- 아래 줄 앞의 "-- "를 지우고 실행하면 해당 테이블의 데이터만 비웁니다. (테이블·코드표·VIEW는 남습니다)
-- 비운 다음 [CSV 가져오기 안내]를 다시 진행하세요.

-- TRUNCATE TABLE mfg.ai4i_raw;
-- TRUNCATE TABLE pdm.machines, pdm.failures, pdm.maint, pdm.errors;
