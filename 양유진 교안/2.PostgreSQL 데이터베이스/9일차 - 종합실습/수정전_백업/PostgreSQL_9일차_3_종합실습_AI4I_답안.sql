-- PostgreSQL 9일차 | 종합실습 | AI4I 2020 예측 정비 데이터 | 모범답안
-- 준비: PostgreSQL_9일차_1_데이터적재.sql → CSV 가져오기 → PostgreSQL_9일차_2_적재검증.sql까지 마친 hd에 연결하세요.
-- 사용 테이블: mfg.ai4i_raw (공정 10,000건, 1행 = 공정 1건)
--              코드표 mfg.product_type_code(제품 등급), mfg.failure_mode_code(고장 유형)
--              VIEW mfg.v_ai4i_failure_mode (공정 1건 : 고장 유형 여러 건)
-- 실습 10(분석용 VIEW 만들기)을 빼면 모두 조회(SELECT)만 하며 원본 데이터를 바꾸지 않습니다.
-- 고장률_pct = 고장 공정 수 ÷ 공정 수 × 100 (소수 둘째 자리 반올림)
-- SQL 작성 10문항과 해석 정리 1문항입니다. 문항의 "관련 내용"에 적힌 장을 다시 보면 도움이 됩니다.
-- 더 연습하고 싶다면 같은 폴더의 PostgreSQL_9일차_4_선택심화_PdM.sql을 이어서 풀어 보세요.
--
-- [AI4I 데이터 한 줄 소개]
-- 실제 산업 현장의 예측 정비 데이터를 흉내 내어 만든 합성(가상) 데이터입니다.
-- 그래서 결과는 "이 데이터 안에서 보이는 경향"으로 해석합니다.
-- 공정마다 온도·회전 속도·토크·공구 사용 시간과 고장 여부(machine_failure), 고장 유형 5가지(twf~rnf)가 0/1로 기록되어 있습니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 5 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 값을 비교합니다.
-- 4) 행 수가 다르면 JOIN 종류(INNER/LEFT) → ON 조건 → WHERE 조건 → GROUP BY 순서로 다시 확인합니다.
-- 5) WITH 문장이나 CREATE VIEW 문장 중간에 빈 줄을 넣지 마세요. DBeaver가 빈 줄을 문장의 끝으로 보고 일부만 실행할 수 있습니다.

-- -----------------------------------------------------------------------------

-- [실습 01] 데이터 한눈에 보기
-- 관련 내용: 4장 집계 함수(COUNT, SUM, AVG), 3장 ROUND
-- 문제: mfg.ai4i_raw에서 전체 공정 수, 고유 제품 번호 수, 고장 공정 수(machine_failure = 1인 공정 수),
--       고장률(%, 소수 둘째 자리)을 한 행으로 조회하는 SQL을 작성하시오.
--       열 이름은 전체공정수, 고유제품수, 고장공정수, 고장률_pct로 하시오.

-- 모범답안

SELECT COUNT(*) AS 전체공정수,
       COUNT(DISTINCT product_id) AS 고유제품수,
       SUM(machine_failure) AS 고장공정수,
       ROUND(AVG(machine_failure) * 100, 2) AS 고장률_pct
FROM mfg.ai4i_raw;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 전체공정수 | 고유제품수 | 고장공정수 | 고장률_pct 순서인지 확인하세요.
-- ② 고장공정수가 339, 고장률_pct가 3.39이면 맞습니다.
-- ③ machine_failure는 0과 1뿐이라 SUM은 고장 건수, AVG는 고장 비율이 됩니다.

-- 예상 실행 결과 | 총 1행
-- 전체공정수 | 고유제품수 | 고장공정수 | 고장률_pct
-- 10000 | 10000 | 339 | 3.39

-- 해설: 공정 100건 중 약 3건만 고장입니다. 이렇게 한쪽 값이 아주 적은 데이터를 "불균형 데이터"라고 하며,
--       머신러닝 수업에서 다시 다룹니다. 전체공정수와 고유제품수가 같으므로 제품 하나가 공정 한 번에 대응합니다.

-- -----------------------------------------------------------------------------

