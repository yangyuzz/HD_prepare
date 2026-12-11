"""
실습 08. Plotly 차트 표시
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/08_plotly.py
"""
import pandas as pd
import plotly.express as px
import streamlit as st
# 5. Plotly에서 만든 차트 함수
from auto_pre_pro.charts.pdm_figures import make_failure_bar

st.set_page_config(page_title="Plotly 차트 연결", layout="wide")
st.title("Plotly 차트 연결")

# =========================================================
# 8-1. charts 함수로 만든 Figure 표시
# =========================================================
st.subheader("8-1. charts 함수로 차트 표시")

df = pd.DataFrame({
    "failure": ["comp1", "comp2", "comp3", "comp4"],
    "failure_count": [12, 31, 7, 24],
})

# DataFrame → charts 함수 → Figure → Streamlit 화면
fig = make_failure_bar(df)
st.plotly_chart(
    fig,
    width="stretch",            # 부모 영역 너비에 맞춤
    config={
        "scrollZoom": False,    # 마우스 휠로 확대하지 않음
        "displaylogo": False,   # Modebar의 Plotly 로고 숨김
    },
    key="failure_chart",
)

# =========================================================
# 8-2. 테마 적용 여부 비교
# =========================================================
st.subheader("8-2. 테마 적용 여부 비교")

# 색상·글꼴을 직접 지정하지 않은 Figure로 비교한다.
theme_fig = px.bar(
    df,
    x="failure",
    y="failure_count",
    title="고장 유형별 건수",
)

col1, col2 = st.columns(2)

with col1:
    st.caption("theme='streamlit'")
    st.plotly_chart(
        theme_fig,
        width="stretch",
        theme="streamlit",  # Streamlit 차트 테마 적용(기본값)
        key="theme_streamlit",
    )

with col2:
    st.caption("theme=None")
    st.plotly_chart(
        theme_fig,
        width="stretch",
        theme=None,         # Plotly 원래 스타일로 표시
        key="theme_none",
    )

# =========================================================
# 8-3. 직접 지정한 색상 유지 확인
# =========================================================
st.subheader("8-3. 지정한 색상 유지 확인")

df_status = pd.DataFrame({
    "model": ["model1", "model1", "model2", "model2"],
    "status": ["정상", "경고", "정상", "경고"],
    "count": [12, 4, 14, 3],
})

# 의미가 정해진 범주는 색을 고정한다.
STATUS_COLORS = {
    "정상": "#2ca02c",
    "경고": "#d62728",
}

fig2 = px.bar(
    df_status,
    x="model",
    y="count",
    color="status",
    barmode="group",
    color_discrete_map=STATUS_COLORS,
    title="모델별 상태 건수",
)

st.plotly_chart(
    fig2,
    width="stretch",
    theme="streamlit",
    key="status_color_chart",
)
