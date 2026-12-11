"""
실습 8. Figure 설정과 facet
실행: uv run python -m auto_pre_pro.practice.plotly.h_figure_update
"""

import pandas as pd
import plotly.express as px


# 8-1. update_layout / update_traces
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
    x="model",
    y="machine_count",
    text_auto=True,
    template="plotly_white",  # 흰 배경 스타일
)

fig.update_layout(  # Figure 전체 설정
    title="모델별 설비 수",
    xaxis_title="설비 모델",
    yaxis_title="설비 수",
    height=500,
)

fig.update_traces(  # 막대 설정
    textposition="outside",  # 값을 막대 바깥 위쪽에 표시
)

fig.show()


# 8-2-1. 긴 범주 이름: 축 글자를 기울인다.
df_long = pd.DataFrame({
    "part": [
        "베어링 교체",
        "모터 오버홀",
        "냉각팬 청소",
        "제어보드 교체",
    ],
    "count": [
        24, 18, 31, 9,
    ],
})

fig = px.bar(
    df_long,
    x="part",
    y="count",
    text_auto=True,
)

fig.update_xaxes(
    tickangle=-45,
)

fig.show()


# 8-2-2. 날짜 축 형식과 기간 선택 막대
df_time = pd.DataFrame({
    "datetime": pd.date_range(
        "2015-01-01",
        periods=10,  # 날짜 10개
        freq="D",    # 하루 간격
    ),
    "vibration": [
        39.2, 40.1, 41.3, 43.2, 44.5,
        46.2, 43.8, 41.5, 40.9, 39.7,
    ],
})

fig = px.line(
    df_time,
    x="datetime",
    y="vibration",
    markers=True,
)

fig.update_xaxes(
    tickformat="%m-%d",        # 월-일 형식
    rangeslider_visible=True,  # 기간 선택 막대 표시
)

fig.show()


# 8-3-1. color: 한 차트 안에서 설비를 색으로 구분
df_facet = pd.DataFrame({
    "datetime": list(
        pd.date_range(
            "2015-01-01",
            periods=5,
            freq="D",
        )
    ) * 3,  # 설비 3대가 같은 날짜 5개를 사용
    "machine_id": (
        ["1"] * 5
        + ["2"] * 5
        + ["3"] * 5
    ),
    "vibration": [
        39.2, 40.1, 41.3, 43.2, 44.5,
        41.0, 41.8, 42.1, 42.9, 43.4,
        37.5, 38.1, 38.4, 39.0, 39.6,
    ],
})

fig = px.line(
    df_facet,
    x="datetime",
    y="vibration",
    color="machine_id",
    markers=True,
)

fig.show()


# 8-3-2. facet_col: 설비별 차트를 가로로 나눈다.
fig = px.line(
    df_facet,
    x="datetime",
    y="vibration",
    facet_col="machine_id",
    markers=True,
    height=400,
)

fig.show()
