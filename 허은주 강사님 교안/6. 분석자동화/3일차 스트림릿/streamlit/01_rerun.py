"""
실습 01. 스크립트 재실행 확인
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/01_rerun.py
"""

import streamlit as st

st.title("재실행 확인")

# 일반 변수는 스크립트가 다시 실행될 때마다 0으로 초기화된다.
count = 0

# 버튼은 클릭으로 시작된 실행에서만 True를 반환한다.
if st.button("증가"):
    count = count + 1

st.write("count:", count)

# text_input은 Enter를 누르거나 입력 칸 밖을 클릭해 입력을 확정할 때 재실행된다.
name = st.text_input("이름")
st.write("입력값:", name)
