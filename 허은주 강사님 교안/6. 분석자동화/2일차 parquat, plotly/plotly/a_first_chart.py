"""
실습 1. 첫 차트와 Figure 구조
실행: uv run python -m auto_pre_pro.practice.plotly.a_first_chart
"""

import pandas as pd
import plotly.express as px


# 1-1. 모델별 설비 수 Bar Chart
df = pd.DataFrame({
    "model": [
        "model1",
        "model2",
        "model3",
        "model4",
    ],
    "machine_count": [
        16,
        17,
        35,
        32,
    ],
})

fig = px.bar(
    df,
    x="model",          # x축: 비교 대상(범주)
    y="machine_count",  # y축: 비교할 값
)

# fig.show()  # 브라우저에 Figure를 표시한다.
# fig.write_html("first_chart.html", auto_open=True)
# print("브라우저 실행 전", flush=True)

fig.show()

# print("브라우저 실행 후", flush=True)
# 1-2. Figure 구조 확인
print(type(fig))         # Figure 객체인지 확인한다.
print(len(fig.data))     # Figure 안의 Trace 개수
print(fig.layout.title)  # 제목 설정. 제목을 지정하지 않아 layout.Title()로 표시된다.


# 1-3. 마우스 조작 확인
# 차트에서 Hover, Zoom, Reset axes를 사용한 뒤 Trace 개수를 다시 확인한다.
print(len(fig.data))
