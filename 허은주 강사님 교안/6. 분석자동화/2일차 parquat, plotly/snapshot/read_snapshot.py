"""
4. Parquet 스냅샷 — 8. DB 없이 다시 읽기
실행: uv run python -m auto_pre_pro.scripts.snapshot.read_snapshot
"""
from auto_pre_pro.core.snapshot_store import latest_id, read_table

def main():
    snapshot_id = latest_id()                         # 마지막으로 저장한 스냅샷 ID
    telemetry = read_table(snapshot_id, "telemetry")  # DB가 아니라 Parquet 파일에서 센서 표를 읽는다.

    print("스냅샷 ID:", snapshot_id)
    print("행·열:", telemetry.shape)
    print(telemetry.head())

if __name__ == "__main__":
    main()