-- [실습 02] 제품 등급별 고장률
-- 관련 내용: 6장 JOIN, 4장 GROUP BY
-- 문제: mfg.ai4i_raw와 코드표 mfg.product_type_code를 product_type으로 연결하여
--       제품 등급 코드·등급 이름별 공정 수, 고장 공정 수, 고장률(%, 소수 둘째 자리)을 조회하시오.
--       고장률이 높은 순으로 정렬하고, 열 이름은 product_type, type_name_ko, 공정수, 고장공정수, 고장률_pct로 하시오.

-- 모범답안

SELECT c.product_type,
       c.type_name_ko,
       COUNT(*) AS 공정수,
       SUM(r.machine_failure) AS 고장공정수,
       ROUND(AVG(r.machine_failure) * 100, 2) AS 고장률_pct
FROM mfg.ai4i_raw r
JOIN mfg.product_type_code c
  ON r.product_type = c.product_type
GROUP BY c.product_type, c.type_name_ko
ORDER BY 고장률_pct DESC;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 3행인지, 열이 product_type | type_name_ko | 공정수 | 고장공정수 | 고장률_pct 순서인지 확인하세요.
-- ② 첫 행이 L | 저품질이고 고장률_pct가 3.92이면 맞습니다.
-- ③ 공정수를 모두 더하면 10000, 고장공정수를 모두 더하면 339입니다. 다르면 JOIN에서 빠진 행이 있는지 확인하세요.

-- 예상 실행 결과 | 총 3행
-- product_type | type_name_ko | 공정수 | 고장공정수 | 고장률_pct
-- L | 저품질 | 6000 | 235 | 3.92
-- M | 중품질 | 2997 | 83 | 2.77
-- H | 고품질 | 1003 | 21 | 2.09

-- 해설: 등급이 낮을수록 고장률이 조금씩 높습니다. 이 차이가 우연인지 아닌지는 통계 수업의 검정으로 확인합니다.

-- -----------------------------------------------------------------------------

-- [실습 03] 고장 유형별 기록 수
-- 관련 내용: 10장 VIEW, 6장 LEFT JOIN, 4장 GROUP BY
-- 문제: 코드표 mfg.failure_mode_code와 VIEW mfg.v_ai4i_failure_mode를 mode_code로 연결하여
--       고장 유형별 기록 수를 조회하시오. 코드표의 5개 유형이 모두 나오게 하고 sort_order 순으로 정렬하시오.
--       열 이름은 mode_code, mode_name_ko, 기록수로 하시오.

-- 모범답안

SELECT m.mode_code,
       m.mode_name_ko,
       COUNT(v.udi) AS 기록수
FROM mfg.failure_mode_code m
LEFT JOIN mfg.v_ai4i_failure_mode v
  ON m.mode_code = v.mode_code
GROUP BY m.mode_code, m.mode_name_ko, m.sort_order
ORDER BY m.sort_order;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 5행인지, 열이 mode_code | mode_name_ko | 기록수 순서인지 확인하세요.
-- ② 방열 고장(HDF)이 115건으로 가장 많고, 기록수를 모두 더하면 373이면 맞습니다.
-- ③ 실습 01의 고장공정수는 339인데 유형 기록 합계는 373입니다. 왜 다른지는 실습 04에서 확인합니다.

-- 예상 실행 결과 | 총 5행
-- mode_code | mode_name_ko | 기록수
-- TWF | 공구 마모 고장 | 46
-- HDF | 방열 고장 | 115
-- PWF | 동력 고장 | 95
-- OSF | 과부하 고장 | 98
-- RNF | 무작위 고장 | 19

-- 해설: 코드표를 왼쪽에 두고 LEFT JOIN하면 기록이 0건인 유형도 결과에 남습니다.
--       이때 COUNT(*)가 아니라 COUNT(v.udi)를 써야 기록이 없는 유형이 1이 아닌 0으로 나옵니다.

-- -----------------------------------------------------------------------------

-- [실습 04] 고장 여부와 고장 유형 개수 함께 세기
-- 관련 내용: 8장 CTE, 6장 LEFT JOIN, 4장 COALESCE
-- 문제: VIEW mfg.v_ai4i_failure_mode에서 공정(udi)별 고장 유형 개수를 구한 뒤 mfg.ai4i_raw에 LEFT JOIN하여,
--       고장 여부(machine_failure)와 유형 개수의 조합별 공정 수를 조회하시오.
--       유형 기록이 없는 공정의 유형 개수는 0으로 표시하고, 고장여부·유형수 순으로 정렬하시오.
--       열 이름은 고장여부, 유형수, 공정수로 하시오.

