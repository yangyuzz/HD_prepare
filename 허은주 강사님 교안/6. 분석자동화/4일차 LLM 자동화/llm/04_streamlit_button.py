"""LLM 실습 04. 버튼으로 설명 생성
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run streamlit run src/auto_pre_pro/llm/04_streamlit_button.py
"""
import os

import pandas as pd
import plotly.express as px
import streamlit as st
from dotenv import load_dotenv
from openai import OpenAI, OpenAIError

load_dotenv()
model = os.getenv("OPENAI_MODEL", "gpt-5.4")


st.set_page_config(layout="wide")
st.title("고장 기록과 AI 설명")

# ---------------------------------------------------------
# 1. 같은 집계를 표와 차트로 표시
# ---------------------------------------------------------
summary = pd.DataFrame({
    "failure": ["comp1", "comp2", "comp3"],
    "failure_count": [2, 3, 1],
})
st.dataframe(summary, hide_index=True)
fig = px.bar(summary, x="failure", y="failure_count", text_auto=True)
st.plotly_chart(fig, width="stretch")
st.caption("설명 생성 시 위 집계표를 OpenAI API로 전달합니다.")

# ---------------------------------------------------------
# 2. 버튼을 누른 실행에서만 API 호출
# ---------------------------------------------------------
if st.button("AI 설명 생성"):
    if not os.getenv("OPENAI_API_KEY"):
        st.error(".env에 OPENAI_API_KEY를 입력하세요.")
        st.stop()

    try:
        with st.spinner("설명 생성 중"):
            client = OpenAI()
            response = client.responses.create(
                model=model,
                instructions=(
                    "한국어로 짧게 설명한다. 제공된 수치를 그대로 사용한다. "
                    "관찰된 사실과 추가 확인 사항을 구분한다. "
                    "자료에 없는 고장 원인이나 고장률을 추정하지 않는다."
                ),
                input=f"다음 집계를 세 문장으로 설명해 줘.\n{summary.to_csv(index=False)}",
            )
        st.markdown(response.output_text)
    except OpenAIError:
        st.error("요청에 실패했습니다. API 키·모델 권한·이용 한도·연결을 확인하세요.")

# ---------------------------------------------------------
# 3. 재실행 후 답변 표시 비교
# ---------------------------------------------------------
# 체크박스를 누르면 코드가 위에서부터 다시 실행된다.
# 이번에는 AI 버튼을 누르지 않았으므로 if 안의 출력이 실행되지 않는다.
st.checkbox("재실행 확인")

