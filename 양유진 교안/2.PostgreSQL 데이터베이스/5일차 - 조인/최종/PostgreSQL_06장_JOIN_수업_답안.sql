-- PostgreSQL 06장 | SQL JOIN | 수업 모범답안
-- 교안: PostgreSQL_06장_JOIN.pptx
-- hd_sample_data.sql을 적재한 hd에 연결하세요.
-- SQL 한 문장씩 선택해 실행하고 열 이름·행 수·값을 비교하세요.
-- 결과 표의 NULL은 값이 없음을 뜻합니다. 불리언 값은 도구에서 t/f로 보일 수 있습니다.
-- 교안 쪽수 순서로 진행합니다. 핵심 실습 11개는 SELECT부터 직접 작성하세요.
-- 빈칸 예제 33개 중 함께 채우기 17개를 먼저 풉니다. 선택 참고 16개는 필요한 경우 활용하세요.
-- 교안 각 쪽 아래의 "수업 SQL에서 찾기" 번호를 Ctrl+F로 검색하면 해당 문항으로 이동합니다.
--
-- [실행과 결과 확인 방법 | DBeaver 기준]
-- 1) 커서를 SQL 문장 안에 두고 Ctrl+Enter를 누르면 그 문장만 실행됩니다.
-- 2) 결과 창 아래 상태 표시줄의 행 수(예: 67 row(s) fetched)를 "예상 실행 결과 | 총 N행"과 비교합니다.
-- 3) 결과 표의 열 이름·순서를 예상 결과 첫 줄과 비교하고, 처음 몇 행의 값을 비교합니다.
-- 4) 행 수가 다르면 JOIN 종류(INNER/LEFT) → ON 조건 → WHERE 조건 순서로 다시 확인합니다.

-- -----------------------------------------------------------------------------

-- 교안 05쪽 | JOIN이 필요한 이유
-- [예제 01] 직원 이름과 부서명 함께 보기 | 함께 채우기
-- 수업 진행: 교안 05쪽
-- 교안 설명: 5~6쪽
-- 문제: 직원 104·123·105번의 사번, 이름, 부서명을 한 결과에서 조회한다.

-- 빈칸 정답(위에서부터): JOIN

SELECT e.employee_id, e.first_name, d.department_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
WHERE e.employee_id IN (104, 123, 105)
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | first_name | department_name
-- 104 | 현우 | 개발팀
-- 105 | 지은 | 데이터분석팀
-- 123 | 시우 | 개발팀

-- 직원 이름은 employees, 부서명은 departments에 있으므로 두 테이블을 JOIN합니다.

-- -----------------------------------------------------------------------------

-- 교안 06쪽 | JOIN의 정의와 결과 집합
-- [예제 02] JOIN 결과 행 수 확인 | 함께 채우기
-- 수업 진행: 교안 06쪽
-- 교안 설명: 6쪽
-- 문제: employees(69행)와 departments(9행)를 부서 ID로 연결한 결과가 몇 행인지 센다.

-- 빈칸 정답(위에서부터): INNER JOIN

SELECT COUNT(*) AS 매칭결과행수
FROM public.employees e
INNER JOIN public.departments d ON e.department_id = d.department_id;

-- 예상 실행 결과 | 총 1행
-- 매칭결과행수
-- 67

-- 부서가 없는 직원 2명(167·168)은 짝이 없어 제외되므로 69가 아니라 67입니다.
-- JOIN은 조회할 때만 만들어지는 결과입니다. 원본 테이블의 행 수는 그대로입니다.

-- -----------------------------------------------------------------------------

-- 교안 07쪽 | PK와 FK로 연결하는 기준
-- [예제 03] 연결 기준 열(FK와 PK) 나란히 보기 | 선택 참고
-- 수업 진행: 교안 07쪽
-- 교안 설명: 7쪽
-- 문제: 직원 100·102·104번의 직원 쪽 부서 ID와 부서 쪽 부서 ID를 나란히 놓고 같은 값끼리 연결되는지 확인한다.

-- 빈칸 정답(위에서부터): d.department_id

SELECT e.employee_id,
       e.department_id AS 직원의부서번호,
       d.department_id AS 부서의부서번호,
       d.department_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
WHERE e.employee_id IN (100, 102, 104)
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | 직원의부서번호 | 부서의부서번호 | department_name
-- 100 | 10 | 10 | 경영지원팀
-- 102 | 20 | 20 | 인사팀
-- 104 | 40 | 40 | 개발팀

-- employees.department_id(FK)와 departments.department_id(PK)는 같은 대상을 가리키는 열입니다.

-- -----------------------------------------------------------------------------

-- 교안 08쪽 | hd 인사 데이터의 연결 관계
-- [예제 04] 부서와 지역 연결 (N:1) | 선택 참고
-- 수업 진행: 교안 08쪽
-- 교안 설명: 8쪽
-- 문제: 부서마다 위치한 도시를 함께 조회한다. departments와 locations를 location_id로 연결한다.

-- 빈칸 정답(위에서부터): location_id

SELECT d.department_id, d.department_name, l.city
FROM public.departments d
JOIN public.locations l ON d.location_id = l.location_id
ORDER BY d.department_id;

-- 예상 실행 결과 | 총 9행
-- department_id | department_name | city
-- 10 | 경영지원팀 | 서울
-- 20 | 인사팀 | 서울
-- 30 | 재무팀 | 서울
-- 40 | 개발팀 | 판교
-- 50 | 데이터분석팀 | 판교
-- 60 | 영업팀 | 서울
-- 70 | 마케팅팀 | 서울
-- 80 | 고객지원팀 | 부산
-- 90 | 신사업기획팀 | 대전

-- 여러 부서가 한 지역에 있을 수 있으므로 departments : locations = N : 1 입니다.

-- -----------------------------------------------------------------------------

