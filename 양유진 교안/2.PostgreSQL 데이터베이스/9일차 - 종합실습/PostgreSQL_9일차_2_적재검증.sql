-- PostgreSQL 9일차 | 2단계 적재 검증
-- 교안: PostgreSQL_9일차_데이터적재와종합실습.pptx
-- 검증마다 Ctrl+Enter로 실행하고 예상 실행 결과와 비교합니다. 다르면 교안의 "결과가 다를 때"를 봅니다.

-- -----------------------------------------------------------------------------

-- [검증 01] 테이블별 행 수

SELECT 'mfg.ai4i_raw' AS 테이블, COUNT(*) AS 행수 FROM mfg.ai4i_raw
UNION ALL
SELECT 'pdm.machines', COUNT(*) FROM pdm.machines
UNION ALL
SELECT 'pdm.failures', COUNT(*) FROM pdm.failures
UNION ALL
SELECT 'pdm.maint', COUNT(*) FROM pdm.maint
UNION ALL
SELECT 'pdm.errors', COUNT(*) FROM pdm.errors;

-- 예상 실행 결과 | 총 5행
-- 테이블 | 행수
-- mfg.ai4i_raw | 10000
-- pdm.machines | 100
-- pdm.failures | 761
-- pdm.maint | 3286
-- pdm.errors | 3919

-- -----------------------------------------------------------------------------

-- [검증 02] AI4I 숫자 열의 최솟값·최댓값 (열이 뒤바뀌지 않았는지)

SELECT 'air_temp_k' AS 열이름, MIN(air_temp_k) AS 최솟값, MAX(air_temp_k) AS 최댓값 FROM mfg.ai4i_raw
UNION ALL
SELECT 'process_temp_k', MIN(process_temp_k), MAX(process_temp_k) FROM mfg.ai4i_raw
UNION ALL
SELECT 'rotational_speed_rpm', MIN(rotational_speed_rpm), MAX(rotational_speed_rpm) FROM mfg.ai4i_raw
UNION ALL
SELECT 'torque_nm', MIN(torque_nm), MAX(torque_nm) FROM mfg.ai4i_raw
UNION ALL
SELECT 'tool_wear_min', MIN(tool_wear_min), MAX(tool_wear_min) FROM mfg.ai4i_raw;

-- 예상 실행 결과 | 총 5행
-- 열이름 | 최솟값 | 최댓값
-- air_temp_k | 295.3 | 304.5
-- process_temp_k | 305.7 | 313.8
-- rotational_speed_rpm | 1168 | 2886
-- torque_nm | 3.8 | 76.6
-- tool_wear_min | 0 | 253

-- -----------------------------------------------------------------------------

-- [검증 03] AI4I 첫 행과 마지막 행 (CSV 파일과 직접 비교)

SELECT *
FROM mfg.ai4i_raw
WHERE udi IN (1, 10000)
ORDER BY udi;

-- 예상 실행 결과 | 총 2행
-- udi | product_id | product_type | air_temp_k | process_temp_k | rotational_speed_rpm | torque_nm | tool_wear_min | machine_failure | twf | hdf | pwf | osf | rnf
-- 1 | M14860 | M | 298.1 | 308.6 | 1551 | 42.8 | 0 | 0 | 0 | 0 | 0 | 0 | 0
-- 10000 | M24859 | M | 299.0 | 308.7 | 1500 | 40.2 | 30 | 0 | 0 | 0 | 0 | 0 | 0

-- -----------------------------------------------------------------------------

-- [검증 04] AI4I 고장 열 합계

SELECT SUM(machine_failure) AS machine_failure,
       SUM(twf) AS twf,
       SUM(hdf) AS hdf,
       SUM(pwf) AS pwf,
       SUM(osf) AS osf,
       SUM(rnf) AS rnf
FROM mfg.ai4i_raw;

-- 예상 실행 결과 | 총 1행
-- machine_failure | twf | hdf | pwf | osf | rnf
-- 339 | 46 | 115 | 95 | 98 | 19

-- -----------------------------------------------------------------------------

-- [검증 05] AI4I 제품 등급별 행 수

SELECT product_type, COUNT(*) AS 행수
FROM mfg.ai4i_raw
GROUP BY product_type
ORDER BY product_type;

-- 예상 실행 결과 | 총 3행
-- product_type | 행수
-- H | 1003
-- L | 6000
-- M | 2997

-- -----------------------------------------------------------------------------

-- [검증 06] PdM 기록 기간

SELECT 'pdm.failures' AS 테이블, MIN(datetime) AS 처음, MAX(datetime) AS 마지막 FROM pdm.failures
UNION ALL
SELECT 'pdm.maint', MIN(datetime), MAX(datetime) FROM pdm.maint
UNION ALL
SELECT 'pdm.errors', MIN(datetime), MAX(datetime) FROM pdm.errors;

-- 예상 실행 결과 | 총 3행
-- 테이블 | 처음 | 마지막
-- pdm.failures | 2015-01-02 03:00:00 | 2015-12-31 06:00:00
-- pdm.maint | 2014-06-01 06:00:00 | 2016-01-01 06:00:00
-- pdm.errors | 2015-01-01 06:00:00 | 2016-01-01 05:00:00

-- -----------------------------------------------------------------------------

-- [검증 07] PdM 기계 번호 연결 (machines에 없는 기계 번호가 있는지)

SELECT 'pdm.failures' AS 테이블, COUNT(*) AS 짝없는행수
FROM pdm.failures f
WHERE NOT EXISTS (SELECT 1 FROM pdm.machines m WHERE m.machineid = f.machineid)
UNION ALL
SELECT 'pdm.maint', COUNT(*)
FROM pdm.maint t
WHERE NOT EXISTS (SELECT 1 FROM pdm.machines m WHERE m.machineid = t.machineid)
UNION ALL
SELECT 'pdm.errors', COUNT(*)
FROM pdm.errors e
WHERE NOT EXISTS (SELECT 1 FROM pdm.machines m WHERE m.machineid = e.machineid);

-- 예상 실행 결과 | 총 3행
-- 테이블 | 짝없는행수
-- pdm.failures | 0
-- pdm.maint | 0
-- pdm.errors | 0

-- -----------------------------------------------------------------------------

-- [검증 08] 코드표와 고장 유형 VIEW

SELECT 'mfg.product_type_code' AS 대상, COUNT(*) AS 행수 FROM mfg.product_type_code
UNION ALL
SELECT 'mfg.failure_mode_code', COUNT(*) FROM mfg.failure_mode_code
UNION ALL
SELECT 'mfg.v_ai4i_failure_mode', COUNT(*) FROM mfg.v_ai4i_failure_mode;

-- 예상 실행 결과 | 총 3행
-- 대상 | 행수
-- mfg.product_type_code | 3
-- mfg.failure_mode_code | 5
-- mfg.v_ai4i_failure_mode | 373

-- -----------------------------------------------------------------------------
