"""
실습 15. 필요한 영역만 다시 실행
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/15_fragment.py
"""
import streamlit as st

st.title("부분 재실행")

# 15-1. 전체 실행 횟수: 스크립트 전체가 실행될 때마다 1씩 늘어난다.
# get("키", 0): 키가 없으면 0을 사용한다.
st.session_state["lesson19_full"] = st.session_state.get("lesson19_full", 0) + 1
st.write("전체 실행:", st.session_state["lesson19_full"])

# 15-2. fragment 밖의 버튼: 전체 스크립트를 다시 실행한다.
st.button("전체 재실행")


# 15-3. @st.fragment: 아래 함수를 부분 실행 영역으로 지정한다.
# 함수 안의 위젯을 조작하면 이 함수만 다시 실행된다.
@st.fragment
def detail():
    st.session_state["lesson19_part"] = st.session_state.get("lesson19_part", 0) + 1
    st.button("부분 재실행")
    st.write("부분 실행:", st.session_state["lesson19_part"])


# 15-4. 함수를 호출해야 화면에 표시된다. 전체 실행 때도 호출되므로 부분 실행 횟수가 늘어난다.
detail()