-- 모범답안

WITH mode_cnt AS (
    SELECT udi, COUNT(*) AS mode_count
    FROM mfg.v_ai4i_failure_mode
    GROUP BY udi
)
SELECT r.machine_failure AS 고장여부,
       COALESCE(mc.mode_count, 0) AS 유형수,
       COUNT(*) AS 공정수
FROM mfg.ai4i_raw r
LEFT JOIN mode_cnt mc
  ON r.udi = mc.udi
GROUP BY r.machine_failure, COALESCE(mc.mode_count, 0)
ORDER BY 고장여부, 유형수;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 6행인지, 열이 고장여부 | 유형수 | 공정수 순서인지 확인하세요.
-- ② 공정수를 모두 더하면 10000이고, 고장여부 1·유형수 2인 공정이 23건이면 맞습니다.
-- ③ 유형수가 NULL로 보이면 COALESCE를 SELECT와 GROUP BY 두 곳에 모두 썼는지 확인하세요.

-- 예상 실행 결과 | 총 6행
-- 고장여부 | 유형수 | 공정수
-- 0 | 0 | 9643
-- 0 | 1 | 18
-- 1 | 0 | 9
-- 1 | 1 | 306
-- 1 | 2 | 23
-- 1 | 3 | 1

-- 해설: 유형 기록 합계 373은 유형 1개 공정 324건(306 + 18) + 유형 2개 23건 × 2 + 유형 3개 1건 × 3 = 324 + 46 + 3입니다.
--       한 공정에 고장 유형이 여러 개 기록될 수 있어서 "유형 기록 수"와 "고장 공정 수"가 다릅니다.
--       또 고장인데 유형이 없는 9건, 고장이 아닌데 유형이 있는 18건이 보입니다. 실습 06·07에서 직접 찾아봅니다.

-- -----------------------------------------------------------------------------

-- [실습 05] LEFT JOIN 뒤 행 수가 늘어나는 함정
-- 관련 내용: 6장 LEFT JOIN, 4장 COUNT(DISTINCT)·FILTER
-- 문제: mfg.ai4i_raw에 VIEW mfg.v_ai4i_failure_mode를 udi로 LEFT JOIN한 결과에서
--       조인 후 행 수, 고유 공정 수, SUM(machine_failure)로 센 고장 수, 고유 공정(udi) 기준으로 센 고장 수를 한 행으로 조회하시오.
--       열 이름은 조인후행수, 고유공정수, 잘못센고장수, 바른고장수로 하시오.

-- 모범답안

SELECT COUNT(*) AS 조인후행수,
       COUNT(DISTINCT r.udi) AS 고유공정수,
       SUM(r.machine_failure) AS 잘못센고장수,
       COUNT(DISTINCT r.udi) FILTER (WHERE r.machine_failure = 1) AS 바른고장수
FROM mfg.ai4i_raw r
LEFT JOIN mfg.v_ai4i_failure_mode v
  ON r.udi = v.udi;

-- 다른 풀이
-- FILTER 대신 CASE를 쓰는 방법입니다. 조건에 맞지 않으면 NULL이 되고, COUNT는 NULL을 세지 않습니다.

SELECT COUNT(*) AS 조인후행수,
       COUNT(DISTINCT r.udi) AS 고유공정수,
       SUM(r.machine_failure) AS 잘못센고장수,
       COUNT(DISTINCT CASE WHEN r.machine_failure = 1 THEN r.udi END) AS 바른고장수
FROM mfg.ai4i_raw r
LEFT JOIN mfg.v_ai4i_failure_mode v
  ON r.udi = v.udi;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 조인후행수 | 고유공정수 | 잘못센고장수 | 바른고장수 순서인지 확인하세요.
-- ② 조인후행수가 10000보다 25 많은 10025이고, 바른고장수가 실습 01과 같은 339이면 맞습니다.

-- 예상 실행 결과 | 총 1행
-- 조인후행수 | 고유공정수 | 잘못센고장수 | 바른고장수
-- 10025 | 10000 | 364 | 339

