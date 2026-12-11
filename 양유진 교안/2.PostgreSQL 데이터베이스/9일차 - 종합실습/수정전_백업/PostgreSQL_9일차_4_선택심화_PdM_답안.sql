-- PostgreSQL 9일차 | 종합실습 선택심화 | PdM 예측 정비 데이터 | 모범답안
-- 준비: PostgreSQL_9일차_2_적재검증.sql에서 pdm 테이블 4개의 행 수가 맞는지 먼저 확인하세요.
-- 사용 테이블: pdm.machines (기계 100대), pdm.failures (고장 761건), pdm.maint (부품 교체 3,286건), pdm.errors (오류 3,919건)
-- 네 테이블은 machineid로 연결됩니다. 테이블이 여러 개라 AI4I보다 조인 함정이 많습니다.
-- 모두 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 선택심화 6문항입니다. 종합실습(AI4I)을 끝낸 뒤 시간 여유가 있을 때 풀어 보세요.
--
-- [PdM 데이터 한 줄 소개]
-- Microsoft가 예측 정비 예제로 공개한 기계 100대의 1년 치 기록입니다.
-- 원본에는 시간별 센서 기록(PdM_telemetry.csv, 약 87만 행)도 있지만 SQL 실습에서는 쓰지 않습니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 값을 비교합니다.
-- 4) WITH 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [선택심화 01] 모델별 기계 수와 평균 사용 연수
-- 관련 내용: 4장 GROUP BY, 3장 ROUND
-- 문제: pdm.machines에서 모델별 기계 수와 평균 사용 연수(소수 첫째 자리)를 모델 순으로 조회하시오.
--       열 이름은 model, 기계수, 평균사용연수로 하시오.

-- 모범답안

SELECT model,
       COUNT(*) AS 기계수,
       ROUND(AVG(age), 1) AS 평균사용연수
FROM pdm.machines
GROUP BY model
ORDER BY model;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지, 열이 model | 기계수 | 평균사용연수 순서인지 확인하세요.
-- ② 기계수를 모두 더하면 100이고, model3이 35대로 가장 많으면 맞습니다.

-- 예상 실행 결과 | 총 4행
-- model | 기계수 | 평균사용연수
-- model1 | 16 | 12.3
-- model2 | 17 | 12.8
-- model3 | 35 | 12.0
-- model4 | 32 | 9.3

-- -----------------------------------------------------------------------------

-- [선택심화 02] 고장 기록이 한 번도 없는 기계
-- 관련 내용: 6장 LEFT JOIN, 7장 NOT EXISTS
-- 문제: pdm.machines에 pdm.failures를 LEFT JOIN하여 고장 기록이 하나도 없는 기계의 machineid, model, age를
--       machineid 순으로 조회하시오.

-- 모범답안

SELECT m.machineid, m.model, m.age
FROM pdm.machines m
LEFT JOIN pdm.failures f
  ON m.machineid = f.machineid
WHERE f.machineid IS NULL
ORDER BY m.machineid;

-- 다른 풀이
-- NOT EXISTS로 "고장 기록이 존재하지 않는 기계"를 찾는 방법입니다.

SELECT m.machineid, m.model, m.age
FROM pdm.machines m
WHERE NOT EXISTS (
    SELECT 1
    FROM pdm.failures f
    WHERE f.machineid = m.machineid
)
ORDER BY m.machineid;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 2행인지, 열이 machineid | model | age 순서인지 확인하세요.
-- ② 6번과 77번 기계가 나오면 맞습니다.

-- 예상 실행 결과 | 총 2행
-- machineid | model | age
-- 6 | model3 | 7
-- 77 | model4 | 12

-- 해설: 이 두 대는 INNER JOIN을 쓰면 결과에서 사라집니다. 다음 문제에서 이 차이가 평균을 어떻게 바꾸는지 확인합니다.

-- -----------------------------------------------------------------------------