-- 교안 09쪽 | JOIN 기본 문법과 처리 순서
-- [핵심 실습 01] JOIN 기본 문법: 직원과 부서명
-- 수업 진행: 교안 09쪽
-- 교안 설명: 9~10쪽
-- 문제: employees와 departments를 부서 ID로 연결해 사번, 이름, 부서명을 조회하는 SQL을 작성하시오.
-- 사번 오름차순으로 정렬하고 처음 10행만 조회하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, d.department_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 10;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 10행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_name 순서인지 확인하세요.
-- ③ 10행 모두 부서명이 채워져 있어야 합니다. (INNER JOIN이므로 NULL 없음)

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | department_name
-- 100 | 민수 | 경영지원팀
-- 101 | 서연 | 경영지원팀
-- 102 | 지훈 | 인사팀
-- 103 | 수빈 | 재무팀
-- 104 | 현우 | 개발팀
-- 105 | 지은 | 데이터분석팀
-- 106 | 도윤 | 영업팀
-- 107 | 하린 | 마케팅팀
-- 108 | 준호 | 고객지원팀
-- 109 | 예린 | 경영지원팀

-- 다른 풀이: 연결 열 이름이 같으므로 USING으로도 쓸 수 있습니다. (교안 48쪽)
-- SELECT e.employee_id, e.first_name, d.department_name
-- FROM public.employees e JOIN public.departments d USING (department_id)
-- ORDER BY e.employee_id LIMIT 10;

-- -----------------------------------------------------------------------------

-- 교안 10쪽 | 테이블 별칭(Alias) 사용하기
-- [예제 05] 테이블 별칭으로 짧게 쓰기 | 함께 채우기
-- 수업 진행: 교안 10쪽
-- 교안 설명: 10쪽
-- 문제: employees는 e, departments는 d라는 별칭을 붙여 이름과 부서명을 사번순으로 5행 조회한다.

-- 빈칸 정답(위에서부터): e / d

SELECT e.first_name, d.department_name
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- first_name | department_name
-- 민수 | 경영지원팀
-- 서연 | 경영지원팀
-- 지훈 | 인사팀
-- 수빈 | 재무팀
-- 현우 | 개발팀

-- 별칭을 붙이면 e.department_id처럼 어느 테이블의 열인지 짧고 분명하게 쓸 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 13쪽 | INNER JOIN: 양쪽에 매칭되는 행만
-- [핵심 실습 02] INNER JOIN: 부서가 있는 직원만
-- 수업 진행: 교안 13쪽
-- 교안 설명: 12~13쪽
-- 문제: INNER JOIN으로 부서가 배정된 직원의 사번, 이름, 부서명을 조회하는 SQL을 작성하시오.
-- 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, d.department_name
FROM public.employees e
INNER JOIN public.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 67행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_name 순서인지 확인하세요.
-- ③ 마지막 행이 166번이어야 합니다. 부서가 없는 167·168번은 결과에 없습니다.

-- 예상 실행 결과 | 총 67행 (처음 6행 표시)
-- employee_id | first_name | department_name
-- 100 | 민수 | 경영지원팀
-- 101 | 서연 | 경영지원팀
-- 102 | 지훈 | 인사팀
-- 103 | 수빈 | 재무팀
-- 104 | 현우 | 개발팀
-- 105 | 지은 | 데이터분석팀

-- 다른 풀이: INNER를 생략한 JOIN도 같은 결과입니다. (교안 14쪽)

-- -----------------------------------------------------------------------------

-- 교안 14쪽 | JOIN = INNER JOIN
-- [예제 06] JOIN = INNER JOIN: 직원과 직무 | 함께 채우기
-- 수업 진행: 교안 14쪽
-- 교안 설명: 14쪽
-- 문제: INNER를 생략한 JOIN으로 직원 이름과 직무명(job_title)을 사번순으로 6행 조회한다.

-- 빈칸 정답(위에서부터): JOIN

SELECT e.employee_id, e.first_name, j.job_title
FROM public.employees e
JOIN public.jobs j ON e.job_id = j.job_id
ORDER BY e.employee_id
LIMIT 6;

-- 예상 실행 결과 | 총 6행
-- employee_id | first_name | job_title
-- 100 | 민수 | 대표이사
-- 101 | 서연 | 팀장
-- 102 | 지훈 | 팀장
-- 103 | 수빈 | 팀장
-- 104 | 현우 | 팀장
-- 105 | 지은 | 팀장

-- 모든 직원이 직무를 가지므로 LIMIT 없이 실행하면 69행이 모두 나옵니다.

-- -----------------------------------------------------------------------------

-- [예제 07] 프로젝트에 참여 중인 기록만 | 선택 참고
-- 수업 진행: 교안 14쪽
-- 교안 설명: 14쪽
-- 문제: employees와 employee_projects를 JOIN하면 몇 행이 되는지 센다.

-- 빈칸 정답(위에서부터): ep.employee_id

SELECT COUNT(*) AS 참여기록수
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id;

-- 예상 실행 결과 | 총 1행
-- 참여기록수
-- 102

-- 결과 102는 직원 수가 아니라 참여 기록 수입니다. 한 직원이 여러 프로젝트에 참여하기 때문입니다. (교안 29쪽)

-- -----------------------------------------------------------------------------

-- 교안 15쪽 | LEFT JOIN: 왼쪽 테이블 모두 유지
-- [핵심 실습 03] LEFT JOIN: 직원 전체 유지
-- 수업 진행: 교안 15쪽
-- 교안 설명: 12, 15쪽
-- 문제: LEFT JOIN으로 모든 직원의 사번, 이름, 부서명을 조회하는 SQL을 작성하시오.
-- 부서가 없는 직원도 결과에 포함하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, d.department_name
FROM public.employees e
LEFT JOIN public.departments d ON e.department_id = d.department_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_name 순서인지 확인하세요.
-- ③ 결과 마지막 두 행(167 소율, 168 보라)의 department_name이 NULL이면 맞습니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | department_name
-- 100 | 민수 | 경영지원팀
-- 101 | 서연 | 경영지원팀
-- 102 | 지훈 | 인사팀
-- 103 | 수빈 | 재무팀
-- 104 | 현우 | 개발팀
-- 105 | 지은 | 데이터분석팀

-- 다른 풀이: 테이블 순서를 바꾼 RIGHT JOIN도 같은 결과입니다. (교안 18쪽)
-- FROM public.departments d RIGHT JOIN public.employees e ON e.department_id = d.department_id

-- -----------------------------------------------------------------------------

