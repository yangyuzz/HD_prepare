-- PostgreSQL 9일차 | 종합실습 | 2단계 적재 검증
-- 1단계(PostgreSQL_9일차_1_데이터적재.sql 실행 + CSV 가져오기)를 마친 hd에 연결하세요.
-- 모든 SQL은 조회(SELECT)만 합니다. 검증마다 Ctrl+Enter로 실행하고 "예상 실행 결과"와 비교하세요.
-- 검증 8개가 모두 맞으면 PostgreSQL_9일차_3_종합실습_AI4I.sql로 넘어갑니다.
-- 하나라도 다르면 검증 아래 "결과가 다를 때"를 보고 고친 뒤 다시 확인하세요.
--
-- [왜 검증하나요?]
-- CSV 가져오기는 오류 없이 끝나도 열이 뒤바뀌거나 일부 행만 들어가는 일이 생깁니다.
-- 분석을 시작하기 전에 "원본 CSV와 같은 데이터가 들어왔는지"를 숫자로 확인하는 습관이 중요합니다.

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

-- 결과가 다를 때
-- ① 0행인 테이블은 가져오기를 하지 않았거나 실패한 것입니다. 1단계 파일의 [CSV 가져오기 안내]를 다시 진행하세요.
-- ② 예상보다 적으면 가져오기가 중간에 멈춘 것입니다. 1단계 파일의 [다시 가져와야 할 때]로 비운 뒤 다시 가져오세요.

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

-- 결과가 다를 때
-- air_temp_k와 process_temp_k의 값이 서로 바뀌어 있다면 열 연결(mapping)을 잘못한 것입니다.
-- 테이블을 비우고(TRUNCATE) 가져오기 화면의 Target 열을 대응표대로 다시 고르세요.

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

-- 결과가 다를 때
-- 메모장으로 ai4i2020.csv를 열어 둘째 줄(udi 1)과 마지막 줄(udi 10000)을 결과 표와 한 칸씩 비교하세요.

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

-- 결과가 다를 때
-- 값이 0이거나 서로 바뀌어 있으면 고장 열의 연결을 잘못한 것입니다. 검증 02와 같은 방법으로 다시 가져오세요.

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

-- 결과가 다를 때
-- 날짜가 비어 있거나 1970년처럼 엉뚱하면 타임스탬프 형식 설정이 맞지 않은 것입니다.
-- 테이블을 비우고, 가져오기 설정의 타임스탬프 형식을 yyyy-MM-dd HH:mm:ss로 맞춰 다시 가져오세요.
-- maint는 2014년 6월부터 기록되어 있어 다른 두 테이블보다 시작이 빠른 것이 정상입니다.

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

-- 결과가 다를 때
-- 0이 아니면 machines 테이블이 덜 들어온 것입니다. 검증 01에서 pdm.machines가 100행인지 먼저 확인하세요.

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

-- 결과가 다를 때
-- 코드표가 0행이면 1단계 파일의 [4]를 다시 실행하세요. VIEW가 0행이면 mfg.ai4i_raw가 비어 있는 것입니다.
-- VIEW의 373행은 고장 공정 수(339)보다 많은 것이 정상입니다. 이유는 종합실습 03~05에서 확인합니다.

-- -----------------------------------------------------------------------------
