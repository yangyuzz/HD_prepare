"""LLM 실습 05. 결과 유지와 Markdown 다운로드
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run streamlit run src/auto_pre_pro/llm/05_result_download.py
"""
import os

import pandas as pd
import plotly.express as px
import streamlit as st
from dotenv import load_dotenv
from openai import OpenAI, OpenAIError

# .env 파일의 설정을 환경변수로 불러온다.
load_dotenv()

# 사용할 모델을 읽는다. 설정이 없으면 "gpt-5.4"를 사용한다.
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

# 집계표를 AI에 전달할 CSV 형식의 문자열로 변환한다.
# index=False: 행 번호를 제외한다.
# 파일로 저장하는 것이 아니라 텍스트를 만드는 코드이다.
summary_text = summary.to_csv(index=False)

st.dataframe(summary, hide_index=True)

st.plotly_chart(
    px.bar(
        summary,
        x="failure",
        y="failure_count",
        text_auto=True,  # 막대에 건수를 표시한다.
    ),
    width="stretch",
)


# ---------------------------------------------------------
# 2. 형식을 고른 뒤 제출
# ---------------------------------------------------------
# form으로 묶으면 형식을 바꾸는 것만으로 제출되지 않는다.
# 제출 버튼을 눌렀을 때 입력값이 한 번에 전달된다.
with st.form("report_form"):
    style = st.selectbox(
        "설명 형식",
        ["세 문장 요약", "관찰과 추가 확인 사항"],
    )

    # 제출 버튼을 눌러 실행된 경우에만 True가 된다.
    submitted = st.form_submit_button("AI 설명 생성")

st.caption(
    "생성 버튼을 누르면 집계표와 설명 요청이 OpenAI API로 전달됩니다."
)


# ---------------------------------------------------------
# 3. 새 답변 생성
# ---------------------------------------------------------
# 제출 버튼을 눌렀을 때만 AI를 호출한다.
# 체크박스를 눌러 재실행된 경우에는 이 부분을 실행하지 않는다.
if submitted:

    # 새 요청을 시작하기 전에 이전 결과를 삭제한다.
    # 요청이 실패했는데 이전 답변이 남아 있는 상황을 방지한다.
    # pop(..., None): 삭제할 값이 없어도 오류가 나지 않는다.
    st.session_state.pop("llm_report", None)

    # API 키가 없으면 안내 문구를 표시하고 실행을 중단한다.
    if not os.getenv("OPENAI_API_KEY"):
        st.error(".env에 OPENAI_API_KEY를 입력하세요.")
        st.stop()

    # 선택한 형식에 맞게 요청 문장을 만든다.
    if style == "세 문장 요약":
        request = "다음 고장 기록 집계를 세 문장으로 요약해 줘."
    else:
        request = (
            "관찰된 사실 두 가지와 추가 확인 사항 두 가지를 "
            "제목으로 나누어 작성해 줘."
        )

    # try 안에서 API 관련 오류가 발생하면 아래 except에서 처리한다.
    try:
        # 응답을 기다리는 동안 로딩 표시를 보여준다.
        with st.spinner("설명 생성 중"):

            # API 호출에 사용할 객체를 만든다.
            # API 키는 OPENAI_API_KEY 환경변수에서 자동으로 읽는다.
            # timeout=60.0: 요청 제한 시간을 60초로 설정한다.
            # max_retries=0: 요청 실패 시 자동 재시도를 하지 않는다.
            client = OpenAI(timeout=60.0, max_retries=0)

            response = client.responses.create(
                model=model,

                # AI가 답변할 때 따를 공통 지침이다.
                instructions=(
                    "한국어로 답한다. 제공된 수치를 그대로 사용한다. "
                    "고장 건수는 고장률이 아니다. "
                    "자료에 없는 원인을 확정하지 않는다."
                ),

                # 요청 문장과 집계 데이터를 함께 보낸다.
                # f 문자열은 {...} 자리에 변수 값을 넣는다.
                # \n은 줄바꿈을 뜻한다.
                input=f"{request}\n\n집계 데이터:\n{summary_text}",
            )

        # status: 응답 처리 상태
        # output_text: AI가 생성한 답변 문자열
        # strip(): 문자열 앞뒤의 공백과 줄바꿈 제거
        #
        # 응답이 완료되지 않았거나 답변이 비어 있으면 저장하지 않는다.
        if (
            response.status != "completed"
            or not response.output_text.strip()
        ):
            st.error("완성된 답변을 받지 못했습니다. 다시 생성하세요.")
            st.stop()

        # 답변과 생성 기준을 딕셔너리로 묶어 저장한다.
        # Session State에 저장하면 같은 세션의 재실행에서도 유지된다.
        # 브라우저 새로고침까지 보장하는 영구 파일 저장은 아니다.
        st.session_state["llm_report"] = {
            "text": response.output_text,  # 생성된 설명
            "style": style,                # 선택한 설명 형식
            "model": model,                # 사용한 모델
            "data": summary_text,          # 전달한 집계 데이터
        }

    # API 키, 연결, 이용 한도 등 OpenAI API 관련 오류를 처리한다.
    except OpenAIError:
        st.error(
            "요청에 실패했습니다. "
            "API 키·모델 권한·이용 한도·연결을 확인하세요."
        )