-- 교안 16쪽 | LEFT JOIN + IS NULL: 누락 데이터 찾기
-- [핵심 실습 04] LEFT JOIN + IS NULL: 직원이 없는 부서
-- 수업 진행: 교안 16쪽
-- 교안 설명: 16~17쪽
-- 문제: departments를 기준으로 LEFT JOIN해 직원이 한 명도 없는 부서의 부서번호와 부서명을 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT d.department_id, d.department_name
FROM public.departments d
LEFT JOIN public.employees e ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지 확인하세요.
-- ② 결과 표의 열이 department_id | department_name 순서인지 확인하세요.
-- ③ 90번 신사업기획팀 1행만 나오면 맞습니다.
-- ④ WHERE 조건을 빼고 실행하면 68행이 나옵니다. 그중 e 쪽이 NULL인 행이 90번입니다.

-- 예상 실행 결과 | 총 1행
-- department_id | department_name
-- 90 | 신사업기획팀

-- 다른 풀이 1: 집합 연산 EXCEPT (교안 42쪽)
-- SELECT department_id FROM public.departments
-- EXCEPT
-- SELECT department_id FROM public.employees WHERE department_id IS NOT NULL;
-- 다른 풀이 2: NOT EXISTS (서브쿼리 장에서 다룸)
-- SELECT d.department_id, d.department_name FROM public.departments d
-- WHERE NOT EXISTS (SELECT 1 FROM public.employees e WHERE e.department_id = d.department_id);

-- -----------------------------------------------------------------------------

-- [예제 08] 부서가 배정되지 않은 직원 | 함께 채우기
-- 수업 진행: 교안 16쪽
-- 교안 설명: 16쪽
-- 문제: employees를 기준으로 LEFT JOIN해 부서가 배정되지 않은 직원을 찾는다.

-- 빈칸 정답(위에서부터): IS NULL

SELECT e.employee_id, e.first_name
FROM public.employees e
LEFT JOIN public.departments d ON e.department_id = d.department_id
WHERE d.department_id IS NULL
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 2행
-- employee_id | first_name
-- 167 | 소율
-- 168 | 보라

-- = NULL로 쓰면 결과가 0행입니다. NULL 비교는 반드시 IS NULL을 씁니다.

-- -----------------------------------------------------------------------------

-- 교안 17쪽 | LEFT JOIN + IS NULL의 3단계 원리
-- [예제 09] 부서별 직원 수: 직원 없는 부서는 0 | 선택 참고
-- 수업 진행: 교안 17쪽
-- 교안 설명: 17 (4장 GROUP BY 복습)쪽
-- 문제: 모든 부서의 직원 수를 구한다. 직원이 없는 부서는 0으로 나와야 한다.

-- 빈칸 정답(위에서부터): e.employee_id

SELECT d.department_id, d.department_name,
       COUNT(e.employee_id) AS 직원수
FROM public.departments d
LEFT JOIN public.employees e ON d.department_id = e.department_id
GROUP BY d.department_id, d.department_name
ORDER BY d.department_id;

-- 예상 실행 결과 | 총 9행
-- department_id | department_name | 직원수
-- 10 | 경영지원팀 | 6
-- 20 | 인사팀 | 6
-- 30 | 재무팀 | 6
-- 40 | 개발팀 | 16
-- 50 | 데이터분석팀 | 11
-- 60 | 영업팀 | 9
-- 70 | 마케팅팀 | 7
-- 80 | 고객지원팀 | 6
-- 90 | 신사업기획팀 | 0

-- COUNT(*)로 쓰면 90번 부서도 1로 셉니다. LEFT JOIN으로 붙은 NULL 행도 한 행이기 때문입니다.
-- COUNT(e.employee_id)는 NULL을 세지 않으므로 직원이 없는 부서가 0이 됩니다. (4장 7~9쪽)

-- -----------------------------------------------------------------------------

-- 교안 18쪽 | RIGHT JOIN: 오른쪽을 모두 유지
-- [예제 10] RIGHT JOIN: 부서 전체 유지 | 선택 참고
-- 수업 진행: 교안 18쪽
-- 교안 설명: 18쪽
-- 문제: employees를 왼쪽에 두고 RIGHT JOIN으로 부서 전체를 유지했을 때의 행 수를 센다.

-- 빈칸 정답(위에서부터): RIGHT

SELECT COUNT(*) AS 결과행수
FROM public.employees e
RIGHT JOIN public.departments d ON e.department_id = d.department_id;

-- 예상 실행 결과 | 총 1행
-- 결과행수
-- 68

-- 매칭된 67행 + 직원이 없는 90번 부서 1행 = 68행
-- 같은 결과를 LEFT JOIN으로 쓰면: FROM public.departments d LEFT JOIN public.employees e ON ... (기준 테이블을 왼쪽에 두는 편이 읽기 쉽습니다)

-- -----------------------------------------------------------------------------

-- 교안 19쪽 | FULL OUTER JOIN: 양쪽 모두 유지
-- [예제 11] FULL OUTER JOIN 결과 분류 | 함께 채우기
-- 수업 진행: 교안 19쪽
-- 교안 설명: 19 (4장 FILTER 복습)쪽
-- 문제: FULL OUTER JOIN 결과를 전체, 매칭, 직원만 있음, 부서만 있음으로 나눠 센다.

-- 빈칸 정답(위에서부터): FULL OUTER JOIN

SELECT COUNT(*) AS 전체결과,
       COUNT(*) FILTER (WHERE e.employee_id IS NOT NULL AND d.department_id IS NOT NULL) AS 매칭,
       COUNT(*) FILTER (WHERE d.department_id IS NULL) AS 직원만있음,
       COUNT(*) FILTER (WHERE e.employee_id IS NULL) AS 부서만있음
FROM public.employees e
FULL OUTER JOIN public.departments d ON e.department_id = d.department_id;

-- 예상 실행 결과 | 총 1행
-- 전체결과 | 매칭 | 직원만있음 | 부서만있음
-- 70 | 67 | 2 | 1

-- 70 = 67 + 2 + 1. 양쪽 테이블의 누락 상황을 한 번에 확인할 수 있습니다.

-- -----------------------------------------------------------------------------

-- 교안 20쪽 | CROSS JOIN: 모든 조합 만들기 (사용 빈도 낮음)
-- [예제 12] CROSS JOIN: 모든 조합의 수 | 선택 참고
-- 수업 진행: 교안 20쪽
-- 교안 설명: 20쪽
-- 문제: 직원 69명과 부서 9개의 모든 조합 수를 센다.

