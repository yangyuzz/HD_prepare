"""
실습 10. 캐싱
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/10_cache.py
"""
import time

import pandas as pd
import streamlit as st


st.set_page_config(layout="wide")

st.title("캐싱 확인")


# 10-1. st.cache_data: 같은 인자로 다시 호출하면 함수를 실행하지 않고 저장한 결과를 돌려준다.
# ttl=10: 저장한 결과를 최대 10초 동안 사용한다. 10초가 지나면 다시 실행한다.
@st.cache_data(ttl=10)
def slow_load(days):
    # 시간이 오래 걸리는 조회·계산을 2초 대기로 대신한다.
    time.sleep(2)

    return pd.DataFrame({
        "day": range(days),
        "count": range(days),
    })


# 10-2. 함수 인자 선택: days 값이 다르면 다른 결과로 저장된다.
days = st.slider(
    "일수",
    min_value=1,
    max_value=10,
    value=5,
)


# 10-3. .clear(): 이 함수의 저장 결과를 지우고 st.rerun()으로 바로 다시 실행한다.
if st.button("캐시 지우기"):
    slow_load.clear()
    st.rerun()


# 같은 days의 저장 결과가 있으면 2초를 기다리지 않는다.
df = slow_load(days)


# 10-4. cache_data는 호출한 쪽에 복사본을 준다. 열을 추가해도 저장된 결과는 바뀌지 않는다.
df["extra"] = 1

st.dataframe(
    df,
    hide_index=True,
    height=200,
    width="stretch",
)

st.write(
    "컬럼:",
    df.columns.tolist(),
)


# 10-5. 다른 위젯을 조작해 재실행해도 days가 같으면 저장 결과를 사용한다.
show_test = st.checkbox(
    "아무 체크박스"
)

st.write(
    "체크 상태:",
    show_test,
)


# 10-6. st.cache_resource: 연결·모델처럼 계속 사용할 객체를 한 번만 만들어 재사용한다.
# 여기서는 DB에 접속하지 않는 예시 딕셔너리를 사용한다.
@st.cache_resource
def get_connection():
    print("연결 생성")  # 처음 만들 때만 터미널에 출력된다.
    return {
        "conn": "dummy"
    }


conn = get_connection()

st.write(
    "resource:",
    conn,
)
