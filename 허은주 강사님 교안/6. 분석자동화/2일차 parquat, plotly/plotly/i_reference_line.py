"""
실습 9. 기준선과 기준 구간
실행: uv run python -m auto_pre_pro.practice.plotly.i_reference_line
"""

import pandas as pd
import plotly.express as px


# 9-1. add_hline: 수평 기준선
df = pd.DataFrame({
    "datetime": pd.date_range(
        "2015-01-01 00:00",
        periods=8,
        freq="h",  # 1시간 간격
    ),
    "vibration": [
        39.2,
        40.1,
        41.3,
        43.2,
        44.5,
        46.2,
        43.8,
        41.5,
    ],
})

fig = px.line(
    df,
    x="datetime",
    y="vibration",
    markers=True,
    title="시간별 진동 변화",
)

fig.add_hline(
    y=45,                # 수평선을 그릴 값
    line_dash="dash",    # 파선
    line_color="red",
    annotation_text="교육용 기준 45",
    annotation_position="top right",  # 설명 위치
)

fig.show()


# 9-2. add_hrect: 39 ~ 43 구간을 색칠한다.
fig.add_hrect(
    y0=39,             # 구간 시작값
    y1=43,             # 구간 끝값
    fillcolor="green",
    opacity=0.1,       # 연하게 표시
    line_width=0,      # 테두리 없음
    annotation_text="교육용 예시 범위",
)

fig.show()


# 9-3. add_vline: 특정 시각의 수직선
fig.add_vline(
    x="2015-01-01 04:00",  # 수직선을 그릴 시각
    line_dash="dot",       # 점선
    annotation_text="정비",

)

fig.show()


# 9-4. 기준선은 Trace가 아니다.
print(len(fig.data))           # Trace 개수
print(len(fig.layout.shapes))  # layout에 추가된 도형 개수


# 9-5. 기준값 계산: 평균 ± 3×표준편차
mean_value = df["vibration"].mean()  # 평균
std_value = df["vibration"].std()    # 표준편차

upper = (
    mean_value
    + 3 * std_value
)

lower = (
    mean_value
    - 3 * std_value
)

# 9-6. 계산한 기준선 표시
fig = px.line(
    df,
    x="datetime",
    y="vibration",
    markers=True,
)

fig.add_hline(
    y=upper,  # 계산한 상한
    line_dash="dash",
    annotation_text="상한",
)

fig.add_hline(
    y=lower,  # 계산한 하한
    line_dash="dash",
    annotation_text="하한",
)

fig.show()
