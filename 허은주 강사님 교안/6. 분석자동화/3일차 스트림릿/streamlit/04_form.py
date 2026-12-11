"""
실습 04. form과 사이드바
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/04_form.py
"""

from datetime import date
import streamlit as st

st.set_page_config(layout="wide")
st.title("조회 조건")

# 그대로 실행하면 4-4만 실행된다.
# 4-1 ~ 4-3은 확인할 단계만 주석을 해제하고, 4-4를 포함한 나머지 단계는 주석 처리해 하나씩 실행한다.
# 같은 form key("search")를 두 번 만들면 오류가 나기 때문이다.

# =========================================================
# 4-1. form 없이 실행: 값을 바꿀 때마다 스크립트가 다시 실행된다.
# =========================================================

# model = st.selectbox("모델", ["model1", "model2"])

# period = st.date_input(
#     "조회 기간",
#     value=(date(2015, 1, 1), date(2015, 2, 1)),
# )

# # 재실행될 때마다 터미널에 출력된다.
# print("스크립트 실행됨")

# st.write("모델:", model)
# if len(period) == 2:
#     start_date, end_date = period
#     st.write("기간:", f"{start_date:%Y-%m-%d} ~ {end_date:%Y-%m-%d}")
# else:
#     st.info("시작일과 종료일을 모두 선택하세요.")


# =========================================================
# 4-2. form으로 묶기: 조회 버튼을 누를 때 한 번에 제출된다.
# =========================================================

# with st.form("search"):
#     model = st.selectbox("모델", ["model1", "model2"])

#     period = st.date_input(
#         "조회 기간",
#         value=(date(2015, 1, 1), date(2015, 2, 1)),
#     )

#     submitted = st.form_submit_button("조회")

# print("스크립트 실행됨")

# if submitted:
#     if len(period) != 2:
#         st.warning("시작일과 종료일을 모두 선택하세요.")
#     else:
#         start_date, end_date = period
#
#         st.success("조회 실행")
#         st.write("모델:", model)
#         st.write("기간:", f"{start_date:%Y-%m-%d} ~ {end_date:%Y-%m-%d}")
# else:
#     st.info("조건을 선택하고 조회 버튼을 누르기")


# =========================================================
# 4-3. form 안에 st.button(): 오류가 발생한다.
# =========================================================

# with st.form("search"):
#     model = st.selectbox("모델", ["model1", "model2"])

#     period = st.date_input(
#         "조회 기간",
#         value=(date(2015, 1, 1), date(2015, 2, 1)),
#     )

#     # form 안에서는 st.form_submit_button()만 사용할 수 있다.
#     submitted = st.button("조회")


# =========================================================
# 4-4. form을 sidebar로 옮기기: 조건은 왼쪽, 결과는 본문
# =========================================================

with st.sidebar:
    st.header("조회 조건")

    with st.form("search"):
        model = st.selectbox("모델", ["model1", "model2"])

        period = st.date_input(
            "조회 기간",
            value=(date(2015, 1, 1), date(2015, 2, 1)),
        )

        submitted = st.form_submit_button("조회")  # 클릭한 실행에서만 True

if submitted:
    if len(period) != 2:
        st.warning("시작일과 종료일을 모두 선택하세요.")
    else:
        start_date, end_date = period

        st.success("조회 실행")
        st.write("모델:", model)
        st.write("기간:", f"{start_date:%Y-%m-%d} ~ {end_date:%Y-%m-%d}")
else:
    st.info("왼쪽에서 조건을 선택하고 조회 버튼을 누르기")
