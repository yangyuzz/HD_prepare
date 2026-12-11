"""
실습 12-1. 재사용할 차트 함수
사용: o_chart_function_export.py에서 import한다.
"""

import plotly.express as px


def make_failure_bar(counts):
    """부품별 집계표(failure, failure_count)를 받아 막대 차트 Figure를 반환한다."""

    # 12-1-1. 필수 열과 빈 데이터 검사
    required = {"failure", "failure_count"}
    if not required.issubset(counts.columns):  # 필요한 열이 모두 있는지 확인
        raise ValueError("failure, failure_count 열이 필요합니다.")
    if counts.empty:
        raise ValueError("표시할 집계가 없습니다.")

    # 12-1-2. 부품명: 비어 있거나 중복되면 멈춘다. (부품별 한 행이어야 한다.)
    if counts["failure"].isna().any() or counts["failure"].duplicated().any():
        raise ValueError("부품별 한 행이며 부품명이 있어야 합니다.")

    # 12-1-3. 기록 수: 비어 있거나 음수이면 멈춘다. 0건은 허용한다.
    if counts["failure_count"].isna().any() or counts["failure_count"].lt(0).any():
        raise ValueError("고장 기록 수는 결측 없이 0 이상이어야 합니다.")

    # 12-1-4. 건수 내림차순 정렬. 새 표를 반환하므로 counts는 바뀌지 않는다.
    data = counts.sort_values("failure_count", ascending=False)

    # 12-1-5. Bar Figure 생성
    fig = px.bar(
        data, x="failure", y="failure_count", text_auto=True,
        category_orders={"failure": data["failure"].tolist()},  # 정렬한 순서를 x축에 적용
        labels={"failure": "부품", "failure_count": "고장 기록 수"},
        title="부품별 고장 기록", template="plotly_white",
    )

    # 12-1-6. y축에 0을 포함하고 Figure 반환
    fig.update_yaxes(rangemode="tozero")
    return fig  # 표시·저장은 호출한 파일에서 처리한다.
