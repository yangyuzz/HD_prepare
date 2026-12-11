"""
4. Parquet 스냅샷 — 7. 저장된 파일 확인
실행: uv run python -m auto_pre_pro.scripts.snapshot.verify_snapshot
"""
from auto_pre_pro.core.snapshot_store import (
    TABLE_NAMES,
    latest_id,
    metadata_for,
    read_table,
)

def main():
    snapshot_id = latest_id()               # 마지막으로 저장한 스냅샷 ID
    metadata = metadata_for(snapshot_id)    # 저장할 때 기록한 행 수·열 이름
    print("검증할 스냅샷:", snapshot_id)

    # 세 표를 차례로 확인한다.
    for name in TABLE_NAMES:
        df = read_table(snapshot_id, name)
        info = metadata["files"][name]      # 이 표의 저장 당시 기록

        # 파일의 행 수가 기록과 다르면 오류를 낸다.
        if len(df) != info["rows"]:
            raise ValueError(f"{name}: 저장된 행 수와 다릅니다.")
        # 열 이름과 순서가 기록과 다르면 오류를 낸다.
        if df.columns.tolist() != info["columns"]:
            raise ValueError(f"{name}: 저장된 열 목록과 다릅니다.")

        print(f"\n{name}: {df.shape[0]}행 × {df.shape[1]}열")
        print("열별 결측값 수:")
        print(df.isna().sum())              # 열마다 비어 있는 값의 개수
        # 0행인 표는 확인 안내를 출력한다.
        if df.empty:
            print("확인 필요: 조회 결과가 0행입니다.")

    print("스냅샷 구조 검증 완료")

if __name__ == "__main__":
    main()
