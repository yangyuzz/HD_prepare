"""
실습 10-2. 차트를 만들기 전 데이터 확인
실행: uv run python -m auto_pre_pro.practice.plotly.k_check_data
"""

import pandas as pd
import plotly.express as px


def check_failure_data(df):
    """차트에 사용할 고장 집계표를 검사한다."""
    if df.empty:  # 행이 하나도 없으면 멈춘다.
        raise ValueError(
            "조회된 데이터가 없음"
        )

    required_columns = {  # 차트에 필요한 열
        "failure",
        "failure_count",
    }

    missing = (  # 필요한 열 중 DataFrame에 없는 열
        required_columns
        - set(df.columns)
    )

    if missing:
        raise ValueError(
            f"필요한 컬럼이 없음: {missing}"
        )


# 10-2-1. 정상 데이터: 검사를 통과한 뒤 차트를 만든다.
df = pd.DataFrame({
    "failure": [
        "comp1",
        "comp2",
    ],
    "failure_count": [
        10,
        5,
    ],
})

check_failure_data(df)

print("데이터 확인 완료")

fig = px.bar(
    df,
    x="failure",
    y="failure_count",
    text_auto=True,
    title="고장 유형별 발생 건수",
    labels={
        "failure": "고장 유형",
        "failure_count": "고장 건수",
    },
)

fig.show()


# 10-2-2. 빈 데이터: 아래 줄의 주석을 해제하면 ValueError가 발생한다.
empty_df = pd.DataFrame(
    columns=[
        "failure",
        "failure_count",
    ]
)

# check_failure_data(empty_df)


# 10-2-3. 필수 열 누락: 아래 줄의 주석을 해제하면 ValueError가 발생한다.
wrong_df = pd.DataFrame({
    "failure": [
        "comp1",
        "comp2",
    ],
})

# check_failure_data(wrong_df)
