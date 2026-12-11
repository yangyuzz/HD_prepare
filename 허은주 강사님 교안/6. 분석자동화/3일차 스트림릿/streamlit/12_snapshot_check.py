"""
실습 12. 저장된 스냅샷 확인
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/12_snapshot_check.py
준비: 4. Parquet 스냅샷, app/snapshot_ui.py, app/pdm_views.py
"""
import streamlit as st

# 화면 함수는 app/pdm_views.py에 있다. 이 파일은 페이지 설정과 함수 호출만 한다.
from auto_pre_pro.app.pdm_views import show_input

# page_title: 브라우저 탭 이름, layout="wide": 넓은 표를 보기 위해 본문을 넓게 사용
st.set_page_config(page_title="추출본 확인", layout="wide")

# 스냅샷을 선택하고 machines·failures·telemetry 중 고른 표의 행·열 수와 미리보기를 표시한다.
show_input()