-- 빈칸 정답(위에서부터): CROSS JOIN

SELECT COUNT(*) AS 조합수
FROM public.employees e
CROSS JOIN public.departments d;

-- 예상 실행 결과 | 총 1행
-- 조합수
-- 621

-- 69 × 9 = 621. ON 조건이 없습니다. 일반 조회에서는 거의 쓰지 않습니다.

-- -----------------------------------------------------------------------------

-- 교안 23쪽 | SELF JOIN: 테이블을 자기 자신과 연결
-- [핵심 실습 05] SELF JOIN: 직원과 상사 이름
-- 수업 진행: 교안 23쪽
-- 교안 설명: 23~24쪽
-- 문제: employees를 직원(e)과 상사(m) 두 역할로 연결해 사번, 직원 이름, 상사 이름을 조회하는 SQL을 작성하시오.
-- 상사가 없는 직원도 포함하고 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id,
       e.first_name AS 직원,
       m.first_name AS 상사
FROM public.employees e
LEFT JOIN public.employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | 직원 | 상사 순서인지 확인하세요.
-- ③ 첫 행 100번 민수의 상사가 NULL이면 맞습니다. (대표이사라 상사가 없음)
-- ④ INNER JOIN으로 쓰면 68행이 나옵니다. 100번이 빠지기 때문입니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | 직원 | 상사
-- 100 | 민수 | NULL
-- 101 | 서연 | 민수
-- 102 | 지훈 | 민수
-- 103 | 수빈 | 민수
-- 104 | 현우 | 민수
-- 105 | 지은 | 민수

-- -----------------------------------------------------------------------------

-- 교안 24쪽 | SELF JOIN — 같은 테이블로 직원과 상사 연결
-- [예제 13] 상사가 있는 직원 수 (INNER SELF JOIN) | 함께 채우기
-- 수업 진행: 교안 24쪽
-- 교안 설명: 24쪽
-- 문제: 상사가 있는 직원만 남기는 SELF JOIN의 결과 행 수를 센다.

-- 빈칸 정답(위에서부터): m.employee_id

SELECT COUNT(*) AS 상사있는직원수
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id;

-- 예상 실행 결과 | 총 1행
-- 상사있는직원수
-- 68

-- 조건 방향이 중요합니다. 직원의 상사 ID(e.manager_id) = 상사의 직원 ID(m.employee_id)

-- -----------------------------------------------------------------------------

-- [예제 14] 상사별 부하 직원 수 | 선택 참고
-- 수업 진행: 교안 24쪽
-- 교안 설명: 24 (4장 GROUP BY 복습)쪽
-- 문제: SELF JOIN과 GROUP BY로 상사마다 직속 부하 직원 수를 구한다.

-- 빈칸 정답(위에서부터): ORDER BY

SELECT m.employee_id AS 상사사번, m.first_name AS 상사,
       COUNT(*) AS 부하직원수
FROM public.employees e
JOIN public.employees m ON e.manager_id = m.employee_id
GROUP BY m.employee_id, m.first_name
ORDER BY 부하직원수 DESC, 상사사번;

-- 예상 실행 결과 | 총 9행
-- 상사사번 | 상사 | 부하직원수
-- 104 | 현우 | 16
-- 105 | 지은 | 10
-- 100 | 민수 | 8
-- 106 | 도윤 | 8
-- 102 | 지훈 | 6
-- 107 | 하린 | 6
-- 103 | 수빈 | 5
-- 108 | 준호 | 5
-- 101 | 서연 | 4

-- 부하 직원 수를 모두 더하면 68입니다. 상사가 있는 직원 수와 같습니다.

-- -----------------------------------------------------------------------------

-- 교안 25쪽 | 여러 테이블 JOIN의 관계 구조
-- [예제 15] 연결 테이블 employee_projects 살펴보기 | 선택 참고
-- 수업 진행: 교안 25쪽
-- 교안 설명: 25쪽
-- 문제: 직원 104번의 프로젝트 참여 기록을 연결 테이블에서 바로 조회한다.

-- 빈칸 정답(위에서부터): public.employee_projects

SELECT employee_id, project_id, project_role, allocation_pct
FROM public.employee_projects
WHERE employee_id = 104
ORDER BY project_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | project_id | project_role | allocation_pct
-- 104 | 1 | PM | 40
-- 104 | 4 | PM | 30
-- 104 | 10 | PM | 100

-- 한 행 = 한 직원의 한 프로젝트 참여 기록입니다. 기본키는 (employee_id, project_id)입니다.

-- -----------------------------------------------------------------------------

-- 교안 26쪽 | 4개 테이블 JOIN: 직원별 프로젝트 정보
-- [핵심 실습 06] 4개 테이블 JOIN: 직원별 프로젝트 정보
-- 수업 진행: 교안 26쪽
-- 교안 설명: 25~27쪽
-- 문제: employees → departments → employee_projects → projects 순서로 연결해 사번, 이름, 부서명, 프로젝트명, 역할,
-- 투입급여(급여 × 투입률 ÷ 100, 정수 반올림)를 조회하는 SQL을 작성하시오.
-- 사번, 프로젝트번호 오름차순으로 정렬하고 처음 10행만 조회하시오.

-- 모범답안

SELECT e.employee_id, e.first_name,
       d.department_name,
       p.project_name, ep.project_role,
       ROUND(e.salary * ep.allocation_pct / 100.0, 0) AS 투입급여
FROM public.employees e
JOIN public.departments d ON e.department_id = d.department_id
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
JOIN public.projects p ON ep.project_id = p.project_id
ORDER BY e.employee_id, p.project_id
LIMIT 10;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 10행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | department_name | project_name | project_role | 투입급여 순서인지 확인하세요.
-- ③ 첫 행이 101번 서연의 정보보안 점검 체계(PM, 투입급여 5740000)이면 맞습니다. 100번 민수는 참여 기록이 없어 나오지 않습니다.
-- ④ 100.0 대신 100으로 나누면 정수 나눗셈으로 소수점이 버려질 수 있습니다.

