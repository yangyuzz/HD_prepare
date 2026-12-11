"""
실습 11-4. 모델별 고장 기록 수와 설비 1대당 기록 수
실행: uv run python -m auto_pre_pro.practice.plotly.p_assignment_answer
준비: 4. Parquet 스냅샷에서 저장한 스냅샷
"""
import plotly.express as px
from auto_pre_pro.core.snapshot_store import latest_id, read_table


# 11-4-1. 같은 스냅샷의 설비와 고장 기록 읽기
sid = latest_id()  # sid: snapshot_id
machines = read_table(sid, "machines")
failures = read_table(sid, "failures")


# 11-4-2. 고장 기록에 모델 연결
linked = failures.merge(machines[["machine_id", "model"]], on="machine_id", how="left", validate="many_to_one")
if linked["model"].isna().any():
    raise ValueError("모델 정보가 없는 고장 기록이 있습니다.")


# 11-4-3. 모델별 설비 수와 고장 기록 수 집계 후 연결
model_counts = machines.groupby("model").size().reset_index(name="machine_count")
failure_counts = linked.groupby("model").size().reset_index(name="failure_count")
# 설비 목록을 왼쪽에 두어 고장 기록이 없는 모델도 남긴다.
summary = model_counts.merge(failure_counts, on="model", how="left")


# 11-4-4. 기록이 없는 모델은 0건으로 표시하고 설비 1대당 기록 수 계산
summary["failure_count"] = summary["failure_count"].fillna(0).astype(int)
summary["records_per_machine"] = summary["failure_count"] / summary["machine_count"]
print(summary.round(3).to_string(index=False))


# 11-4-5. 모델별 고장 기록 수
fig = px.bar(summary, x="model", y="failure_count", text_auto=True,
             hover_data=["machine_count", "records_per_machine"],
             title="모델별 고장 기록 수: 설비 수와 함께 해석", template="plotly_white")
fig.show()


# 11-4-6. 설비 1대당 기록 수
fig = px.bar(summary, x="model", y="records_per_machine", text_auto=".2f",  # 소수점 둘째 자리로 표시
             hover_data=["machine_count", "failure_count"],
             title="선택 기간의 설비당 고장 기록 수 ", template="plotly_white")
fig.show()