-- 해설: 유형이 2개인 공정은 조인 후 2행, 3개인 공정은 3행이 되어 행이 25개 늘었습니다. (23건 × 1행 + 1건 × 2행)
--       늘어난 행에서도 machine_failure = 1이 반복되어 고장이 364건으로 부풀려졌습니다.
--       1:N으로 조인한 뒤에는 "1쪽" 기준(고유 udi)으로 세거나, 조인 전에 미리 집계해서 붙여야 합니다.

-- -----------------------------------------------------------------------------

-- [실습 06] 품질 점검 ① 고장인데 유형 기록이 없는 공정
-- 관련 내용: 7장 NOT EXISTS
-- 문제: machine_failure = 1인데 VIEW mfg.v_ai4i_failure_mode에 기록이 하나도 없는 공정을 NOT EXISTS로 찾으시오.
--       udi, product_id, product_type, tool_wear_min, machine_failure를 udi 순으로 조회하시오.

-- 모범답안

SELECT r.udi, r.product_id, r.product_type, r.tool_wear_min, r.machine_failure
FROM mfg.ai4i_raw r
WHERE r.machine_failure = 1
  AND NOT EXISTS (
      SELECT 1
      FROM mfg.v_ai4i_failure_mode v
      WHERE v.udi = r.udi
  )
ORDER BY r.udi;

-- 다른 풀이
-- LEFT JOIN 후 짝이 없는 행(v.udi IS NULL)만 남기는 방법입니다.

SELECT r.udi, r.product_id, r.product_type, r.tool_wear_min, r.machine_failure
FROM mfg.ai4i_raw r
LEFT JOIN mfg.v_ai4i_failure_mode v
  ON r.udi = v.udi
WHERE r.machine_failure = 1
  AND v.udi IS NULL
ORDER BY r.udi;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 9행인지, 열이 udi | product_id | product_type | tool_wear_min | machine_failure 순서인지 확인하세요.
-- ② 첫 행 udi가 1438, 마지막 행 udi가 9016이면 맞습니다.

-- 예상 실행 결과 | 총 9행
-- udi | product_id | product_type | tool_wear_min | machine_failure
-- 1438 | H30851 | H | 40 | 1
-- 2750 | M17609 | M | 179 | 1
-- 4045 | M18904 | M | 20 | 1
-- 4685 | M19544 | M | 101 | 1
-- 5537 | M20396 | M | 119 | 1
-- 5942 | L53121 | L | 78 | 1
-- 6479 | L53658 | L | 145 | 1
-- 8507 | L55686 | L | 163 | 1
-- 9016 | L56195 | L | 210 | 1

-- 해설: 고장은 났는데 원인 유형이 비어 있는 행입니다. 잘못된 행이라고 단정해 지우기보다 "확인 필요"로 표시해 두는 편이 안전합니다. (실습 10)

-- -----------------------------------------------------------------------------

-- [실습 07] 품질 점검 ② 유형 기록은 있는데 고장이 아닌 공정
-- 관련 내용: 6장 JOIN, 4장 GROUP BY, 7장 EXISTS
-- 문제: VIEW mfg.v_ai4i_failure_mode와 mfg.ai4i_raw를 udi로 연결하여, machine_failure = 0인데 고장 유형이 기록된 행을
--       고장 유형별로 세시오. 열 이름은 mode_code, 공정수로 하고 mode_code 순으로 정렬하시오.

-- 모범답안

SELECT v.mode_code,
       COUNT(*) AS 공정수
FROM mfg.v_ai4i_failure_mode v
JOIN mfg.ai4i_raw r
  ON v.udi = r.udi
WHERE r.machine_failure = 0
GROUP BY v.mode_code
ORDER BY v.mode_code;

-- 다른 풀이
-- 유형별로 나누지 않고 전체 건수만 EXISTS로 세는 방법입니다. 결과는 공정수 18 한 행입니다.

SELECT COUNT(*) AS 공정수
FROM mfg.ai4i_raw r
WHERE r.machine_failure = 0
  AND EXISTS (
      SELECT 1
      FROM mfg.v_ai4i_failure_mode v
      WHERE v.udi = r.udi
  );

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 mode_code | 공정수 순서인지 확인하세요.
-- ② RNF | 18이면 맞습니다. 다른 유형은 machine_failure = 0인 공정에 기록되지 않았다는 뜻입니다.

