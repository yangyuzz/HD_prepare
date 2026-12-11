-- PostgreSQL 9일차 | 1단계 데이터 적재
-- 교안: PostgreSQL_9일차_데이터적재와종합실습.pptx
-- hd에 연결한 뒤 Alt+X로 파일 전체를 실행합니다. 이어서 교안을 보며 CSV를 가져옵니다.


-- -----------------------------------------------------------------------------
-- [1] 스키마 만들기

CREATE SCHEMA IF NOT EXISTS mfg;   -- AI4I
CREATE SCHEMA IF NOT EXISTS pdm;   -- PdM


-- -----------------------------------------------------------------------------
-- [2] AI4I 원본 테이블 (오른쪽 주석 = CSV 열 이름)

CREATE TABLE IF NOT EXISTS mfg.ai4i_raw (
    udi                  INTEGER      PRIMARY KEY,                                       -- UDI
    product_id           VARCHAR(10)  NOT NULL,                                          -- Product ID
    product_type         CHAR(1)      NOT NULL CHECK (product_type IN ('L', 'M', 'H')),  -- Type
    air_temp_k           NUMERIC(5,1) NOT NULL,                                          -- Air temperature [K]
    process_temp_k       NUMERIC(5,1) NOT NULL,                                          -- Process temperature [K]
    rotational_speed_rpm INTEGER      NOT NULL,                                          -- Rotational speed [rpm]
    torque_nm            NUMERIC(5,1) NOT NULL,                                          -- Torque [Nm]
    tool_wear_min        INTEGER      NOT NULL,                                          -- Tool wear [min]
    machine_failure      INTEGER      NOT NULL CHECK (machine_failure IN (0, 1)),        -- Machine failure
    twf                  INTEGER      NOT NULL CHECK (twf IN (0, 1)),                    -- TWF
    hdf                  INTEGER      NOT NULL CHECK (hdf IN (0, 1)),                    -- HDF
    pwf                  INTEGER      NOT NULL CHECK (pwf IN (0, 1)),                    -- PWF
    osf                  INTEGER      NOT NULL CHECK (osf IN (0, 1)),                    -- OSF
    rnf                  INTEGER      NOT NULL CHECK (rnf IN (0, 1))                     -- RNF
);


-- -----------------------------------------------------------------------------
-- [3] PdM 테이블 4개 (열 이름 = CSV 첫 줄)

CREATE TABLE IF NOT EXISTS pdm.machines (
    machineid INTEGER     PRIMARY KEY,
    model     VARCHAR(10) NOT NULL,
    age       INTEGER     NOT NULL
);

CREATE TABLE IF NOT EXISTS pdm.failures (
    datetime  TIMESTAMP   NOT NULL,
    machineid INTEGER     NOT NULL,
    failure   VARCHAR(10) NOT NULL,
    PRIMARY KEY (datetime, machineid, failure)
);

CREATE TABLE IF NOT EXISTS pdm.maint (
    datetime  TIMESTAMP   NOT NULL,
    machineid INTEGER     NOT NULL,
    comp      VARCHAR(10) NOT NULL,
    PRIMARY KEY (datetime, machineid, comp)
);

CREATE TABLE IF NOT EXISTS pdm.errors (
    datetime  TIMESTAMP   NOT NULL,
    machineid INTEGER     NOT NULL,
    errorid   VARCHAR(10) NOT NULL,
    PRIMARY KEY (datetime, machineid, errorid)
);


-- -----------------------------------------------------------------------------
-- [4] AI4I 코드표 2개
-- ON CONFLICT DO NOTHING : 이미 있는 코드는 넣지 않고 넘어갑니다.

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
-- [5] 고장 유형 VIEW : 1인 고장 유형 열만 골라 (udi, mode_code) 행으로 세로로 쌓습니다.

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
-- [다시 가져올 때] 필요한 줄 앞의 "-- "를 지우고 실행합니다. 데이터만 비우고 테이블은 남습니다.

-- TRUNCATE TABLE mfg.ai4i_raw;
-- TRUNCATE TABLE pdm.machines, pdm.failures, pdm.maint, pdm.errors;
