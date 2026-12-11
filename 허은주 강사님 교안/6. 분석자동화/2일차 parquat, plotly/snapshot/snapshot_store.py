"""
4. Parquet 스냅샷 — 5. 세 표를 저장하고 읽는 함수
사용: scripts/snapshot과 Streamlit 실습에서 import한다. 이 파일은 직접 실행하지 않는다.
"""
import json
from datetime import datetime

import pandas as pd

from auto_pre_pro.core.paths import ROOT_DIR

# 스냅샷을 모아 두는 폴더: 프로젝트 루트/data/snapshots
STORE = ROOT_DIR / "data" / "snapshots"
# 스냅샷 하나를 구성하는 세 표
TABLE_NAMES = ("machines", "failures", "telemetry")

def save_snapshot(frames, start_date, end_date, source="PostgreSQL"):
    """세 표를 같은 폴더에 저장하고 다시 읽어 비교한다."""

    # 세 표가 모두 있어야 같은 시점의 묶음으로 저장한다.
    if set(frames) != set(TABLE_NAMES):
        raise ValueError("machines, failures, telemetry 세 표가 모두 필요합니다.")

    # 실행한 컴퓨터의 현지 시각으로 스냅샷 ID를 만든다.
    # 예: 20261128T093000123456 (연월일 T 시분초 + 마이크로초)
    now = datetime.now().astimezone()
    snapshot_id = now.strftime("%Y%m%dT%H%M%S%f")

    folder = STORE / snapshot_id

    # 같은 ID의 폴더가 이미 있으면 덮어쓰지 않고 오류를 낸다.
    folder.mkdir(parents=True, exist_ok=False)

    # 이 스냅샷을 설명하는 정보(메타데이터)
    metadata = {
        "snapshot_id": snapshot_id,
        "source": source,
        "extracted_at": now.isoformat(),
        "start_inclusive": str(start_date),  # 조회 시작일 포함
        "end_exclusive": str(end_date),      # 조회 종료일 제외
        "files": {},
    }

    # 표마다 저장한 뒤 원본과 같은지 확인한다.
    for name in TABLE_NAMES:
        frame = frames[name]
        path = folder / f"{name}.parquet"

        frame.to_parquet(path, index=False)  # 행 번호를 빼고 저장한다.
        restored = pd.read_parquet(path)     # 저장한 파일을 바로 다시 읽는다.

        pd.testing.assert_frame_equal(
            frame.reset_index(drop=True),
            restored,
            check_exact=True,  # 숫자 값을 허용 오차 없이 비교
        )

        # 표별 행 수와 열 이름을 기록한다.
        metadata["files"][name] = {
            "rows": len(frame),
            "columns": frame.columns.tolist(),
        }

    # 조회 기간과 각 표의 행 수·열 이름을 기록한다.
    (folder / "metadata.json").write_text(
        json.dumps(metadata, ensure_ascii=False, indent=2),
        encoding="utf-8",  # JSON 문자열을 UTF-8 파일로 저장
    )

    # 모든 표의 저장과 비교가 끝난 후 최신 ID를 기록한다.
    (STORE / "latest.json").write_text(
        json.dumps({"snapshot_id": snapshot_id}, indent=2),
        encoding="utf-8",
    )
    return metadata

def latest_id():
    """latest.json에 기록된 스냅샷 ID를 반환한다."""
    path = STORE / "latest.json"
    # 아직 스냅샷을 저장한 적이 없으면 latest.json이 없다.
    if not path.is_file():
        raise FileNotFoundError("스냅샷이 없습니다. 먼저 export_snapshot을 실행하세요.")

    # JSON 문자열을 딕셔너리로 바꾼 뒤 ID를 꺼낸다.
    return json.loads(path.read_text(encoding="utf-8"))["snapshot_id"]

def folder_for(snapshot_id):
    """스냅샷 ID에 해당하는 폴더 경로를 반환한다."""

    # 스냅샷 폴더 밖을 가리킬 수 있는 ID는 받지 않는다.
    if (
        not isinstance(snapshot_id, str)
        or not snapshot_id
        or snapshot_id in (".", "..")
        or ":" in snapshot_id  # Windows 드라이브 표기 제외
        or "/" in snapshot_id
        or "\\" in snapshot_id
    ):
        raise ValueError("잘못된 snapshot_id입니다.")

    folder = STORE / snapshot_id
    # 해당 ID의 폴더가 없으면 오류를 낸다.
    if not folder.is_dir():
        raise FileNotFoundError(f"스냅샷 폴더가 없습니다: {snapshot_id}")
    return folder

def metadata_for(snapshot_id):
    """스냅샷의 메타데이터를 딕셔너리로 반환한다."""
    path = folder_for(snapshot_id) / "metadata.json"

    return json.loads(path.read_text(encoding="utf-8"))

def read_table(snapshot_id, name):
    """지정한 스냅샷의 Parquet 파일을 DataFrame으로 읽는다."""
    # machines, failures, telemetry 세 표 이름만 허용한다.
    if name not in TABLE_NAMES:
        raise ValueError("machines, failures, telemetry 중 하나를 지정하세요.")

    path = folder_for(snapshot_id) / f"{name}.parquet"
    return pd.read_parquet(path)