-- [선택심화 03] 모델별 기계 1대당 평균 고장 횟수
-- 관련 내용: 8장 CTE, 6장 LEFT JOIN, 4장 COUNT(열)
-- 문제: 기계별 고장 횟수를 먼저 구한 뒤(고장이 없는 기계는 0회), 모델별 기계 수, 고장 건수,
--       기계 1대당 평균 고장 횟수(소수 둘째 자리)를 모델 순으로 조회하시오.
--       열 이름은 model, 기계수, 고장건수, 기계당평균고장으로 하시오.

-- 모범답안

WITH fc AS (
    SELECT m.machineid,
           m.model,
           COUNT(f.machineid) AS fail_cnt
    FROM pdm.machines m
    LEFT JOIN pdm.failures f
      ON m.machineid = f.machineid
    GROUP BY m.machineid, m.model
)
SELECT model,
       COUNT(*) AS 기계수,
       SUM(fail_cnt) AS 고장건수,
       ROUND(AVG(fail_cnt), 2) AS 기계당평균고장
FROM fc
GROUP BY model
ORDER BY model;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지, 열이 model | 기계수 | 고장건수 | 기계당평균고장 순서인지 확인하세요.
-- ② 기계수 합계가 100, 고장건수 합계가 761이면 맞습니다.
-- ③ LEFT JOIN 대신 JOIN을 쓰면 model3과 model4의 기계수가 34, 31로 줄고 평균이 6.50, 5.90으로 커집니다.
--    고장이 없는 기계(선택심화 02의 2대)가 분모에서 빠졌기 때문입니다.

-- 예상 실행 결과 | 총 4행
-- model | 기계수 | 고장건수 | 기계당평균고장
-- model1 | 16 | 189 | 11.81
-- model2 | 17 | 168 | 9.88
-- model3 | 35 | 221 | 6.31
-- model4 | 32 | 183 | 5.72

-- 해설: LEFT JOIN 뒤 COUNT(*)를 쓰면 고장이 없는 기계도 1회로 세어집니다. 짝이 없으면 NULL이 되는 COUNT(f.machineid)를 써야 0회가 됩니다.

-- -----------------------------------------------------------------------------

-- [선택심화 04] 고장과 같은 시각의 부품 교체 기록
-- 관련 내용: 7장 EXISTS, 4장 FILTER
-- 문제: 고장 기록(pdm.failures) 중에서, 같은 기계·같은 시각에 고장 난 부품을 교체한 기록(pdm.maint)이 있는 건수를 세시오.
--       (failures.failure와 maint.comp가 같은 부품) 전체 고장 건수와 함께 한 행으로 조회하고,
--       열 이름은 고장건수, 같은시각교체기록으로 하시오.

-- 모범답안

SELECT COUNT(*) AS 고장건수,
       COUNT(*) FILTER (
           WHERE EXISTS (
               SELECT 1
               FROM pdm.maint mt
               WHERE mt.machineid = f.machineid
                 AND mt.datetime = f.datetime
                 AND mt.comp = f.failure
           )
       ) AS 같은시각교체기록
FROM pdm.failures f;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 고장건수 | 같은시각교체기록 순서인지 확인하세요.
-- ② 761 | 743이면 맞습니다.

-- 예상 실행 결과 | 총 1행
-- 고장건수 | 같은시각교체기록
-- 761 | 743

-- 해설: 고장 761건 중 743건은 고장 직후 부품 교체가 maint에도 기록되어 있습니다.
--       그래서 maint 3,286건을 모두 "정기 정비"로 세면 고장 교체가 이중으로 섞입니다. 정비 횟수를 셀 때는 이런 기록을 구분해야 합니다.

-- -----------------------------------------------------------------------------

-- [선택심화 05] 평소 오류 빈도 (기계 1대·하루 평균)
-- 관련 내용: 4장 집계 함수, 3장 CAST·날짜 계산
-- 문제: pdm.errors 전체에서 오류 건수, 기계 수, 기록 기간 일수(마지막 날짜 - 처음 날짜),
--       기계 1대의 하루 평균 오류 수(소수 셋째 자리)를 한 행으로 조회하시오.
--       열 이름은 오류건수, 기계수, 기간일수, 기계당하루오류로 하시오.