-- 예상 실행 결과 | 총 10행
-- employee_id | first_name | department_name | project_name | project_role | 투입급여
-- 101 | 서연 | 경영지원팀 | 정보보안 점검 체계 | PM | 5740000
-- 102 | 지훈 | 인사팀 | 통합 인사정보 시스템 | PM | 2400000
-- 102 | 지훈 | 인사팀 | 온라인 채용 플랫폼 | PM | 8000000
-- 103 | 수빈 | 재무팀 | 비용 관리 자동화 | PM | 1560000
-- 104 | 현우 | 개발팀 | 고객관리 CRM 개선 | PM | 3200000
-- 104 | 현우 | 개발팀 | 전자결재 고도화 | PM | 2400000
-- 104 | 현우 | 개발팀 | 모바일 서비스 개편 | PM | 8000000
-- 105 | 지은 | 데이터분석팀 | 생산 데이터 대시보드 | PM | 1560000
-- 105 | 지은 | 데이터분석팀 | 월별 매출 예측 | PM | 5460000
-- 105 | 지은 | 데이터분석팀 | 수요 예측 실증 | PM | 3120000

-- -----------------------------------------------------------------------------

-- 교안 27쪽 | 여러 테이블 JOIN 작성 순서
-- [예제 16] 3개 테이블 JOIN: 1번 프로젝트 참여자 | 함께 채우기
-- 수업 진행: 교안 27쪽
-- 교안 설명: 27쪽
-- 문제: 프로젝트 1번에 참여한 직원의 이름, 역할, 프로젝트명을 조회한다.

-- 빈칸 정답(위에서부터): ep.project_id

SELECT e.employee_id, e.first_name, ep.project_role, p.project_name
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
JOIN public.projects p ON ep.project_id = p.project_id
WHERE p.project_id = 1
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 7행
-- employee_id | first_name | project_role | project_name
-- 104 | 현우 | PM | 고객관리 CRM 개선
-- 123 | 시우 | 개발 | 고객관리 CRM 개선
-- 130 | 하준 | 개발 | 고객관리 CRM 개선
-- 132 | 지호 | 개발 | 고객관리 CRM 개선
-- 134 | 성민 | 개발 | 고객관리 CRM 개선
-- 137 | 수아 | 참여 | 고객관리 CRM 개선
-- 140 | 연우 | 분석 | 고객관리 CRM 개선

-- employees와 projects는 직접 연결할 열이 없으므로 employee_projects를 거쳐 연결합니다.

-- -----------------------------------------------------------------------------

-- 교안 28쪽 | 1:N JOIN 후 행이 증가하는 이유
-- [예제 17] 1:N JOIN 후 행 증가 | 함께 채우기
-- 수업 진행: 교안 28쪽
-- 교안 설명: 28쪽
-- 문제: 직원 104번 한 명을 참여 기록과 JOIN하면 몇 행이 되는지 확인한다.

-- 빈칸 정답(위에서부터): ep.employee_id

SELECT e.employee_id, e.first_name, ep.project_id
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE e.employee_id = 104
ORDER BY ep.project_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | first_name | project_id
-- 104 | 현우 | 1
-- 104 | 현우 | 4
-- 104 | 현우 | 10

-- 직원 1명 × 참여 3건 = 3행. 직원 행이 프로젝트 수만큼 반복됩니다.

-- -----------------------------------------------------------------------------

-- 교안 29쪽 | JOIN 전후 행 수 검증하기
-- [핵심 실습 07] JOIN 전후 행 수 검증
-- 수업 진행: 교안 29쪽
-- 교안 설명: 29쪽
-- 문제: employees와 employee_projects를 JOIN한 결과의 전체 행 수와 고유 직원 수를 한 행으로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT COUNT(*) AS 참여기록수,
       COUNT(DISTINCT e.employee_id) AS 참여직원수
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지 확인하세요.
-- ② 결과 표의 열이 참여기록수 | 참여직원수 순서인지 확인하세요.
-- ③ 102 | 59가 나오면 맞습니다. 두 값이 다르면 1:N 연결로 행이 늘어난 것입니다.

-- 예상 실행 결과 | 총 1행
-- 참여기록수 | 참여직원수
-- 102 | 59

-- -----------------------------------------------------------------------------

-- [예제 18] 프로젝트별 참여 인원 (0명 포함) | 선택 참고
-- 수업 진행: 교안 29쪽
-- 교안 설명: 29 (4장 GROUP BY 복습)쪽
-- 문제: 모든 프로젝트의 참여 인원을 구한다. 참여자가 없는 프로젝트는 0으로 나와야 한다.

-- 빈칸 정답(위에서부터): ep.employee_id

SELECT p.project_id, p.project_name,
       COUNT(ep.employee_id) AS 참여인원
FROM public.projects p
LEFT JOIN public.employee_projects ep ON p.project_id = ep.project_id
GROUP BY p.project_id, p.project_name
ORDER BY p.project_id;

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- project_id | project_name | 참여인원
-- 1 | 고객관리 CRM 개선 | 7
-- 2 | 통합 인사정보 시스템 | 8
-- 3 | 생산 데이터 대시보드 | 9
-- 4 | 전자결재 고도화 | 6
-- 5 | 온라인 채용 플랫폼 | 7
-- 6 | 해외 영업시장 조사 | 8

-- 15번 신사업 발굴 워크숍은 아직 참여자가 없어 0명입니다. 참여 인원을 모두 더하면 102입니다.

-- -----------------------------------------------------------------------------

-- 교안 32쪽 | INNER JOIN에서는 단순 필터의 위치가 같을 수 있다
-- [예제 19] INNER JOIN: 조건을 ON에 두기 | 함께 채우기
-- 수업 진행: 교안 32쪽
-- 교안 설명: 31~32쪽
-- 문제: INNER JOIN에서 1번 프로젝트 조건을 ON에 추가해 참여 직원을 조회한다.

-- 빈칸 정답(위에서부터): AND

SELECT e.employee_id, ep.project_id
FROM public.employees e
INNER JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 1
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 7행
-- employee_id | project_id
-- 104 | 1
-- 123 | 1
-- 130 | 1
-- 132 | 1
-- 134 | 1
-- 137 | 1
-- 140 | 1

-- 같은 조건을 WHERE ep.project_id = 1로 옮겨도 INNER JOIN에서는 똑같이 7행입니다.

