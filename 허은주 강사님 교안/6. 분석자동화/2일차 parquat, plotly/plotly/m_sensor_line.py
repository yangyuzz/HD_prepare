"""
실습 11-2. 설비 센서 추이와 고장 기록 시각
실행: uv run python -m auto_pre_pro.practice.plotly.m_sensor_line
준비: 4. Parquet 스냅샷에서 저장한 스냅샷 (2015-01-01 ~ 2015-01-07 포함)
"""
import pandas as pd
import plotly.express as px
from auto_pre_pro.core.snapshot_store import latest_id, read_table


# 11-2-1. 센서와 고장 기록을 같은 스냅샷에서 읽기
snapshot_id = latest_id()
telemetry = read_table(snapshot_id, "telemetry")
failures = read_table(snapshot_id, "failures")


# 11-2-2. 설비·센서·조회 기간 선택
MACHINE_ID = int(input())  # 터미널에 설비 번호를 입력하고 Enter를 누른다.
sensor = "vibration"       # 그릴 센서 열 이름
start = pd.Timestamp("2015-01-01")  # 시작 시각 포함
end = pd.Timestamp("2015-01-08")    # 종료 시각 미포함


# 11-2-3. 조건에 맞는 행을 고르고 시간순 정렬
selected = telemetry.loc[
    telemetry["machine_id"].eq(MACHINE_ID)
    & telemetry["datetime"].ge(start) & telemetry["datetime"].lt(end)
].copy().sort_values("datetime")  # Plotly는 자동으로 시간순 정렬하지 않는다.
if selected.empty:
    raise ValueError("선택 설비·기간의 센서 데이터가 없습니다.")
if selected["datetime"].duplicated().any():
    raise ValueError("같은 설비·시각이 중복입니다. 한 행의 의미를 먼저 확인하세요.")


# 11-2-4. 1시간 격자로 빠진 시각을 드러내고, 같은 설비의 고장 기록 선택
# 격자는 첫 관측부터 마지막 관측까지만 만든다. 조회 기간 양 끝의 누락은 검사하지 않는다.
grid = selected.set_index("datetime").asfreq("1h").reset_index()
events = failures.loc[
    failures["machine_id"].eq(MACHINE_ID)
    & failures["datetime"].ge(start) & failures["datetime"].lt(end)
].copy()
print("관측 행:", len(selected), "시간 격자 행:", len(grid))
print("고장 기록:\n", events.to_string(index=False))
print(selected[sensor].agg(["min", "median", "max"]))  # 최솟값·중앙값·최댓값


# 11-2-5. 시각별 센서값 Line Chart
fig = px.line(
    grid, x="datetime", y=sensor, markers=True,
    title=f"설비 {MACHINE_ID}: {sensor}와 고장 기록 시각",
    labels={"datetime": "측정 시각 ", sensor: f"{sensor} (원본 수치)"},
    template="plotly_white",
)
fig.update_traces(connectgaps=False)      # NaN 구간을 선으로 잇지 않는다.
fig.update_layout(hovermode="x unified")  # 같은 시각의 정보를 하나의 Hover 상자에 표시


# 11-2-6. 고장 기록 시각마다 수직선과 설명 추가
# 같은 시각에 여러 부품 기록이 있으면 수직선 하나에 부품 목록을 함께 표시한다.
for event_time, rows in events.groupby("datetime"):
    fig.add_vline(x=event_time.isoformat(), line_dash="dash", line_color="red")  # 빨간 파선
    fig.add_annotation(
        x=event_time.isoformat(), y=1, yref="paper",  # y=1, yref="paper": 그래프 영역의 맨 위
        text="기록: " + "|".join(rows["failure"].astype(str)), showarrow=True, # 화살표를 표시하지 않는다.
    )
fig.show()
