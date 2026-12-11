"""
실습 13. 날짜와 모델로 고장 기록 선택
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/13_snapshot_filter.py
준비: 4. Parquet 스냅샷, app/snapshot_ui.py, app/pdm_views.py
"""
import streamlit as st

# source_panel: 스냅샷 선택 / checked_frame: 표 읽기와 기본 구조 검사
# failure_conditions: 마지막 제출 조건 저장 / select_failures: 그 조건으로 행 선택
# failure_counts: 부품별 집계 / make_failure_bar: 집계표를 Figure로 변환
from auto_pre_pro.app.snapshot_ui import source_panel, checked_frame, failure_conditions, select_failures
from auto_pre_pro.charts.pdm_figures import make_failure_bar
from auto_pre_pro.app.snapshot_ui import failure_counts

st.set_page_config(layout="wide")
st.title("조건 적용 · Parquet 입력")

# 13-1. 스냅샷과 설비 표 준비
# sid: 스냅샷 ID, meta: metadata 딕셔너리. DB가 아니라 저장된 Parquet을 읽는다.
sid, meta = source_panel()
machines = checked_frame(sid, "machines")

# 13-2. 제출한 조건 적용
# 조건을 아직 제출하지 않았으면 failure_conditions() 안에서 실행을 멈춘다.
# 화면의 종료 날짜는 포함하며, 내부 비교는 다음 날 00:00 미만을 사용한다.
conditions = failure_conditions(sid, meta, machines)
df = select_failures(sid, conditions, machines)

# 13-3. 결과가 없으면 안내 후 아래 코드를 실행하지 않는다.
if df.empty:
    st.warning("현재 조건에 고장 기록이 없습니다.")
    st.stop()

# 13-4. 표와 차트 표시
# 안쪽부터 실행된다: failure_counts(df) → make_failure_bar(...) → st.plotly_chart(...)
st.dataframe(df, hide_index=True, width="stretch")
st.plotly_chart(make_failure_bar(failure_counts(df)), width="stretch")
