"""
실습 3. Line Chart 옵션
실행: uv run python -m auto_pre_pro.practice.plotly.c_line_chart
"""

import pandas as pd
import plotly.express as px


# 3-1. 기본 Line: 입력 순서가 섞인 데이터를 시간순으로 정렬한 뒤 그린다.
df = pd.DataFrame({
    "datetime": pd.to_datetime([  # 문자열을 datetime 자료형으로 변환
        "2015-01-01 03:00",
        "2015-01-01 01:00",
        "2015-01-01 04:00",
        "2015-01-01 00:00",
        "2015-01-01 02:00",
    ]),
    "vibration": [
        42.4,
        40.1,
        41.3,
        39.2,
        38.7,
    ],
})

df = df.sort_values(  # 시간순 정렬. 정렬하지 않으면 선이 앞뒤로 오간다.
    "datetime"
)

fig = px.line(
    df,
    x="datetime",
    y="vibration",
    title="시간별 진동 변화",
)

fig.show()


# 3-2. markers: 실제 관측 지점을 점으로 표시
fig = px.line(
    df,
    x="datetime",
    y="vibration",
    markers=True,
    title="시간별 진동 변화",
)

fig.show()


# 3-3. color / hover_data: 설비별로 선을 나눈다.
df_multi = pd.DataFrame({
    "datetime": pd.to_datetime([
        "2015-01-01 00:00",
        "2015-01-01 01:00",
        "2015-01-01 02:00",
        "2015-01-01 00:00",
        "2015-01-01 01:00",
        "2015-01-01 02:00",
    ]),
    "machine_id": [  # 설비 번호를 범주로 사용하기 위해 문자열로 입력
        "1", "1", "1",
        "2", "2", "2",
    ],
    "vibration": [
        39.2, 40.1, 41.3,
        42.0, 43.2, 41.8,
    ],
})

fig = px.line(
    df_multi,
    x="datetime",
    y="vibration",
    color="machine_id",  # 설비별 선과 색 구분
    markers=True,
    hover_data=[
        "machine_id",    # Hover에 설비 번호 표시
    ],
)

fig.show()


# 3-3-1. Trace 개수 확인: 설비 2대이므로 Trace 2개
print(len(fig.data))


# 3-4. line_dash: 색과 선 모양으로 함께 구분
fig = px.line(
    df_multi,
    x="datetime",
    y="vibration",
    color="machine_id",
    line_dash="machine_id",
        line_dash_map={    # 설비별 선 모양 직접 지정. 생략하면 자동으로 정해진다.
        "1": "solid",      # 실선
        "2": "dash",       # 파선
    },
    markers=True,
)

fig.show()


# 3-5. hovermode: 같은 시각의 두 설비 값을 하나의 Hover(마우스 mark점위에올려보기) 상자에 표시
fig.update_layout(
    hovermode="x unified",
)

fig.show()


# 3-6-1. 결측값과 선 끊김: 02:00 행은 있지만 값이 NaN
import numpy as np

na_df = df.copy()  # 원본 df를 바꾸지 않도록 복사본 사용

na_df.loc[
    na_df["datetime"] == "2015-01-01 02:00",
    "vibration"
] = np.nan

fig = px.line(
    na_df,
    x="datetime",
    y="vibration",
    markers=True,
)

fig.show()


# 3-6-2. connectgaps=True: NaN 앞뒤 지점을 선으로 잇는다. 값을 채우지는 않는다.
fig_gap = px.line(
    na_df,
    x="datetime",
    y="vibration",
    markers=True,
    title="connectgaps=True",
)

fig_gap.update_traces(
    connectgaps=True,
)

print(fig_gap.data[0].connectgaps)

fig_gap.show()


# 3-7. 행 자체가 없는 경우: 01:00, 02:00 행을 제외한다.
gap_df = df[
    ~df["datetime"].isin(  # ~ : 조건의 반대. 지정한 시각이 아닌 행만 선택
        pd.to_datetime([
            "2015-01-01 01:00",
            "2015-01-01 02:00",
        ])
    )
]
print(gap_df)

gap_df = gap_df.sort_values(
    "datetime"
)

fig = px.line(
    gap_df,
    x="datetime",
    y="vibration",
    markers=True,
)


fig.show()
