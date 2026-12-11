"""
실습 11-1. 부품별 고장 기록 수
실행: uv run python -m auto_pre_pro.practice.plotly.l_snapshot_failure_chart
준비: 4. Parquet 스냅샷에서 저장한 스냅샷
"""
import plotly.express as px
from auto_pre_pro.core.snapshot_store import latest_id, read_table


# 11-1-1. 마지막으로 저장한 스냅샷의 고장 기록 읽기
snapshot_id = latest_id()
failures = read_table(snapshot_id, "failures")
if failures.empty:
    raise ValueError("고장 기록이 없습니다. 조회 기간을 확인하세요.")


# 11-1-2. 부품별 기록 수 집계
counts = failures.groupby("failure", dropna=False).size().reset_index(name="failure_count")
counts["failure"] = counts["failure"].fillna("미기록")


# 11-1-3. 많은 순서로 정렬하고 집계 단위 확인
counts = counts.sort_values("failure_count", ascending=False)  # 큰 값부터
print("버전:", snapshot_id)
print(counts.to_string(index=False))
print("전체 기록 수:", len(failures))
# 설비·시각이 같은 행을 한 번만 센 수. 같은 시각에 여러 부품이 기록되면 기록 수보다 작다.
print("설비·시각 사건 수:", failures[["machine_id", "datetime"]].drop_duplicates().shape[0])


# 11-1-4. 부품별 기록 수 Bar Chart
fig = px.bar(
    counts, x="failure", y="failure_count", color="failure",
    text_auto=True,
    category_orders={"failure": counts["failure"].tolist()},  # 정렬한 순서를 x축에 적용
    labels={"failure": "부품", "failure_count": "고장 기록 수"},
    title="선택 추출본의 부품별 고장 기록", template="plotly_white",
)


# 11-1-5. 범례와 축 정리
fig.update_layout(showlegend=False)   # x축에 부품명이 있으므로 범례를 숨긴다.
fig.update_yaxes(rangemode="tozero")  # y축에 0을 포함한다.
fig.show()