-- -----------------------------------------------------------------------------

-- [예제 20] INNER JOIN: 조건을 WHERE에 두기 | 선택 참고
-- 수업 진행: 교안 32쪽
-- 교안 설명: 32쪽
-- 문제: 예제 19의 조건을 WHERE로 옮긴 결과 행 수를 센다.

-- 빈칸 정답(위에서부터): WHERE

SELECT COUNT(*) AS 결과행수
FROM public.employees e
INNER JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1;

-- 예상 실행 결과 | 총 1행
-- 결과행수
-- 7

-- INNER JOIN은 매칭되지 않은 행을 남기지 않으므로 ON과 WHERE의 결과가 같습니다.

-- -----------------------------------------------------------------------------

-- 교안 33쪽 | LEFT JOIN에서 ON과 WHERE를 비교
-- [핵심 실습 08] LEFT JOIN: 조건을 ON에 두기
-- 수업 진행: 교안 33쪽
-- 교안 설명: 33~35쪽
-- 문제: 전체 직원의 1번 프로젝트 참여 현황을 조회하는 SQL을 작성하시오.
-- LEFT JOIN을 쓰고 1번 프로젝트 조건은 ON에 두시오. 사번, 이름, 프로젝트번호, 역할을 사번순으로 조회하시오.

-- 모범답안

SELECT e.employee_id, e.first_name, ep.project_id, ep.project_role
FROM public.employees e
LEFT JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 1
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | project_id | project_role 순서인지 확인하세요.
-- ③ 69행이 모두 나와야 합니다. 참여하지 않은 직원은 project_id가 NULL입니다.
-- ④ 104번 현우 행에 1 | PM이 보이면 맞습니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | project_id | project_role
-- 100 | 민수 | NULL | NULL
-- 101 | 서연 | NULL | NULL
-- 102 | 지훈 | NULL | NULL
-- 103 | 수빈 | NULL | NULL
-- 104 | 현우 | 1 | PM
-- 105 | 지은 | NULL | NULL

-- -----------------------------------------------------------------------------

-- [예제 21] LEFT JOIN: 조건을 WHERE에 두기 | 함께 채우기
-- 수업 진행: 교안 33쪽
-- 교안 설명: 33~35쪽
-- 문제: 핵심 실습 08의 조건을 WHERE로 옮기면 행이 어떻게 바뀌는지 확인한다.

-- 빈칸 정답(위에서부터): WHERE

SELECT e.employee_id, ep.project_id
FROM public.employees e
LEFT JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1
ORDER BY e.employee_id;

-- 예상 실행 결과 | 총 7행
-- employee_id | project_id
-- 104 | 1
-- 123 | 1
-- 130 | 1
-- 132 | 1
-- 134 | 1
-- 137 | 1
-- 140 | 1

-- 참여하지 않은 직원은 ep.project_id가 NULL → NULL = 1은 UNKNOWN → WHERE에서 제거됩니다.
-- 결과적으로 LEFT JOIN이 INNER JOIN처럼 동작해 7행만 남습니다. (교안 34쪽)

-- -----------------------------------------------------------------------------

-- 교안 35쪽 | LEFT JOIN — 조건을 ON에 두느냐 WHERE에 두느냐
-- [예제 22] 조건 위치별 행 수 비교 | 선택 참고
-- 수업 진행: 교안 35쪽
-- 교안 설명: 34~35쪽
-- 문제: 같은 LEFT JOIN에서 조건 위치만 바꾼 두 쿼리의 행 수를 비교한다.

-- 빈칸 정답(위에서부터): AND

SELECT COUNT(*) AS 연결조건_행수
FROM public.employees e
LEFT JOIN public.employee_projects ep ON e.employee_id = ep.employee_id AND ep.project_id = 1;

SELECT COUNT(*) AS 필터조건_행수
FROM public.employees e
LEFT JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE ep.project_id = 1;

-- 예상 실행 결과 1 | 총 1행
-- 연결조건_행수
-- 69

-- 예상 실행 결과 2 | 총 1행
-- 필터조건_행수
-- 7

-- ON = 어떻게 연결할지, WHERE = 연결된 행을 어떻게 거를지

-- -----------------------------------------------------------------------------

-- 교안 36쪽 | JOIN 조건이 바뀌면 질문 자체가 바뀐다
-- [핵심 실습 09] 1번 프로젝트에 참여하지 않은 직원
-- 수업 진행: 교안 36쪽
-- 교안 설명: 36쪽
-- 문제: LEFT JOIN과 IS NULL로 1번 프로젝트에 참여하지 않은 직원의 사번과 이름을 조회하는 SQL을 작성하시오.
-- 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name
FROM public.employees e
LEFT JOIN public.employee_projects ep
  ON e.employee_id = ep.employee_id
 AND ep.project_id = 1
WHERE ep.employee_id IS NULL
ORDER BY e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 62행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name 순서인지 확인하세요.
-- ③ 62행이 나오면 맞습니다. (전체 69명 − 1번 참여 7명)
-- ④ 104번 현우는 1번 프로젝트 PM이므로 결과에 없어야 합니다.

-- 예상 실행 결과 | 총 62행 (처음 6행 표시)
-- employee_id | first_name
-- 100 | 민수
-- 101 | 서연
-- 102 | 지훈
-- 103 | 수빈
-- 105 | 지은
-- 106 | 도윤

-- 다른 풀이 1: EXCEPT (교안 42쪽) — 사번만 비교할 때
-- SELECT employee_id FROM public.employees
-- EXCEPT
-- SELECT employee_id FROM public.employee_projects WHERE project_id = 1
-- ORDER BY employee_id;
-- 다른 풀이 2: NOT EXISTS (서브쿼리 장에서 다룸)
-- SELECT e.employee_id, e.first_name FROM public.employees e
-- WHERE NOT EXISTS (SELECT 1 FROM public.employee_projects ep WHERE ep.employee_id = e.employee_id AND ep.project_id = 1)
-- ORDER BY e.employee_id;

-- -----------------------------------------------------------------------------

-- 교안 40쪽 | 집합 연산 4종: 실제 직원 참여자 비교
-- [예제 23] EXCEPT: 1번에만 참여한 직원 | 선택 참고
-- 수업 진행: 교안 40쪽
-- 교안 설명: 39~40쪽
-- 문제: 1번 프로젝트 참여자 중 2번 프로젝트에는 참여하지 않은 직원을 찾는다.

