"""
실습 03. 입력 위젯
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/03_widgets.py
"""
from datetime import date
import streamlit as st

st.set_page_config(layout="wide")
st.title("입력 위젯 연습")

# 선택에 사용할 모델 목록
models = ["model1", "model2", "model3", "model4"]

# 3-1. selectbox: 선택한 값 하나를 반환한다. 예: "model1"
model = st.selectbox(
    "설비 모델",    # 화면에 표시할 라벨
    models          # 선택할 수 있는 값 목록
)
st.write("선택한 모델:", model)

# 3-2. multiselect: 선택한 값들을 리스트로 반환한다. 예: ["model1", "model3"]
selected = st.multiselect(
    "모델 여러 개",
    models,
    default=["model1"],      # 처음 선택되어 있는 값
)
st.write("선택 목록:", selected)

# 3-3. date_input: 날짜 두 개를 튜플로 지정하면 기간을 선택한다.
period = st.date_input(
    "조회 기간",
    value=(
        date(2015, 1, 1),
        date(2015, 2, 1)
    ),
)
st.write("period:", period)
st.write("길이:", len(period))

# 시작일만 고른 순간에는 날짜가 1개이므로, 2개가 될 때까지 아래 코드를 실행하지 않는다.
if len(period) != 2:
    st.info("종료일을 선택")
    st.stop()  # 현재 실행을 여기서 멈춘다.

start_date, end_date = period
st.write("시작:", start_date)
st.write("종료:", end_date)

# 3-4. slider: 30.0 ~ 60.0 범위에서 0.5 간격으로 값을 고른다.
threshold = st.slider(
    "경고 기준 진동",
    min_value=30.0,
    max_value=60.0,
    value=45.0,   # 처음 값
    step=0.5,     # 이동 간격
)
st.write("기준:", threshold)

# 3-5. checkbox: 체크하면 True, 해제하면 False
show_detail = st.checkbox("상세 보기")
if show_detail:
    st.info("상세 영역")

# 3-6. radio: 선택한 값 하나를 반환한다. horizontal=True는 가로 배치
chart_type = st.radio(
    "차트 종류",
    ["Bar", "Line"],
    horizontal=True,
)
st.write("선택:", chart_type)

# 3-7. button: 클릭으로 시작된 실행에서만 True
if st.button("조회"):
    st.success("조회 완료")

# 3-8. key: 라벨과 옵션이 같은 위젯 두 개를 서로 다른 위젯으로 구분한다.
st.selectbox(
    "모델",
    models,
    key="model_a"
)
st.selectbox(
    "모델",
    models,
    key="model_b"
)

# 3-9. key를 지정한 위젯의 값은 st.session_state[key]로 읽을 수 있다.
st.write(
    "model_a:",
    st.session_state["model_a"]
)
st.write(
    "model_b:",
    st.session_state["model_b"]
)
