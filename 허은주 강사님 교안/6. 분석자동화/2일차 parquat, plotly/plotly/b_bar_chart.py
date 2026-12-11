"""
실습 2. Bar Chart 옵션
실행: uv run python -m auto_pre_pro.practice.plotly.b_bar_chart
"""

import pandas as pd
import plotly.express as px


# 2-1. 기본 Bar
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
    title="모델별 설비 수",  # 차트 제목
)

fig.show()


# 2-2. text_auto: 막대에 값 표시
fig = px.bar(
    df,
    x="model",
    y="machine_count",
    title="모델별 설비 수",
    text_auto=True,
)
fig.show()


# 2-3. labels: 화면에 표시되는 이름만 변경 (DataFrame 열 이름은 그대로)
fig = px.bar(
    df,
    x="model",
    y="machine_count",
    title="모델별 설비 수",
    text_auto=True,
    labels={
        "model": "설비 모델",
        "machine_count": "설비 수",
    },
)
fig.show()


# 2-4. orientation: 가로 막대는 x에 값, y에 범주를 지정한다.
fig = px.bar(
    df,
    x="machine_count",  # 값
    y="model",          # 범주
    orientation="h",    # h = horizontal(가로)
    title="모델별 설비 수",
    text_auto=True,
)
fig.show()


# 2-5. category_orders: 범주 표시 순서 지정 (DataFrame 행 순서는 그대로)
fig = px.bar(
    df,
    x="model",
    y="machine_count",
    category_orders={
        "model": [
            "model4",
            "model3",
            "model2",
            "model1",
        ]
    },
    text_auto=True,
)

fig.show()


# 2-6. barmode 실습 데이터: 같은 model에 정상·점검 두 그룹이 있다.
df_group = pd.DataFrame({
    "model": ["model1", "model1", "model2", "model2"],
    "status": ["정상", "점검", "정상", "점검"],
    "count": [12, 4, 14, 3],
})


# 2-6-1. barmode 기본값(relative): 같은 model의 막대가 위로 쌓인다.
fig = px.bar(
    df_group,
    x="model",
    y="count",
    color="status",  # status별로 Trace와 범례가 만들어진다.
    text_auto=True,
)

fig.show()


# 2-6-2. barmode="group": 그룹별 막대를 나란히 배치한다.
fig = px.bar(
    df_group,
    x="model",
    y="count",
    color="status",
    barmode="group",
    text_auto=True,
)

fig.show()


# 2-7. 값이 큰 순서로 정렬
df_sort = pd.DataFrame({
    "failure": [
        "comp1",
        "comp2",
        "comp3",
        "comp4",
    ],
    "failure_count": [
        12,
        31,
        7,
        24,
    ],
})

fig = px.bar(
    df_sort,
    x="failure",
    y="failure_count",
    text_auto=True,
)

fig.update_xaxes(
    categoryorder="total descending",  # 막대 값이 큰 순서로 범주 정렬
)

fig.show()


# 2-8. 색 고정: 상태별 색을 한곳에 정해 두고 사용한다.
STATUS_COLORS = {
    "정상": "#2ca02c",
    "점검": "#ff7f0e",

}

fig = px.bar(
    df_group,
    x="model",
    y="count",
    color="status",
    barmode="group",
    color_discrete_map=STATUS_COLORS,  # 범주별 색 고정
    text_auto=True,
)

fig.show()


# 2-9. 집계 전: 같은 part가 여러 행이면 한 막대 안에 조각이 쌓인다.
raw = pd.DataFrame({
    "part": [
        "comp1",
        "comp2",
        "comp1",
        "comp2",
        "comp1",
    ],
    "count": [
        3,
        5,
        2,
        1,
        4,
    ],
})

fig = px.bar(
    raw,
    x="part",
    y="count",
    text_auto=True,
)

fig.show()


# 2-10. 집계 후: part별 합계를 먼저 계산한 뒤 막대 하나로 표시한다.
summary = (
    raw.groupby(  "part", as_index=False, )["count"] .sum()  # part별 count 합계
)

print(summary)

fig = px.bar(
    summary,
    x="part",
    y="count",
    text_auto=True,
)

fig.show()
