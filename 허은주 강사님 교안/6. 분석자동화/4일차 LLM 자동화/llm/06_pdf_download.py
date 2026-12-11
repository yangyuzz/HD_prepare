"""LLM 실습 06. PDF 다운로드
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run streamlit run src/auto_pre_pro/llm/06_pdf_download.py
"""
import os

# PDF를 만드는 라이브러리를 가져온다.
# 설치: uv add fpdf2
# 설치 이름은 fpdf2, import 이름은 fpdf이다.
from fpdf import FPDF

import pandas as pd
import plotly.express as px
import streamlit as st
from dotenv import load_dotenv
from openai import OpenAI, OpenAIError
from auto_pre_pro.core.paths import PACKAGE_DIR


load_dotenv()
model = os.getenv("OPENAI_MODEL", "gpt-5.4")
st.set_page_config(layout="wide")
st.title("분석 설명 생성과 다운로드")

# ---------------------------------------------------------
# 1. 집계와 표시
# ---------------------------------------------------------
summary = pd.DataFrame({
    "failure": ["comp1", "comp2", "comp3"],
    "failure_count": [2, 3, 1],
})
summary_text = summary.to_csv(index=False)
st.dataframe(summary, hide_index=True)
st.plotly_chart(
    px.bar(summary, x="failure", y="failure_count", text_auto=True),
    width="stretch",
)

# ---------------------------------------------------------
# 2. 형식을 고른 뒤 제출
# ---------------------------------------------------------
with st.form("report_form"):
    style = st.selectbox("설명 형식", ["세 문장 요약", "관찰과 추가 확인 사항"])
    submitted = st.form_submit_button("AI 설명 생성")

st.caption("생성 버튼을 누르면 집계표와 설명 요청이 OpenAI API로 전달됩니다.")

# ---------------------------------------------------------
# 3. 새 답변 생성
# ---------------------------------------------------------
if submitted:
    # 새 요청이 실패했을 때 이전 답변이 새 답변처럼 남지 않게 한다.
    st.session_state.pop("llm_report", None)

    if not os.getenv("OPENAI_API_KEY"):
        st.error(".env에 OPENAI_API_KEY를 입력하세요.")
        st.stop()

    if style == "세 문장 요약":
        request = "다음 고장 기록 집계를 세 문장으로 요약해 줘."
    else:
        request = "관찰된 사실 두 가지와 추가 확인 사항 두 가지를 제목으로 나누어 작성해 줘."

    try:
        with st.spinner("설명 생성 중"):
            client = OpenAI(timeout=60.0, max_retries=0)
            response = client.responses.create(
                model=model,
                instructions=(
                    "한국어로 답한다. 제공된 수치를 그대로 사용한다. "
                    "고장 건수는 고장률이 아니다. "
                    "자료에 없는 원인을 확정하지 않는다."
                ),
                input=f"{request}\n\n집계 데이터:\n{summary_text}",
            )
        if response.status != "completed" or not response.output_text.strip():
            st.error("완성된 답변을 받지 못했습니다. 다시 생성하세요.")
            st.stop()

        # 텍스트와 생성 기준을 함께 저장한다.
        st.session_state["llm_report"] = {
            "text": response.output_text,
            "style": style,
            "model": model,
            "data": summary_text,
        }
    except OpenAIError:
        st.error("요청에 실패했습니다. API 키·모델 권한·이용 한도·연결을 확인하세요.")

# ---------------------------------------------------------
# 4. 저장된 결과 표시
# ---------------------------------------------------------
# 이 코드는 if submitted 바깥에 있으므로 다른 재실행에서도 실행된다.
if "llm_report" in st.session_state:
    report = st.session_state["llm_report"]
    st.subheader("AI 설명")
    st.caption(f"생성 기준: {report['style']} / {report['model']}")
    st.markdown(report["text"])
    st.caption("생성된 설명의 수치와 해석을 위 집계표와 대조하세요.")

    # ---------------------------------------------------------
    # 5. 한글 글꼴로 PDF를 만든다.
    # https://py-pdf.github.io/fpdf2/UsageInWebAPI.html#streamlit
    # ---------------------------------------------------------
    # PDF 문서를 만들고 페이지를 추가한다.
    pdf = FPDF()
    pdf.add_page()

    # 한글 PDF를 만들려면 한글을 지원하는 글꼴이 필요하다.
    # Korean은 코드에서 사용할 글꼴 이름이다.
    font_path = PACKAGE_DIR / "assets" / "NanumGothic.ttf"
    pdf.add_font("Korean", fname=str(font_path))
    pdf.set_font("Korean", size=11)

    # PDF에 넣을 내용을 여러 줄의 문자열로 만든다.
    # 문자열 안의 들여쓰기도 저장되므로 내용은 왼쪽에 붙인다.
    # Markdown 문법(#, ** 등)은 서식으로 변환하지 않고 그대로 표시한다.
    document = f"""고장 기록 분석 설명

모델: {report['model']}
형식: {report['style']}

집계 데이터
{report['data']}

AI 설명
{report['text']}
"""

    # 긴 문장을 자동으로 줄바꿈해서 넣는다.
    # w=0: 남은 가로 공간 사용
    # h=7: 한 줄의 높이를 7mm로 지정
    # 내용이 길면 자동으로 다음 페이지에 이어 쓴다.
    pdf.multi_cell(w=0, h=7, text=document)

    # output()은 완성된 PDF 데이터를 반환한다.
    # bytes()로 변환해 다운로드 버튼에 전달한다.
    # 파일 이름만 바꾸는 것이 아니라 FPDF로 실제 PDF를 만든 것이다.
    # 비트(bit)는 0 또는 1을 나타내는 데이터의 최소 단위이다.
    # 바이트(byte)는 8개의 비트로 구성된 단위이다.
    # bytes는 여러 바이트로 이루어진 이진 데이터를 다루는 Python 자료형이다.
    st.download_button(
        "PDF 다운로드",
        data=bytes(pdf.output()),
        file_name="failure_summary.pdf",
        mime="application/pdf",
        on_click="ignore",  # 다운로드 클릭으로 앱을 재실행하지 않는다.
    )
    # PDF 생성과 다운로드 준비를 마친다.



