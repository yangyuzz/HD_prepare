"""LLM 실습 07. 차트와 PDF 다운로드
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run streamlit run src/auto_pre_pro/llm/07_chart_pdf_download.py
"""
import os

# PDF 생성 라이브러리 (06번과 동일)
# 설치: uv add fpdf2 kaleido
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
# 차트를 fig에 담아 화면 표시와 PNG 변환에 함께 사용한다.
fig = px.bar(
    summary,
    x="failure",
    y="failure_count",
    text_auto=True,
)

# 화면과 저장 이미지에 사용할 막대 색을 직접 지정한다.
fig.update_traces(marker_color="#4C78A8")
# Figure에 지정한 테마와 색을 사용한다.
st.plotly_chart(fig, width="stretch", theme=None)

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
    st.session_state.pop("chart_pdf_report", None)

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
                    "자료에 없는 원인을 확정하지 않는다. "
                    "마크다운 기호와 이모지 없이 일반 텍스트로 작성한다."
                ),
                input=f"{request}\n\n집계 데이터:\n{summary_text}",
            )
        if response.status != "completed" or not response.output_text.strip():
            st.error("완성된 답변을 받지 못했습니다. 다시 생성하세요.")
            st.stop()

        # 텍스트와 생성 기준을 함께 저장한다.
        st.session_state["chart_pdf_report"] = {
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
if "chart_pdf_report" in st.session_state:
    report = st.session_state["chart_pdf_report"]
    st.subheader("AI 설명")
    st.caption(f"생성 기준: {report['style']} / {report['model']}")
    st.markdown(report["text"])
    st.caption("생성된 설명의 수치와 해석을 위 집계표와 대조하세요.")

    # ---------------------------------------------------------
    # 5. Plotly 차트를 PNG 파일로 저장한다.
    # ---------------------------------------------------------
    # 추가 설치: uv add kaleido
    # Kaleido는 Plotly 차트를 이미지로 변환하는 라이브러리이다.
    # Chrome도 필요하다. Chrome을 찾지 못하면 다음 명령으로 설치한다.
    # uv run plotly_get_chrome
    # Kaleido 1.x에는 Plotly 6.1.1 이상이 필요하다.
    # 버전 오류가 나면: uv add "plotly>=6.1.1"
    #
    # 실행 명령을 입력한 폴더에 PNG 파일을 저장한다.
    # 같은 이름의 파일이 있으면 덮어쓴다.
    # scale=2: 기본 크기의 두 배 해상도로 저장한다.
    file_name = "고장유형_막대차트.png"
    fig.write_image(file_name, width=1000, height=500, scale=2)

    # 저장한 PNG를 브라우저에서 다운로드할 수 있게 한다.
    # rb: 이미지 파일을 이진 데이터로 읽는 모드
    # with를 벗어나면 파일은 자동으로 닫힌다.
    with open(file_name, "rb") as image_file:
        st.download_button(
            "차트 PNG 다운로드",
            data=image_file.read(),
            file_name=file_name,
            mime="image/png",
            on_click="ignore",
        )

    # ---------------------------------------------------------
    # 6. PDF를 집계 데이터 → 차트 → AI 설명 순서로 만든다.
    # ---------------------------------------------------------
    pdf = FPDF()
    pdf.add_page()

    # 06번과 동일하게 프로젝트의 한글 글꼴을 사용한다.
    font_path = PACKAGE_DIR / "assets" / "NanumGothic.ttf"
    pdf.add_font("Korean", fname=str(font_path))
    pdf.set_font("Korean", size=11)

    # 차트를 중간에 넣기 위해 문서를 앞부분과 AI 설명으로 나눈다.
    document = f"""고장 기록 분석 설명

모델: {report['model']}
형식: {report['style']}

집계 데이터
{report['data']}
"""
    # 문단 출력 후 커서를 왼쪽과 다음 줄로 이동한다.
    # 다음 이미지와 문단도 왼쪽 여백에서 시작하도록 지정한다.
    pdf.multi_cell(
        w=0, h=7, text=document, new_x="LMARGIN", new_y="NEXT",
    )
    pdf.ln(4)  # 세로로 4mm의 빈 공간을 넣는다.

    # 앞에서 저장한 PNG 파일의 이름을 전달한다.
    # pdf.image(): PDF 문서에 이미지를 넣는다.
    # pdf.epw: 페이지 너비에서 좌우 여백을 뺀 실제 사용 가능 너비
    # 높이는 이미지 비율에 맞춰 자동으로 정해진다.
    # y를 생략하면 현재 위치에 넣고 커서를 이미지 아래로 이동한다.
    pdf.image(file_name, w=pdf.epw)
    pdf.ln(6)

    # 차트 아래에 저장된 AI 설명을 넣는다.
    # 내용이 길면 자동으로 다음 페이지에 이어 쓴다.
    pdf.multi_cell(
        w=0, h=7, text=f"AI 설명\n{report['text']}",
        new_x="LMARGIN", new_y="NEXT",
    )

    # output()이 반환하는 bytearray를 다운로드에 사용할 bytes로 바꾼다.
    pdf_data = bytes(pdf.output())
    st.download_button(
        "차트 포함 PDF 다운로드",
        data=pdf_data,
        file_name="failure_chart_report.pdf",
        mime="application/pdf",
        on_click="ignore",
    )


