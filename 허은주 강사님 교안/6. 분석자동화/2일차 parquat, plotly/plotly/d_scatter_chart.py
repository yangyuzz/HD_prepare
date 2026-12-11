"""
실습 4. Scatter Plot 옵션
실행: uv run python -m auto_pre_pro.practice.plotly.d_scatter_chart
준비: 4-8 추세선 예제에 statsmodels가 필요하다. (uv add statsmodels)
"""

import pandas as pd
import plotly.express as px


# 실습 데이터 준비
df = pd.DataFrame({
    "machine_id": [  # 설비 번호
        1, 1, 1,
        2, 2, 2,
    ],
    "model": [
        "model1", "model1", "model1",
        "model2", "model2", "model2",
    ],
    "rotate": [
        430, 445, 438,
        460, 472, 455,
    ],
    "vibration": [
        39.2, 40.1, 38.7,
        42.1, 43.0, 41.8,
    ],
    "pressure": [
        100.1, 101.2, 70.0,
        102.3, 103.1, 101.8,
    ],
})

df["machine_id"] = (
    df["machine_id"]
    .astype(str)  # 설비 번호를 수치가 아닌 범주로 사용하기 위해 문자열로 변환
)

print(df.dtypes)  # 열별 자료형 확인


# 4-1. 기본 Scatter: 한 행이 점 하나
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
)

fig.show()


# 4-2. color / hover_data
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    color="machine_id",  # 문자열 열이므로 범주별 색과 범례
    hover_data=[
        "machine_id",
        "model",
    ],
    title="회전수와 진동의 관계",
)

fig.show()


# 4-3. symbol: 색과 점 모양으로 함께 구분
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    color="model",
    symbol="model",
    hover_data=[
        "machine_id",
    ],
)

fig.show()


# 4-4. size: pressure 값이 클수록 점이 크다.
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    color="model",
    size="pressure",
    hover_data=[
        "machine_id",
        "pressure",
    ],
)

fig.show()


# 4-5. opacity: 점을 반투명하게 표시
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    color="model",
    opacity=0.6,
)

fig.show()


# 4-6. Hover 숫자 형식
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    color="model",
    hover_name="machine_id",  # Hover 맨 위에 굵게 표시
    hover_data={
        "vibration": ":.2f",  # 소수점 둘째 자리
        "pressure": ":.1f",   # 소수점 첫째 자리
        "model": False,       # Hover에서 숨김
    },
)

fig.show()


# 4-7. 상관계수
corr = df["rotate"].corr(  # 피어슨 상관계수
    df["vibration"]
)

print(
    "상관계수:",
    round(corr, 3),  # 소수점 셋째 자리까지 출력
)


# 4-8. trendline="ols": 선형 회귀 추세선
fig = px.scatter(
    df,
    x="rotate",
    y="vibration",
    trendline="ols",
)

fig.show()