-- 예상 실행 결과 | 총 1행
-- mode_code | 공정수
-- RNF | 18

-- 해설: 18건 모두 무작위 고장(RNF)입니다. "고장"을 machine_failure로 볼지 유형 기록으로 볼지에 따라 고장 건수가 달라집니다.
--       분석 목적에 맞게 기준을 정하고 그 기준을 결과와 함께 적어야 합니다. 이 실습에서는 machine_failure를 고장의 기준으로 씁니다.

-- -----------------------------------------------------------------------------

-- [실습 08] 공구 사용 시간 구간별 고장률
-- 관련 내용: 3장 CASE, 4장 GROUP BY
-- 문제: tool_wear_min을 0~49분, 50~99분, 100~149분, 150~199분, 200분 이상의 5개 구간으로 나누어(CASE)
--       구간별 공정 수, 고장 공정 수, 고장률(%, 소수 둘째 자리)을 조회하시오. 구간은 사용 시간이 짧은 순으로 정렬하시오.
--       열 이름은 마모구간, 공정수, 고장공정수, 고장률_pct로 하시오.

-- 모범답안

SELECT CASE
           WHEN tool_wear_min < 50  THEN '0~49분'
           WHEN tool_wear_min < 100 THEN '50~99분'
           WHEN tool_wear_min < 150 THEN '100~149분'
           WHEN tool_wear_min < 200 THEN '150~199분'
           ELSE '200분 이상'
       END AS 마모구간,
       COUNT(*) AS 공정수,
       SUM(machine_failure) AS 고장공정수,
       ROUND(AVG(machine_failure) * 100, 2) AS 고장률_pct
FROM mfg.ai4i_raw
GROUP BY 마모구간
ORDER BY MIN(tool_wear_min);

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 5행인지, 열이 마모구간 | 공정수 | 고장공정수 | 고장률_pct 순서인지 확인하세요.
-- ② 마지막 행이 200분 이상 | 801 | 123 | 15.36이면 맞습니다.
-- ③ ORDER BY 마모구간으로 정렬하면 글자 순서라서 '100~149분'이 '50~99분'보다 먼저 나옵니다.
--    구간 안의 가장 작은 값 MIN(tool_wear_min)으로 정렬하면 숫자 순서가 됩니다.

-- 예상 실행 결과 | 총 5행
-- 마모구간 | 공정수 | 고장공정수 | 고장률_pct
-- 0~49분 | 2349 | 52 | 2.21
-- 50~99분 | 2271 | 51 | 2.25
-- 100~149분 | 2290 | 52 | 2.27
-- 150~199분 | 2289 | 61 | 2.66
-- 200분 이상 | 801 | 123 | 15.36

-- 해설: 0~199분 구간은 고장률이 2%대로 비슷하다가 200분 이상에서 15%대로 크게 뜁니다.
--       "공구를 200분 전에 바꾸면 고장이 줄 것이다"라는 가설을 세울 수 있습니다. 가설 검증은 통계 수업에서 합니다.

-- -----------------------------------------------------------------------------

-- [실습 09] 공구 교체 시점 찾기 (LAG)
-- 관련 내용: 11장 LAG, 8장 CTE
-- 문제: udi 순서를 공정 순서로 볼 때, 공구 사용 시간(tool_wear_min)이 직전 공정보다 줄어든 곳은 공구를 새것으로 바꾼 지점입니다.
--       LAG로 직전 공정의 tool_wear_min과 twf를 붙인 뒤, 교체 지점 수, 교체 직전 사용 시간의 평균(소수 첫째 자리)·최소·최대,
--       교체 직전 공정이 공구 마모 고장(twf = 1)이었던 횟수를 한 행으로 조회하시오.
--       열 이름은 교체횟수, 직전사용시간_평균, 직전사용시간_최소, 직전사용시간_최대, 직전공정_공구마모고장으로 하시오.

-- 모범답안

WITH w AS (
    SELECT udi,
           tool_wear_min,
           LAG(tool_wear_min) OVER (ORDER BY udi) AS prev_wear,
           LAG(twf) OVER (ORDER BY udi) AS prev_twf
    FROM mfg.ai4i_raw
)
SELECT COUNT(*) AS 교체횟수,
       ROUND(AVG(prev_wear), 1) AS 직전사용시간_평균,
       MIN(prev_wear) AS 직전사용시간_최소,
       MAX(prev_wear) AS 직전사용시간_최대,
       SUM(prev_twf) AS 직전공정_공구마모고장