-- 빈칸 정답(위에서부터): EXCEPT

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
EXCEPT
SELECT employee_id FROM public.employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- 예상 실행 결과 | 총 6행
-- employee_id
-- 104
-- 130
-- 132
-- 134
-- 137
-- 140

-- A − B: 첫 번째 SELECT에만 있는 값을 남깁니다. 순서를 바꾸면 결과가 달라집니다.

-- -----------------------------------------------------------------------------

-- 교안 41쪽 | UNION과 UNION ALL 실습 SQL
-- [예제 24] UNION: 중복 제거 합집합 | 함께 채우기
-- 수업 진행: 교안 41쪽
-- 교안 설명: 38~41쪽
-- 문제: 1번 또는 2번 프로젝트에 참여한 직원 사번을 중복 없이 조회한다.

-- 빈칸 정답(위에서부터): UNION

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
UNION
SELECT employee_id FROM public.employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- 예상 실행 결과 | 총 14행 (처음 6행 표시)
-- employee_id
-- 102
-- 104
-- 113
-- 114
-- 115
-- 116

-- 7명 + 8명 = 15이지만 123번이 두 번 나오므로 중복을 빼면 14행입니다.

-- -----------------------------------------------------------------------------

-- [예제 25] UNION ALL: 중복 유지 | 함께 채우기
-- 수업 진행: 교안 41쪽
-- 교안 설명: 38~41쪽
-- 문제: 예제 24를 UNION ALL로 바꿔 중복을 유지한다.

-- 빈칸 정답(위에서부터): UNION ALL

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
UNION ALL
SELECT employee_id FROM public.employee_projects WHERE project_id = 2
ORDER BY employee_id;

-- 예상 실행 결과 | 총 15행 (처음 6행 표시)
-- employee_id
-- 102
-- 104
-- 113
-- 114
-- 115
-- 116

-- 123번이 두 번 나와 15행입니다. ORDER BY는 전체 결과의 맨 마지막에 한 번만 씁니다.

-- -----------------------------------------------------------------------------

-- 교안 42쪽 | INTERSECT와 EXCEPT 실습 SQL
-- [핵심 실습 10] INTERSECT: 두 프로젝트 모두 참여
-- 수업 진행: 교안 42쪽
-- 교안 설명: 39~40, 42쪽
-- 문제: 1번과 2번 프로젝트에 모두 참여한 직원의 사번을 INTERSECT로 조회하는 SQL을 작성하시오.

-- 모범답안

SELECT employee_id FROM public.employee_projects WHERE project_id = 1
INTERSECT
SELECT employee_id FROM public.employee_projects WHERE project_id = 2;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 1행인지 확인하세요.
-- ② 결과 표의 열이 employee_id 순서인지 확인하세요.
-- ③ 123 한 행만 나오면 맞습니다.

-- 예상 실행 결과 | 총 1행
-- employee_id
-- 123

-- 다른 풀이: 같은 테이블을 두 번 JOIN (SELF JOIN 응용)
-- SELECT a.employee_id
-- FROM public.employee_projects a
-- JOIN public.employee_projects b ON a.employee_id = b.employee_id
-- WHERE a.project_id = 1 AND b.project_id = 2;

-- -----------------------------------------------------------------------------

-- [예제 26] EXCEPT: 직원이 없는 부서 | 함께 채우기
-- 수업 진행: 교안 42쪽
-- 교안 설명: 42쪽
-- 문제: 전체 부서번호에서 직원이 있는 부서번호를 빼서 직원이 없는 부서를 찾는다.

-- 빈칸 정답(위에서부터): EXCEPT

SELECT department_id FROM public.departments
EXCEPT
SELECT department_id FROM public.employees
WHERE department_id IS NOT NULL;

-- 예상 실행 결과 | 총 1행
-- department_id
-- 90

-- 핵심 실습 04(LEFT JOIN + IS NULL)와 같은 질문을 집합 연산으로 푼 것입니다.

-- -----------------------------------------------------------------------------

-- 교안 43쪽 | 집합 연산 사용 시 오류
-- [예제 27] 집합 연산 열 수 맞추기 | 선택 참고
-- 수업 진행: 교안 43쪽
-- 교안 설명: 43쪽
-- 문제: 열 수가 다른 오류 쿼리를 고쳐 직원 사번과 참여 기록 사번을 합친다.

-- 빈칸 정답(위에서부터): employee_id

SELECT employee_id FROM public.employees
UNION
SELECT employee_id FROM public.employee_projects
ORDER BY employee_id;

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id
-- 100
-- 101
-- 102
-- 103
-- 104
-- 105

-- 오류 예시(주석으로 보관): 위는 2열, 아래는 1열이라 실행되지 않습니다.
-- SELECT employee_id, first_name FROM public.employees UNION SELECT employee_id FROM public.employee_projects;
-- 참여 기록의 사번은 모두 직원 테이블에 있으므로 UNION 결과는 직원 수와 같은 69행입니다.

-- -----------------------------------------------------------------------------

-- 교안 45쪽 | 테이블별 한 행의 의미
-- [예제 28] 테이블의 한 행 단위 확인 | 선택 참고
-- 수업 진행: 교안 45쪽
-- 교안 설명: 45쪽
-- 문제: salary_history의 행 수와 고유 직원 수를 비교해 한 행이 무엇인지 확인한다.

-- 빈칸 정답(위에서부터): DISTINCT

SELECT COUNT(*) AS 이력행수,
       COUNT(DISTINCT employee_id) AS 이력있는직원수
FROM public.salary_history;

-- 예상 실행 결과 | 총 1행
-- 이력행수 | 이력있는직원수
-- 167 | 62

-- 한 행 = 직원 한 명의 급여 변경 1건. 직원 테이블과 JOIN하면 직원 행이 이력 수만큼 반복됩니다.

-- -----------------------------------------------------------------------------

-- 교안 46쪽 | 잘못된 연결 키 → 행 수가 과도하게 증가
-- [예제 29] 잘못된 연결 키: 부서 ID로 연결 | 함께 채우기
-- 수업 진행: 교안 46쪽
-- 교안 설명: 46쪽
-- 문제: 직원과 프로젝트를 부서 ID로만 연결하면 몇 행이 되는지 센다.

