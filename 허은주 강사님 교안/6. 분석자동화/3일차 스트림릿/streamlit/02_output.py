"""
실습 02. 화면 출력과 페이지 설정
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/02_output.py
"""

import streamlit as st

st.set_page_config(
    page_title="출력 연습",              # 브라우저 탭 제목
    page_icon=":material/bar_chart:",   # 브라우저 탭 아이콘
    layout="wide",                      # 본문을 넓게 사용
)
# st.set_page_config(page_title="출력 연습2")
st.title("설비 대시보드")

# 2-1. 제목 계층: title > header > subheader
st.header("고장 분석")
st.subheader("모델별 현황")

# 2-2. st.write(): 값의 종류를 보고 표시 방법을 정한다.
st.write("st.write는 값의 종류를 보고 알아서 표시한다")
st.write(123)

# 2-3. st.text(): Markdown 문법을 해석하지 않는다. **중요**가 그대로 표시된다.
st.text("서식 없는 텍스트 **중요**")

# 2-4. st.markdown(): Markdown 문법(굵게, 목록)을 적용한다.
st.markdown("**진동 기준 초과** 설비가 있음")

st.markdown(
    """
- 설비 1번: 정상
- 설비 2번: 경고
    """
)

# 2-5. st.code(): 코드 블록으로 표시한다. language는 문법 강조 언어다.
st.code("SELECT * FROM pdm.pdm_failures", language="sql")

# 2-6. 상태 메시지
st.success("조회 완료")
st.info("조회 기간을 선택")
st.warning("기준을 초과한 설비가 있음")
st.error("처리 실패 예시")

# 2-7. set_page_config()를 다시 호출하면 지정한 항목만 바뀐다.
# st.set_page_config(page_title="출력 연습 - 변경")