FROM w
WHERE tool_wear_min < prev_wear;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지, 열이 교체횟수 | 직전사용시간_평균 | 직전사용시간_최소 | 직전사용시간_최대 | 직전공정_공구마모고장 순서인지 확인하세요.
-- ② 교체횟수가 119, 직전공정_공구마모고장이 46이면 맞습니다.
-- ③ 윈도우 함수 결과는 같은 SELECT의 WHERE에서 바로 쓸 수 없어서 WITH로 먼저 만든 뒤 바깥에서 거릅니다.
--    첫 공정(udi = 1)은 직전 공정이 없어 prev_wear가 NULL이고, NULL과의 비교는 참이 아니므로 자동으로 빠집니다.

-- 예상 실행 결과 | 총 1행
-- 교체횟수 | 직전사용시간_평균 | 직전사용시간_최소 | 직전사용시간_최대 | 직전공정_공구마모고장
-- 119 | 215.7 | 198 | 253 | 46

-- 해설: 공구는 198~253분 사이에 교체되었습니다. 공구 마모 고장(TWF) 46건은 모두 교체 직전 공정에서 일어났습니다. (실습 03의 TWF 46건과 같은 수)
--       나머지 73번은 고장이 나기 전에 바꾼 교체입니다. 다만 AI4I는 합성 데이터라 udi 순서를 실제 시간 순서라고 단정할 수는 없습니다.

-- -----------------------------------------------------------------------------

-- [실습 10] 파이썬 수업용 분석 VIEW 만들기
-- 관련 내용: 10장 VIEW, 7장 FROM 절 서브쿼리, 3장 CASE
-- 문제: 공정 1건이 1행인 분석용 VIEW mfg.v_ai4i_analysis를 만드시오.
--       원본 14개 열을 모두 담고, 제품 등급 이름(type_name_ko), 고장 유형 개수(failure_mode_count, 없으면 0),
--       품질 표시(quality_flag)를 더하시오. quality_flag는 아래 규칙으로 정하시오.
--         machine_failure = 1인데 유형 개수가 0        → '고장인데_유형없음'
--         machine_failure = 0인데 유형 개수가 1 이상   → '유형있는데_고장아님'
--         나머지                                        → '일치'
--       만든 뒤 VIEW의 행 수와 고유 udi 수를 조회하고, quality_flag별 공정 수를 많은 순으로 조회하시오.
--       같은 이름의 VIEW가 이미 있으면 새 정의로 바꾸도록 CREATE OR REPLACE VIEW를 쓰시오.

-- 모범답안

CREATE OR REPLACE VIEW mfg.v_ai4i_analysis AS
SELECT r.udi, r.product_id, r.product_type, c.type_name_ko,
       r.air_temp_k, r.process_temp_k, r.rotational_speed_rpm, r.torque_nm, r.tool_wear_min,
       r.machine_failure, r.twf, r.hdf, r.pwf, r.osf, r.rnf,
       COALESCE(mc.mode_count, 0) AS failure_mode_count,
       CASE
           WHEN r.machine_failure = 1 AND COALESCE(mc.mode_count, 0) = 0 THEN '고장인데_유형없음'
           WHEN r.machine_failure = 0 AND COALESCE(mc.mode_count, 0) > 0 THEN '유형있는데_고장아님'
           ELSE '일치'
       END AS quality_flag
FROM mfg.ai4i_raw r
JOIN mfg.product_type_code c
  ON r.product_type = c.product_type
LEFT JOIN (
    SELECT udi, COUNT(*) AS mode_count
    FROM mfg.v_ai4i_failure_mode
    GROUP BY udi
) mc
  ON r.udi = mc.udi;

SELECT COUNT(*) AS 행수,
       COUNT(DISTINCT udi) AS 고유공정수
FROM mfg.v_ai4i_analysis;

SELECT quality_flag,
       COUNT(*) AS 공정수
FROM mfg.v_ai4i_analysis
GROUP BY quality_flag
ORDER BY 공정수 DESC;