-- 빈칸 정답(위에서부터): p.department_id

SELECT COUNT(*) AS 잘못된연결행수
FROM public.employees e
JOIN public.projects p ON e.department_id = p.department_id;

-- 예상 실행 결과 | 총 1행
-- 잘못된연결행수
-- 136

-- 같은 부서라는 이유만으로 참여하지 않은 직원까지 프로젝트와 짝지어집니다. (136행)

-- -----------------------------------------------------------------------------

-- [예제 30] 올바른 연결 키: 실제 참여 기록 | 함께 채우기
-- 수업 진행: 교안 46쪽
-- 교안 설명: 46쪽
-- 문제: 실제 참여 기록(employee_projects)을 거쳐 직원과 프로젝트를 연결한 행 수를 센다.

-- 빈칸 정답(위에서부터): ep.project_id

SELECT COUNT(*) AS 실제참여행수
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
JOIN public.projects p ON ep.project_id = p.project_id;

-- 예상 실행 결과 | 총 1행
-- 실제참여행수
-- 102

-- 질문이 "실제 참여"라면 참여 기록 테이블을 거쳐야 합니다. (102행)

-- -----------------------------------------------------------------------------

-- 교안 47쪽 | JOIN 검증: 5단계 체크 순서
-- [핵심 실습 11] 직원별 참여 프로젝트 수 (0건 포함)
-- 수업 진행: 교안 47쪽
-- 교안 설명: 45~47 (4장 GROUP BY 복습)쪽
-- 문제: 모든 직원의 참여 프로젝트 수를 구하는 SQL을 작성하시오. 참여 기록이 없는 직원은 0으로 표시하시오.
-- 사번, 이름, 참여프로젝트수를 조회하고 참여프로젝트수 내림차순, 사번 오름차순으로 정렬하시오.

-- 모범답안

SELECT e.employee_id, e.first_name,
       COUNT(ep.project_id) AS 참여프로젝트수
FROM public.employees e
LEFT JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
GROUP BY e.employee_id, e.first_name
ORDER BY 참여프로젝트수 DESC, e.employee_id;

-- 결과 확인 방법
-- ① 실행 후 결과 창 아래 행 수가 69행인지 확인하세요.
-- ② 결과 표의 열이 employee_id | first_name | 참여프로젝트수 순서인지 확인하세요.
-- ③ 69행(직원 수)이 나와야 합니다. 직원 1명 = 결과 1행입니다.
-- ④ 첫 행이 123번 시우(8건)이고, 마지막 쪽에 0건인 직원 10명이 보이면 맞습니다.
-- ⑤ COUNT(*)로 쓰면 0건 직원이 1로 잘못 셉니다.

-- 예상 실행 결과 | 총 69행 (처음 6행 표시)
-- employee_id | first_name | 참여프로젝트수
-- 123 | 시우 | 8
-- 124 | 민지 | 5
-- 138 | 주원 | 5
-- 139 | 혜원 | 5
-- 140 | 연우 | 5
-- 104 | 현우 | 3

-- -----------------------------------------------------------------------------

-- 교안 48쪽 | 자주 발생하는 오류 ① JOIN 조건 누락
-- [예제 31] JOIN 조건을 USING으로 쓰기 | 선택 참고
-- 수업 진행: 교안 48쪽
-- 교안 설명: 48쪽
-- 문제: ON을 빠뜨린 오류를 확인하고, 연결 열 이름이 같을 때 쓰는 USING으로 고쳐 실행한다.

-- 빈칸 정답(위에서부터): USING

SELECT e.employee_id, e.first_name, d.department_name
FROM public.employees e
JOIN public.departments d USING (department_id)
ORDER BY e.employee_id
LIMIT 5;

-- 예상 실행 결과 | 총 5행
-- employee_id | first_name | department_name
-- 100 | 민수 | 경영지원팀
-- 101 | 서연 | 경영지원팀
-- 102 | 지훈 | 인사팀
-- 103 | 수빈 | 재무팀
-- 104 | 현우 | 개발팀

-- 오류 예시(주석으로 보관): 일반 JOIN은 ON 또는 USING이 필요합니다.
-- SELECT * FROM public.employees e JOIN public.departments d;
-- USING (department_id)는 ON e.department_id = d.department_id와 같은 연결입니다.

-- -----------------------------------------------------------------------------

-- 교안 49쪽 | 자주 발생하는 오류 ② 컬럼명 모호성
-- [예제 32] 컬럼명 모호성 해결 | 함께 채우기
-- 수업 진행: 교안 49쪽
-- 교안 설명: 49쪽
-- 문제: 양쪽 테이블에 있는 employee_id에 별칭을 붙여 모호성 오류를 해결한다.

-- 빈칸 정답(위에서부터): e.employee_id

SELECT e.employee_id, ep.project_id
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.employee_id
WHERE e.employee_id = 104
ORDER BY ep.project_id;

-- 예상 실행 결과 | 총 3행
-- employee_id | project_id
-- 104 | 1
-- 104 | 4
-- 104 | 10

-- 오류 예시: SELECT employee_id ... → column reference "employee_id" is ambiguous

-- -----------------------------------------------------------------------------

-- 교안 50쪽 | 자주 발생하는 오류 ③·④
-- [예제 33] 잘못된 키 연결 확인 | 선택 참고
-- 수업 진행: 교안 50쪽
-- 교안 설명: 50쪽
-- 문제: 직원 ID와 프로젝트 ID를 잘못 연결하면 어떤 결과가 나오는지 확인한다.

-- 빈칸 정답(위에서부터): ep.project_id

SELECT COUNT(*) AS 잘못된키_행수
FROM public.employees e
JOIN public.employee_projects ep ON e.employee_id = ep.project_id;

-- 예상 실행 결과 | 총 1행
-- 잘못된키_행수
-- 0

-- 직원 ID(100~168)와 프로젝트 ID(1~15)는 겹치지 않아 0행입니다. 오류 없이 실행되므로 더 위험합니다.
-- 올바른 조건: e.employee_id = ep.employee_id

-- -----------------------------------------------------------------------------
