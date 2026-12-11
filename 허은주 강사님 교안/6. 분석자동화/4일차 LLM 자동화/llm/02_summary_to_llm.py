"""LLM 실습 02. 계산한 집계 전달
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run python src/auto_pre_pro/llm/02_summary_to_llm.py
"""
import os

import pandas as pd
from dotenv import load_dotenv
from openai import OpenAI

load_dotenv()
model = os.getenv("OPENAI_MODEL", "gpt-5.4")
if not os.getenv("OPENAI_API_KEY"):
    raise SystemExit(".env에 OPENAI_API_KEY를 입력하세요.")
client = OpenAI()

# ---------------------------------------------------------
# 1. 작은 고장 기록 만들기
# ---------------------------------------------------------
df = pd.DataFrame({
    "machine_id": ["1", "2", "3", "4", "5", "6"],
    "failure": ["comp1", "comp1", "comp2", "comp2", "comp2", "comp3"],
})

# ---------------------------------------------------------
# 2. 건수는 Python으로 계산
# ---------------------------------------------------------
summary = (
    df.groupby("failure", as_index=False)
    .size()
    .rename(columns={"size": "failure_count"})
)
print("LLM에 전달할 집계:")
print(summary)

# to_csv()에 파일 경로를 주지 않으면 CSV 형식의 문자열을 반환한다.
# index=False는 행 인덱스를 제외한다. 파일을 저장하는 작업이 아니다.
summary_text = summary.to_csv(index=False)

# ---------------------------------------------------------
# 3. 집계 결과를 설명하도록 요청
# ---------------------------------------------------------
response = client.responses.create(
    model=model,
    instructions=(
        "제조 데이터 분석 결과를 한국어로 설명한다. "
        "제공된 집계 수치를 그대로 사용한다. "
    ),
    input=f"다음 고장 기록 집계를 2~3 문장으로 설명해 줘.\n\n{summary_text}",

)

print("\nAI 설명:")
print(response.output_text)

