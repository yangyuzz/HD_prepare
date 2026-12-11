"""
실습 06. 숫자 요약(metric)
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/06_metric.py
"""
import streamlit as st

st.set_page_config(layout="wide")
st.title("설비 현황")

# 6-1. 표시할 값을 먼저 계산한다. metric은 계산하지 않고 표시만 한다.
total = 100
warning_count = 7
previous_warning_count = 5  # 비교 기준: 직전 같은 길이 기간
warning_delta = warning_count - previous_warning_count  # 7 - 5 = +2
avg_vibration = 41.35

# 6-2. KPI 3개를 columns로 배치
col1, col2, col3 = st.columns(3)

col1.metric(
    "전체 설비",   # label: 지표 이름
    total,         # value: 현재 값
    border=True,   # 테두리 표시
)

# delta: 비교 기준 대비 변화량. delta_description: 변화량과 함께 표시할 비교 기준 설명
# 경고 설비는 증가가 좋지 않으므로 inverse(증가 = 빨강)를 사용한다.
col2.metric(
    "경고 설비",
    warning_count,
    delta=warning_delta,
    delta_description="직전 동일 기간 대비 (예시)",
    delta_color="inverse",
    border=True,
)

# 소수점 자리는 미리 문자열로 만들어 전달한다. 41.35 → "41.4"
col3.metric(
    "평균 진동",
    f"{avg_vibration:.1f}",
    border=True,
)

st.divider()  # 가로 구분선

# 6-3. delta_color 비교: normal(기본값)은 증가 = 초록, inverse는 증가 = 빨강
compare1, compare2 = st.columns(2)
compare1.metric(
    "고장 건수 - 기본",
    32,
    delta=5,
)
compare2.metric(
    "고장 건수 - inverse",
    32,
    delta=5,
    delta_color="inverse",
)