-- 모범답안

SELECT COUNT(*) AS 오류건수,
       COUNT(DISTINCT machineid) AS 기계수,
       CAST(MAX(datetime) AS DATE) - CAST(MIN(datetime) AS DATE) AS 기간일수,
       ROUND(COUNT(*) * 1.0
             / COUNT(DISTINCT machineid)
             / (CAST(MAX(datetime) AS DATE) - CAST(MIN(datetime) AS DATE)), 3) AS 기계당하루오류
FROM pdm.errors;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 오류건수 | 기계수 | 기간일수 | 기계당하루오류 순서인지 확인하세요.
-- ② 기간일수가 365, 기계당하루오류가 0.107이면 맞습니다.
-- ③ 기계당하루오류가 0이면 정수끼리 나눠 소수점이 버려진 것입니다. 1.0을 곱해 소수 계산이 되게 하세요.

-- 예상 실행 결과 | 총 1행
-- 오류건수 | 기계수 | 기간일수 | 기계당하루오류
-- 3919 | 100 | 365 | 0.107

-- 해설: 평소에는 기계 한 대에서 열흘에 한 번꼴로 오류가 납니다. 이 값을 다음 문제의 "고장 직전" 오류 수와 비교합니다.

-- -----------------------------------------------------------------------------

-- [선택심화 06] 고장 직전 24시간의 오류 수
-- 관련 내용: 8장 CTE, 6장 LEFT JOIN, 3장 INTERVAL
-- 문제: 고장 1건마다 같은 기계에서 고장 시각 직전 24시간 안(고장 시각 - 24시간 이상, 고장 시각 미만)에 생긴 오류 수를 구한 뒤,
--       고장 부품별 고장 건수, 직전 24시간 오류 합계, 고장 1건당 평균 오류 수(소수 둘째 자리)를 부품 순으로 조회하시오.
--       열 이름은 고장부품, 고장건수, 직전24시간오류, 고장당평균오류로 하시오.

-- 모범답안

WITH fe AS (
    SELECT f.datetime,
           f.machineid,
           f.failure,
           COUNT(e.errorid) AS err_cnt
    FROM pdm.failures f
    LEFT JOIN pdm.errors e
      ON e.machineid = f.machineid
     AND e.datetime >= f.datetime - INTERVAL '24 hours'
     AND e.datetime < f.datetime
    GROUP BY f.datetime, f.machineid, f.failure
)
SELECT failure AS 고장부품,
       COUNT(*) AS 고장건수,
       SUM(err_cnt) AS 직전24시간오류,
       ROUND(AVG(err_cnt), 2) AS 고장당평균오류
FROM fe
GROUP BY failure
ORDER BY failure;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 4행인지, 열이 고장부품 | 고장건수 | 직전24시간오류 | 고장당평균오류 순서인지 확인하세요.
-- ② 고장건수 합계가 761이고, comp2의 고장당평균오류가 2.15이면 맞습니다.
-- ③ 고장건수 합계가 761보다 크면 오류 행 수만큼 고장이 반복된 것입니다. CTE에서 고장 1건 = 1행으로 먼저 줄였는지 확인하세요.

-- 예상 실행 결과 | 총 4행
-- 고장부품 | 고장건수 | 직전24시간오류 | 고장당평균오류
-- comp1 | 192 | 224 | 1.17
-- comp2 | 259 | 558 | 2.15
-- comp3 | 131 | 159 | 1.21
-- comp4 | 179 | 236 | 1.32

-- 해설: 고장 직전 하루의 오류는 고장 1건당 1.17~2.15건으로, 평소 기계 1대·하루 0.107건(선택심화 05)보다 10배 이상 많습니다.
--       오류가 고장의 예고 신호가 될 수 있다는 뜻이며, 머신러닝 수업의 "예측 정비" 아이디어로 이어집니다.
--       ON 절에 시간 조건을 넣은 조인은 값이 같은 행끼리 잇는 조인이 아니라 "범위 안의 행"을 잇는 조인입니다.

-- -----------------------------------------------------------------------------
