"""LLM 실습 01. 첫 API 요청
실행 위치: pyproject.toml이 있는 프로젝트 루트
실행: uv run python src/auto_pre_pro/llm/01_first_request.py
"""
import os

from dotenv import load_dotenv
from openai import OpenAI

# ---------------------------------------------------------
# 1. .env 설정 읽기
# ---------------------------------------------------------
# 현재 파일이 있는 폴더 또는 상위 폴더의 .env를 읽는다.
# API 키는 출력하지 않는다.
load_dotenv()
model = os.getenv("OPENAI_MODEL", "gpt-5.4")

if not os.getenv("OPENAI_API_KEY"):
    raise SystemExit(".env에 OPENAI_API_KEY를 입력하세요.")

# OpenAI()가 OPENAI_API_KEY 환경변수를 읽는다.
client = OpenAI()

# ---------------------------------------------------------
# 2. 질문 보내기
# ---------------------------------------------------------
# model: 사용할 모델 / input: 모델에 전달할 질문
# 이 줄을 실행할 때 API 요청이 발생한다.
response = client.responses.create(
    model=model,
    input="제조 센서 데이터의 결측치를 확인해야 하는 이유를 한국어 두 문장으로 설명해 줘.",
)

# ---------------------------------------------------------
# 3. 답변 출력
# ---------------------------------------------------------
# response에는 응답 정보가 들어 있고 output_text는 답변 텍스트이다.
print(response.output_text)

