"""
실습 14. 빈 결과와 오류 안내
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/14_error_handling.py
준비: 4. Parquet 스냅샷, app/snapshot_ui.py, app/pdm_views.py
"""
import streamlit as st

from auto_pre_pro.charts.pdm_figures import make_failure_bar
from auto_pre_pro.app.pdm_views import prepare_failures
from auto_pre_pro.app.snapshot_ui import failure_counts

st.set_page_config(layout="wide")
st.title("빈 결과 · 검사 오류")

# 14-1. 스냅샷 ID·적용 조건·조건에 맞는 고장 표를 받는다.
sid, conditions, df = prepare_failures()

# 확인용 체크박스. 화면에서 사용하는 사본만 바꾸며 원본 Parquet은 바뀌지 않는다.
force_empty = st.checkbox("결과 0행으로 만들기")
force_error = st.checkbox("차트 필수 열 오류 만들기")

# 14-2. 빈 결과: iloc[:0]은 열 구조만 남기고 0행을 선택한다.
if force_empty:
    df = df.iloc[:0].copy()
if df.empty:
    st.warning("선택 조건의 결과가 없습니다. 조건을 확인하세요.")
    st.stop()

# 14-3. 처리 상태 표시와 오류 처리
# st.status: 진행 상태 영역. expanded=True는 내용을 펼쳐서 보여 준다.
with st.status("집계와 Figure 생성 중", expanded=True) as status:
    counts = failure_counts(df)
    if force_error:
        counts = counts.drop(columns="failure_count")  # 필수 열을 뺀 새 표
    # try: 오류가 날 수 있는 작업 / except ValueError: 그 오류가 났을 때의 처리
    try:
        fig = make_failure_bar(counts)
    except ValueError:
        status.update(label="입력 확인 필요", state="error")
        st.error("차트에 필요한 집계 열을 확인하세요.")
        st.stop()
    status.update(label="Figure 생성 완료", state="complete")

# 14-4. 검사를 통과한 경우에만 차트와 표를 표시한다.
st.plotly_chart(fig, width="stretch")
st.dataframe(df, hide_index=True, width="stretch")
