"""
실습 11. session_state와 실행 흐름
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/11_session_state.py
"""
import pandas as pd
import plotly.express as px
import streamlit as st


st.set_page_config(
    page_title="상태 유지 확인",
    layout="wide",
)

st.title("상태 유지 확인")


# 11-1. 카운터: 키가 없을 때만 0으로 초기화하므로 재실행해도 값이 누적된다.
if "count" not in st.session_state:
    st.session_state["count"] = 0

if st.button("증가"):
    st.session_state["count"] += 1

st.write(
    "count:",
    st.session_state["count"],
)


# 11-2. key를 지정한 위젯의 값은 st.session_state["model"]에 저장된다.
models = [
    "model1",
    "model2",
    "model3",
]

st.selectbox(
    "모델",
    models,
    key="model",
)

st.write(
    "session_state model:",
    st.session_state["model"],
)


# 11-3. 차트 선택 결과 유지
df = pd.DataFrame({
    "machine_id": [
        "1", "2", "3", "4", "5", "6"
    ],
    "failure": [
        "comp1", "comp1",
        "comp2", "comp2", "comp2",
        "comp3",
    ],
    "vibration": [
        39.2, 44.8,
        41.3, 46.2, 43.1,
        38.7,
    ],
})

# 고장 유형별 건수: comp1 2, comp2 3, comp3 1
summary = (
    df
    .groupby(
        "failure",
        as_index=False,
    )
    .size()
    .rename(
        columns={
            "size": "failure_count"
        }
    )
)

fig = px.bar(
    summary,
    x="failure",
    y="failure_count",
    text_auto=True,
)

# 차트의 선택 상태는 코드에서 바꿀 수 없다.
# 초기화할 때 차트 key를 새로 만들기 위해 번호(epoch)를 관리한다. 예: failure_chart_0 → failure_chart_1
if "lesson11_epoch" not in st.session_state:
    st.session_state["lesson11_epoch"] = 0

event = st.plotly_chart(
    fig,
    width="stretch",
    key=(
        f"failure_chart_"
        f"{st.session_state['lesson11_epoch']}"
    ),
    on_select="rerun",
)

# 선택한 막대가 있으면 그 x 값을 picked에 저장한다.
if event.selection["points"]:
    st.session_state["picked"] = (
        event.selection["points"][0]["x"]
    )

# get(): 키가 없으면 None을 돌려준다.
picked = st.session_state.get("picked")

if picked:
    st.subheader(
        f"{picked} 상세"
    )

    detail_df = df[
        df["failure"] == picked
    ]

    st.dataframe(
        detail_df,
        hide_index=True,
        width="stretch",
    )
else:
    st.info(
        "차트에서 고장 유형을 선택"
    )


# 11-4. 다른 위젯을 조작해 재실행해도 picked가 유지되는지 확인한다.
st.checkbox(
    "아무 체크박스"
)


# 11-5. 현재 session_state에 저장된 값 전체
st.subheader(
    "현재 session_state"
)

st.write(
    st.session_state
)


# 11-6. 초기화: on_click에 지정한 함수(callback)는 버튼을 누른 뒤 재실행보다 먼저 실행된다.
def reset_lesson11():
    # 저장한 값 삭제. pop(키, None)은 키가 없어도 오류를 내지 않는다.
    for state_key in [
        "count",
        "model",
        "picked",
    ]:
        st.session_state.pop(
            state_key,
            None,
        )

    # 차트 key 번호를 바꿔 선택 상태가 없는 새 차트로 만든다.
    st.session_state["lesson11_epoch"] += 1


st.button(
    "초기화",
    on_click=reset_lesson11,
)


st.divider()


# 11-7. st.stop(): 이름이 비어 있으면 안내 후 아래 코드를 실행하지 않는다.
name = st.text_input(
    "이름"
)

if not name:
    st.info(
        "이름을 입력하면 아래 성공 메시지가 표시됨"
    )
    st.stop()

st.success(
    f"{name}님 환영합니다"
)