# ---------------------------------------------------------
# 4. 저장된 결과 표시
# ---------------------------------------------------------
# 출력 코드를 if submitted 바깥에 둔다.
# 다른 위젯으로 재실행되어도 저장된 결과가 있으면 다시 표시한다.
if "llm_report" in st.session_state:

    # 저장된 결과를 report라는 변수로 가져온다.
    report = st.session_state["llm_report"]

    st.subheader("AI 설명")

    # 실제 답변을 생성할 때 사용한 형식과 모델을 표시한다.
    st.caption(
        f"생성 기준: {report['style']} / {report['model']}"
    )

    # 답변에 포함된 제목, 목록 등을 Markdown 형식으로 표시한다.
    st.markdown(report["text"])

    st.caption(
        "생성된 설명의 수치와 해석을 위 집계표와 대조하세요."
    )


    # ---------------------------------------------------------
    # 5. 다운로드할 문서 만들기
    # ---------------------------------------------------------
    # 삼중 따옴표를 사용하면 여러 줄의 문자열을 작성할 수 있다.
    # {...} 자리에 저장된 모델, 형식, 데이터, 답변을 넣는다.
    # Markdown에서 #은 큰 제목, ##은 하위 제목이다.
    #
    # 이 단계에서는 문서 내용이 담긴 문자열만 만든다.
    # 실제 파일을 서버에 저장하는 것은 아니다.
    #
    # 문자열 안의 들여쓰기도 문서에 포함되므로
    # 아래 문서 내용은 왼쪽에 붙여 작성한다.
    document = f"""# 고장 기록 분석 설명

모델: {report['model']}
형식: {report['style']}

## 집계 데이터

{report['data']}

## AI 설명

{report['text']}
"""

    # ---------------------------------------------------------
    # 6. 다운로드 버튼
    # ---------------------------------------------------------
    # st.download_button(): 전달한 내용을 다운로드하는 기본 버튼
    # 서버에 파일을 미리 저장하는 코드를 작성할 필요는 없다.
    #
    # 제공할 수 있는 파일 예
    # - TXT: 일반 문자열
    # - MD: Markdown 형식의 문자열
    # - CSV: DataFrame을 to_csv()로 변환한 문자열
    # - JSON: JSON 형식의 문자열


    st.download_button(
        "설명 다운로드",

        # 문서 문자열을 UTF-8 바이트로 변환한다.
        # PDF로 변환하는 기능은 아니다.
        data=document.encode("utf-8"),

        # 사용자가 다운로드할 파일의 이름이다.
        file_name="failure_summary.md",

        # 전달하는 내용이 Markdown 문서임을 알려준다.
        # mime도 파일 내용을 변환하지는 않는다.
        mime="text/markdown",

        # 다운로드 버튼을 눌러도 앱을 재실행하지 않는다.
        on_click="ignore",
    )

    # 버튼을 누르면 브라우저가 파일을 다운로드한다.
    # 저장 위치는 브라우저 설정을 따른다.
    # 저장된 답변을 사용하므로 AI에 다시 요청하지 않는다.