-- 결과 확인 방법
-- ① 1번 문장(CREATE VIEW) 후 오류 창이 없으면 성공입니다. 왼쪽 Navigator의 mfg → 뷰(Views)를 새로고침하면 v_ai4i_analysis가 보입니다.
-- ② 2번 문장 결과가 10000 | 10000이면 "공정 1건 = 1행"이 지켜진 것입니다. 10000보다 크면 1:N 조인으로 행이 늘어난 것입니다.
-- ③ 3번 문장 결과가 3행이고 일치 9973, 유형있는데_고장아님 18, 고장인데_유형없음 9이면 맞습니다.
-- ④ 열을 바꿔 다시 만들 때 "cannot change name of view column" 같은 오류가 나면
--    DROP VIEW IF EXISTS mfg.v_ai4i_analysis; 를 먼저 실행한 뒤 다시 만드세요.

-- 실행 결과 1 | CREATE VIEW 완료 (결과 표 없음)

-- 예상 실행 결과 2 | 총 1행
-- 행수 | 고유공정수
-- 10000 | 10000

-- 예상 실행 결과 3 | 총 3행
-- quality_flag | 공정수
-- 일치 | 9973
-- 유형있는데_고장아님 | 18
-- 고장인데_유형없음 | 9

-- 해설: 고장 유형 VIEW를 그대로 조인하지 않고, FROM 절 서브쿼리에서 udi별로 먼저 세어 "공정 1건 = 1행"을 지켰습니다. (실습 05의 함정 피하기)
--       품질 점검에서 찾은 27건은 지우지 않고 quality_flag로 표시만 했습니다. 파이썬 수업에서는 이 열로 포함·제외를 고를 수 있습니다.

-- -----------------------------------------------------------------------------

-- [마무리] 분석 VIEW를 CSV로 내보내기 (파이썬 수업 준비)
-- ① 왼쪽 Navigator에서 hd → 스키마 → mfg → 뷰(Views) → v_ai4i_analysis를 오른쪽 클릭 → 데이터 내보내기(Export Data)를 누릅니다.
-- ② 형식으로 CSV를 고릅니다.
-- ③ 출력 설정에서 인코딩은 UTF-8, 열 구분자는 , (쉼표), 첫 줄에 열 이름 넣기(Header)를 확인합니다.
-- ④ 저장 폴더와 파일 이름(예: ai4i_analysis.csv)을 정하고 진행(Proceed)을 누릅니다.
-- ⑤ 메모장으로 열어 첫 줄이 udi,product_id,...,quality_flag이고 전체가 10,001줄(열 이름 1줄 + 공정 10,000줄)인지 확인합니다.
-- 엑셀로 열 때 한글(type_name_ko, quality_flag)이 깨져 보일 수 있습니다. 파이썬으로 읽을 파일이므로 그대로 두어도 됩니다.

-- -----------------------------------------------------------------------------

-- [실습 11] 오늘 분석 정리 | 개념 확인
-- 관련 내용: 실습 02, 05, 07, 08, 10
-- 문제: (1) 제품 등급과 공구 사용 시간 중 고장과 더 관련이 커 보이는 것은 무엇인지 근거 숫자와 함께 쓰시오.
--       (2) 1:N으로 조인한 뒤 고장 공정 수를 셀 때 무엇을 기준으로 세어야 하는지 쓰시오.
--       (3) 품질 점검에서 찾은 27건을 지우지 않고 quality_flag로 표시만 한 이유를 쓰시오.

-- 모범답안

-- (1) 공구 사용 시간입니다. 제품 등급별 고장률은 2.09~3.92%로 차이가 2%p가 안 되지만,
--     공구 사용 시간 200분 이상 구간의 고장률은 15.36%로 다른 구간(2.21~2.66%)보다 5배 이상 높습니다.
-- (2) "1쪽"인 공정(udi) 하나를 한 번만 세야 합니다. COUNT(DISTINCT udi)로 세거나, N쪽을 조인 전에 udi별로 먼저 집계해서 붙입니다.
-- (3) 원본은 파이썬·통계·머신러닝 수업에서도 그대로 쓰기 때문에 지우거나 고치면 수업마다 숫자가 달라집니다.
--     표시만 해 두면 원본은 그대로 두고, 분석 목적에 따라 포함할지 뺄지를 고를 수 있습니다.

-- -----------------------------------------------------------------------------
