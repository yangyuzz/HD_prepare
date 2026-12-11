"""
실습 10-1. 축 범위에 따른 시각화 차이
실행: uv run python -m auto_pre_pro.practice.plotly.j_axis_check
"""

import pandas as pd
import plotly.express as px


# 10-1-1. 기본 y축: 0부터 시작한다.
df = pd.DataFrame({
    "model": [
        "model1",
        "model2",
        "model3",
    ],
    "machine_count": [
        12,
        13,
        14,
    ],
})

fig = px.bar(
    df,
    x="model",
    y="machine_count",
    text_auto=True,
    title="모델별 설비 수 - 기본 y축",
    labels={
        "model": "모델",
        "machine_count": "설비 수",
    },
)

fig.show()


# 10-1-2. y축 범위를 11 ~ 15로 지정
fig_zoom = px.bar(
    df,
    x="model",
    y="machine_count",
    text_auto=True,
    title="모델별 설비 수 - y축 11~15",
    labels={
        "model": "모델",
        "machine_count": "설비 수",
    },
)

fig_zoom.update_yaxes(
    range=[11, 15],  # y축 표시 범위
)

fig_zoom.show()
