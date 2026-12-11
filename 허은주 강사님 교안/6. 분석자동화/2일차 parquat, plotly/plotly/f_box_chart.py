"""
실습 6. Box Plot 옵션
실행: uv run python -m auto_pre_pro.practice.plotly.f_box_chart
"""

import pandas as pd
import plotly.express as px


# 실습 데이터: model마다 6대, 각 model에 크게 떨어진 값이 하나씩 있다.
df = pd.DataFrame({
    "machine_id": [
        1, 2, 3, 4, 5, 6,
        7, 8, 9, 10, 11, 12,
        13, 14, 15, 16, 17, 18,
    ],
    "model": [
        "model1", "model1", "model1", "model1", "model1", "model1",
        "model2", "model2", "model2", "model2", "model2", "model2",
        "model3", "model3", "model3", "model3", "model3", "model3",
    ],
    "vibration": [
        38.2, 38.8, 39.1, 39.5, 40.1, 55.0,
        41.2, 41.5, 41.8, 42.0, 42.3, 60.0,
        37.8, 38.1, 38.5, 38.8, 39.2, 100.0,
    ],
})


# 6-1. 기본 Box: model별 중앙값과 사분위 범위 비교
fig = px.box(
    df,
    x="model",
    y="vibration",
)

fig.show()


# 6-2-1. points="outliers": 이상치 후보만 점으로 표시
fig = px.box(
    df,
    x="model",
    y="vibration",
    points="outliers",
)

fig.show()


# 6-2-2. points="all": 모든 관측값을 점으로 표시
fig = px.box(
    df,
    x="model",
    y="vibration",
    points="all",
)

fig.show()


# 6-3. color / hover_data: 점에 마우스를 올려 설비 번호 확인
df["machine_id"] = (
    df["machine_id"]
    .astype(str)  # 설비 번호를 범주로 사용하기 위해 문자열로 변환
)

fig = px.box(
    df,
    x="model",
    y="vibration",
    color="model",
    points="all",
    hover_data=[
        "machine_id",
    ],
)

fig.show()
