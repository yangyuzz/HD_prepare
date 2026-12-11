"""
실습 7. ID를 범주로 처리
실행: uv run python -m auto_pre_pro.practice.plotly.g_category_id
"""

import pandas as pd
import plotly.express as px


# 7-1. 숫자 상태로 color 지정: 연속 색상 막대가 표시된다.
df = pd.DataFrame({
    "machine_id": [
        1, 2, 3, 4, 5,
    ],
    "failure_count": [
        5, 3, 8, 2, 6,
    ],
})

fig = px.bar(
    df,
    x="machine_id",
    y="failure_count",
    color="machine_id",
    text_auto=True,
)

fig.show()


# 7-2. 문자열로 변환: 설비별 색과 범례가 표시된다.
df["machine_id"] = (
    df["machine_id"]
    .astype(str)  # 설비 번호를 범주로 사용하기 위해 문자열로 변환
)

fig = px.bar(
    df,
    x="machine_id",
    y="failure_count",
    color="machine_id",
    text_auto=True,
    labels={
        "machine_id": "설비 번호",
        "failure_count": "고장 건수",
    },
)

fig.show()


# 7-3. 문자열로 바꾼 뒤 정렬하면 글자 순서로 정렬된다.
df2 = pd.DataFrame({
    "machine_id": [
        1, 2, 3, 10, 11, 20,
    ],
    "failure_count": [
        5, 3, 8, 2, 6, 4,
    ],
})

df2["machine_id"] = (
    df2["machine_id"]
    .astype(str)
)
df2 = df2.sort_values("machine_id")  # 문자열 기준 정렬

print(
    df2.to_string(index=False)  # 행 번호 없이 출력
)


fig = px.bar(
    df2,
    x="machine_id",
    y="failure_count",
    text_auto=True,
)

fig.show()


# 7-4. category_orders로 표시 순서 직접 지정
fig = px.bar(
    df2,
    x="machine_id",
    y="failure_count",
    category_orders={
        "machine_id": [
            "1", "2", "3",
            "10", "11", "20",
        ]
    },
    text_auto=True,
)
fig.show()


# 7-5. zfill로 자릿수 맞추기
df2 = pd.DataFrame({
    "machine_id": [
        1, 2, 3, 10, 11, 20,
    ],
    "failure_count": [
        5, 3, 8, 2, 6, 4,
    ],
})
df2 = df2.sort_values("machine_id")  # 숫자 기준 정렬


df2["machine_id"] = (
    df2["machine_id"]
    .astype(str)
    .str.zfill(3)  # 3자리로 맞추고 앞을 0으로 채운다. 예: 1 → 001
)


print(
    df2.to_string(index=False)
)


fig = px.bar(
    df2,
    x="machine_id",
    y="failure_count",
    text_auto=True,
)

fig.show()
