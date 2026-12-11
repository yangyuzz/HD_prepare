"""
실습 09. 차트 선택으로 상세 표 확인
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/09_chart_select.py
"""
import pandas as pd
import plotly.express as px
import streamlit as st

st.set_page_config(layout="wide")
st.title("고장 유형 상세")

# 9-1. 상세 조회용 원본 데이터
df = pd.DataFrame({
    "machine_id": ["1", "2", "3", "4", "5", "6"],
    "failure": ["comp1", "comp1", "comp2", "comp2", "comp2", "comp3"],
    "vibration": [39.2, 44.8, 41.3, 46.2, 43.1, 38.7],
})

# 9-2. 고장 유형별 집계: comp1 2, comp2 3, comp3 1
summary = (
    df
    .groupby("failure", as_index=False)        # failure를 일반 열로 유지
    .size()                                    # 그룹별 행 수를 size 열로 계산
    .rename(columns={"size": "failure_count"})
)

fig = px.bar(
    summary,
    x="failure",
    y="failure_count",
    text_auto=True,
)

# 9-3. on_select="rerun": 막대를 선택하면 앱이 다시 실행되고 선택 결과를 반환한다.
event = st.plotly_chart(
    fig,
    width="stretch",
    key="failure_chart",
    on_select="rerun",
)

st.write("선택 정보:", event.selection)

# 선택한 점 목록. 선택하지 않았으면 빈 목록이다.
selected = event.selection["points"]

# 9-4. 첫 번째로 선택한 막대의 x 값(고장 유형)으로 상세 표를 필터링한다.
if not selected:
    st.info("차트에서 고장 유형을 선택")
else:
    picked = selected[0]["x"]
    st.subheader(f"{picked} 상세")
    detail_df = df[df["failure"] == picked]
    st.dataframe(detail_df, hide_index=True, width="stretch")
