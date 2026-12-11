# 프로젝트 지침

## 목적
- CSV 품질 검사 · 선택한 전처리 · 전후 비교 · AI 설명 · PDF 보고서를 제공하는 Streamlit 앱을 만든다.
- 모델 학습과 예측은 만들지 않는다.

## 환경
- Python 3.13.8, uv 로 관리한다. 패키지는 uv add 로 추가하고 pip install 을 사용하지 않는다.
- 새 패키지가 필요하면 먼저 이유를 설명한다.
- 사용 패키지: streamlit, pandas, plotly, openai(Responses API), python-dotenv, charset-normalizer, fpdf2, kaleido
- 앱 실행 명령: uv run streamlit run app.py
- Streamlit 서버는 직접 실행하지 않는다. 실행은 사용자가 터미널에서 한다. 문법 확인은 uv run python -m py_compile 로 한다.
- 이 프로젝트 폴더 안에서만 작업한다.

## 폴더 구조
- 프로젝트 폴더 바로 아래에는 실행 파일 app.py 만 둔다. app.py 는 화면 배치만 담당한다.
- 기능 코드는 src/data_analysis_auto 안에 역할별 파일로 만든다.
  - csv_io.py: CSV 읽기 · 인코딩 추정
  - data_dictionary.py: 데이터 사전
  - quality.py: 품질 검사
  - preprocess.py: 전처리 · 처리 기록
  - compare.py: 전후 비교 · 차트
  - report.py: AI 설명 · PDF
- app.py 에서는 from data_analysis_auto import quality 형식으로 불러온다.
- src/data_analysis_auto/__init__.py 는 수정하지 않는다.
- 입력 자료는 data/ai4i_dirty.csv, PDF 글꼴은 assets/NanumGothic.ttf 이다.
- tests 폴더와 임시 폴더는 만들지 않는다. 작업 중 임시 파일을 만들었다면 작업 후 지운다.
- 한 파일에는 한 가지 역할만 둔다. 함수마다 하는 일을 한국어 주석으로 설명한다.

## API 키
- API 키는 .env 의 OPENAI_API_KEY, 모델 이름은 OPENAI_MODEL 에서 읽는다. .env 는 읽거나 수정하거나 출력하지 않는다.
- .env.example 에는 키 이름만 적는다. .gitignore 에 .env 를 추가한다.

## 제작 규칙
1. 원본은 df_raw 에 보존하고 사본에서 처리한다.
2. 사용자가 선택한 처리만 적용한다. 처음에는 모든 열을 유지로 둔다.
3. 대치값 · 통계는 pandas 로 계산한다. AI 가 만든 숫자를 사용하지 않는다.
4. 식별자 · 시간 · 관심 결과는 자동 대치하지 않는다.
5. IQR 기준 밖의 값은 이상치 후보로 표시만 한다.
6. 결측이 많다는 이유만으로 행 분리를 선택하지 않는다.
7. 선택한 방법과 실제 실행 결과를 구분해 기록한다.
8. 다시 실행할 때는 항상 원본 사본에서 시작한다.
9. AI 에는 원본 전체 대신 데이터 사전 · 처리 이력 · 전후 집계표만 보낸다.
10. API 는 버튼을 눌렀을 때만 호출한다.

## 작업 방식
- 한 번에 요청받은 단계만 구현한다. 요청하지 않은 기능은 만들지 않는다.
- 이미 동작하는 기능을 임의로 바꾸지 않는다. 바꿔야 하면 먼저 이유를 설명한다.
- AI 기능 없이도 품질 검사 · 전처리 · 다운로드가 동작하게 한다.
- 구현 뒤 바꾼 파일, 실행 방법, 화면에서 확인할 결과를 알려 준다.