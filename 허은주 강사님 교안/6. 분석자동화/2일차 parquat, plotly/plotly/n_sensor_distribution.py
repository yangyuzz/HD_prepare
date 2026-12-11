"""
실습 11-3. 센서 관계와 모델별 분포 비교
실행: uv run python -m auto_pre_pro.practice.plotly.n_sensor_distribution
준비: 4. Parquet 스냅샷에서 저장한 스냅샷
"""
import plotly.express as px
from auto_pre_pro.core.snapshot_store import latest_id, read_table


# 11-3-1. 센서 관측에 설비 모델 연결
snapshot_id = latest_id()
telemetry = read_table(snapshot_id, "telemetry")
machines = read_table(snapshot_id, "machines")
data = telemetry.merge(
    machines[["machine_id", "model"]], on="machine_id", how="left", validate="many_to_one"
)
if data.empty:
    raise ValueError("센서 데이터가 없습니다. 스냅샷의 조회 기간을 확인하세요.")
if data["model"].isna().any():
    raise ValueError("모델 정보가 없는 설비가 있습니다.")
assert len(data) == len(telemetry), "연결 후 관측 행 수가 바뀌었습니다."


# 11-3-2. 산점도용 표본: 최대 3,000행
# 점이 많으면 화면 표시가 느려지므로 산점도에만 표본을 사용한다.
sample = data.sample(n=min(3000, len(data)), random_state=42)  # 같은 행이 다시 선택되도록 고정
print("전체 행:", len(data), "그림 표본:", len(sample))
print("전체 상관:", data["rotate"].corr(data["vibration"]))
print("그림 표본 상관:", sample["rotate"].corr(sample["vibration"]))


# 11-3-3. Scatter: 점 하나는 한 설비의 한 시각 관측이다.
fig = px.scatter(
    sample, x="rotate", y="vibration", color="model", opacity=0.35,
    hover_data={"machine_id": True, "datetime": True, "rotate": ":.2f", "vibration": ":.2f"},
    title="회전·진동 관계: 화면용 표본 최대 3,000행", template="plotly_white",
)
fig.show()


# 11-3-4. Histogram: 전체 관측의 모델별 분포
# probability: 모델마다 막대 높이 합이 1이 되도록 비율로 표시한다.
fig = px.histogram(
    data, x="vibration", color="model", nbins=40, histnorm="probability",
    barmode="overlay", opacity=0.45, marginal="box",
    title="모델별 진동 분포: 각 모델 안에서 비율로 정규화", template="plotly_white",
)
fig.show()


# 11-3-5. Box: 모델별 중앙값과 퍼진 정도
# points=False는 점 표시만 숨긴다. 이상치 후보를 삭제하지 않는다.
fig = px.box(
    data, x="model", y="vibration", points=False,
    title="모델별 진동 중앙값과 퍼짐", template="plotly_white",
)
fig.show()


# 11-3-6. 그래프를 수치로 다시 확인: 개수·중앙값·평균·표준편차
summary = data.groupby("model")["vibration"].agg(["count", "median", "mean", "std"])
print(summary.round(3))  # 출력용 반올림
