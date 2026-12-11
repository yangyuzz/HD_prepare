"""
실습 5. Histogram 옵션
실행: uv run python -m auto_pre_pro.practice.plotly.e_histogram_chart
"""

import pandas as pd
import plotly.express as px


# 실습 데이터: model별 진동값 16건. 마지막 값 100은 다른 값보다 크게 떨어져 있다.
df = pd.DataFrame({
    "model": [
        "model1", "model1", "model1", "model1",
        "model1", "model1", "model1", "model1",
        "model2", "model2", "model2", "model2",
        "model2", "model2", "model2", "model2",
    ],
    "vibration": [
        38.2, 39.1, 39.4, 39.9,
        40.0, 40.2, 40.5, 40.8,
        41.1, 41.5, 42.0, 44.2,
        44.5, 45.0, 45.2, 100,
    ],
})


# 5-1. 기본 Histogram: x축은 vibration 구간, y축은 구간별 개수
fig = px.histogram(
    df,
    x="vibration",
)

fig.show()


# 5-2. nbins: 구간 수 참고값. 3, 6, 10으로 바꿔 분포 표현을 비교한다.
fig = px.histogram(
    df,
    x="vibration",
    nbins=6,
)

fig.show()


# 5-3. xbins: 구간의 시작·끝·폭을 직접 지정
fig.update_traces(
    xbins=dict(
        start=38,  # 구간 시작값
        end=47,    # 구간 끝값
        size=1,    # 구간 폭
    ),
)

fig.show()


# 5-4. color / opacity: model별 분포를 겹쳐 비교
fig = px.histogram(
    df,
    x="vibration",
    color="model",
    opacity=0.6,
    barmode="overlay",
)

fig.show()


# 5-5. marginal: Histogram 위에 Box Plot 추가
fig = px.histogram(
    df,
    x="vibration",
    color="model",
    marginal="box",
)

fig.show()


# 5-6-1. histfunc 기본값: y가 없으면 개수(count)
fig = px.histogram(
    df,
    x="model",
)

fig.show()


# 5-6-2. histfunc 기본값: y가 있으면 합계(sum)
fig = px.histogram(
    df,
    x="model",
    y="vibration",
)

fig.show()


# 5-6-3. histfunc="avg": 평균
fig = px.histogram(
    df,
    x="model",
    y="vibration",
    histfunc="avg",
)

fig.show()


# 5-7-1. 전체 16건의 분포
fig = px.histogram(
    df,
    x="vibration",
    nbins=10,
    title="전체 16건",
)

fig.show()


# 5-7-2. 표본 6건의 분포
sampled = df.sample(
    6,                # 추출할 행 수
    random_state=42,  # 다시 실행해도 같은 행이 선택되도록 고정
)

fig = px.histogram(
    sampled,
    x="vibration",
    nbins=10,
    title="표본 6건",
)

fig.show()
