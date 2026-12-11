"""
실습 05. 화면 배치
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/05_layout.py
"""
import time
import streamlit as st

st.set_page_config(layout="wide")
st.title("설비 대시보드")

# 5-1. sidebar: 조회 조건·필터를 왼쪽 영역에 둔다.
with st.sidebar:
    st.header("조회 조건")
    model = st.selectbox("모델", ["model1", "model2", "model3"])
    threshold = st.slider("경고 기준", 30.0, 60.0, 45.0)  # 최솟값, 최댓값, 처음 값

# sidebar에서 고른 값은 본문에서도 사용할 수 있다.
st.write("선택한 모델:", model)
st.write("기준:", threshold)

# 5-2. columns(2): 같은 너비의 컬럼 2개
col1, col2 = st.columns(2)
with col1:
    st.subheader("왼쪽")
    st.info("차트 1 자리")
with col2:
    st.subheader("오른쪽")
    st.info("차트 2 자리")

# 5-3. columns([2, 1]): 너비 비율 2:1
wide_col, narrow_col = st.columns([2, 1])
with wide_col:
    st.info("주요 차트")
with narrow_col:
    st.info("보조 정보")

# 5-4. tabs: 탭을 열지 않아도 모든 탭 안의 코드가 실행된다.
tab1, tab2, tab3 = st.tabs(["개요", "센서", "고장"])
with tab1:
    st.write("개요 화면")
with tab2:
    st.write("센서 화면")
with tab3:
    st.write("고장 화면")
    # 탭 3을 열지 않아도 터미널에 출력된다.
    print("탭 3 코드 실행됨")

# 5-5. expander: 접었다 펼치는 영역
with st.expander("원본 데이터 보기"):
    st.write("여기에 상세 데이터")

# 5-6. container: 여러 요소를 한 영역으로 묶는다. border=True는 테두리 표시
with st.container(border=True):
    st.subheader("설비 요약")
    st.write("테두리가 있는 영역")

# 5-7. st.empty(): 자리 하나를 만들고 나중에 같은 자리의 내용을 바꾼다.
placeholder = st.empty()
placeholder.info("조회 중")
time.sleep(1)  # 조회 시간을 1초로 가정
placeholder.success("조회 완료")
