"""LLM 실습 03. 요청 문구와 출력 형식
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run python src/auto_pre_pro/llm/03_prompt_format.py
"""
import os

from dotenv import load_dotenv
from openai import OpenAI

load_dotenv()
model = os.getenv("OPENAI_MODEL", "gpt-5.4")
if not os.getenv("OPENAI_API_KEY"):
    raise SystemExit(".env에 OPENAI_API_KEY를 입력하세요.")
client = OpenAI()

# ---------------------------------------------------------
# 1. 같은 집계 사용
# ---------------------------------------------------------
summary_text = """failure,failure_count
comp1,2
comp2,3
comp3,1
"""

# ---------------------------------------------------------
# 2. 사용할 요청 선택
# ---------------------------------------------------------
# 먼저 1로 실행하고, 2로 바꿔 다시 실행한다.
# 한 번 실행할 때 선택한 요청 하나만 보낸다.
prompt_number = 1

prompts = {
    1: "이 고장 기록 집계를 설명해 줘.",
    2: (
        "다음 두 제목으로 작성해 줘.\n"
        "1. 관찰된 사실: 집계에서 확인한 내용 두 가지\n"
        "2. 추가 확인 사항: 원인 분석에 필요한 자료 두 가지\n"
        "각 항목은 짧은 한 문장으로 작성하고, "
        "서론이나 마무리 제안은 넣지 마."
    ),
    3: (
        # 역할과 설명할 대상을 지정한다.
        "당신은 제조 데이터 분석 담당자입니다. "
        "데이터 분석을 모르는 현장 담당자에게 설명해 주세요.\n"
        "다음 두 제목으로 작성해 줘.\n"
        "1. 관찰된 사실: 집계에서 확인한 내용 두 가지\n"
        "2. 추가 확인 사항: 원인 분석에 필요한 자료 두 가지\n"
        "각 항목은 짧은 한 문장으로 작성하고, "
        "서론이나 마무리 제안은 넣지 마."
    ),
}

# ---------------------------------------------------------
# 3. 형식을 지정해 요청
# ---------------------------------------------------------
response = client.responses.create(
    model=model,
    instructions=(
        "한국어로 답한다. 제공된 수치를 그대로 사용한다. "
        "관찰된 사실과 추가 확인 사항을 구분한다. "
        "집계만으로 고장 원인이나 고장률을 확정하지 않는다."
    ),
    input=f"{prompts[prompt_number]}\n\n집계 데이터:\n{summary_text}",
)
print(response.output_text)

