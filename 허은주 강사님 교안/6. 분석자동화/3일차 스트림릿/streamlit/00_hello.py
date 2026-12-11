"""
실습 00. 첫 앱 실행
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/00_hello.py
"""

import streamlit as st

st.title("설비 대시보드")

# st.write(): 문자열, 숫자, DataFrame 등 값의 종류에 맞게 화면에 표시한다.
st.write("첫 Streamlit 앱")
