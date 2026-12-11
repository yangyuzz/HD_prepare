"""
4. Parquet 스냅샷 — 6. DB에서 조회해 스냅샷 저장
실행: uv run python -m auto_pre_pro.scripts.snapshot.export_snapshot --start 2015-01-01 --end 2015-02-01
"""
import argparse
from datetime import datetime

import pandas as pd
from sqlalchemy import text

from auto_pre_pro.core.paths import SQL_DIR
from auto_pre_pro.core.snapshot_store import save_snapshot
from auto_pre_pro.db.connection import get_engine

def main():

    # 터미널에서 조회 시작일과 종료일을 받는다.
    parser = argparse.ArgumentParser(
        description="기간별 스냅샷 저장"
    )

    # --start를 입력하지 않으면 2015-01-01을 사용한다.
    parser.add_argument(
        "--start",
        default="2015-01-01",
        help="조회 시작일(포함)",
    )

    # --end를 입력하지 않으면 2015-02-01을 사용한다.
    parser.add_argument(
        "--end",
        default="2015-02-01",
        help="조회 종료일(미포함)",
    )

    args = parser.parse_args()

    # 날짜가 올바른지 확인한다.
    # 2015-01-01 형식이 아니면 ValueError가 발생한다.
    try:
        start = datetime.strptime(args.start, "%Y-%m-%d")
        end = datetime.strptime(args.end, "%Y-%m-%d")

    except ValueError:
        parser.error("날짜를 YYYY-MM-DD 형식으로 입력하세요.")

    # 시작일이 종료일보다 늦거나 같으면 실행을 멈춘다.
    if start >= end:
        parser.error("시작일은 종료일보다 빨라야 합니다.")

    # SQL의 :start_date, :end_date에 넣을 값
    params = {
        "start_date": start,
        "end_date": end,
    }

    # 실행할 SQL 파일을 읽는다.
    queries = {
        "machines": (
            SQL_DIR / "machine" / "machines.sql"
        ).read_text(encoding="utf-8"),

        "failures": (
            SQL_DIR / "failure" / "failures_by_period.sql"
        ).read_text(encoding="utf-8"),

        "telemetry": (
            SQL_DIR / "sensor" / "telemetry_by_period.sql"
        ).read_text(encoding="utf-8"),
    }

    # .env의 접속정보로 DB 엔진을 만든다.
    engine = get_engine()

    # 세 표를 조회하는 동안 같은 DB 상태를 기준으로 읽는다.
    with engine.connect().execution_options(
        isolation_level="REPEATABLE READ"
    ) as conn:

        # 트랜잭션을 시작한다. 블록이 끝나면 트랜잭션도 끝난다.
        with conn.begin():

            # 이 트랜잭션에서는 조회만 하고 DB 자료를 바꾸지 않는다.
            conn.execute(text("SET TRANSACTION READ ONLY"))

            # 설비는 기간 조건 없이 전체를 조회한다.
            machines = pd.read_sql(
                text(queries["machines"]),
                conn,
            )

            # 지정 기간의 고장 기록을 조회한다.
            failures = pd.read_sql(
                text(queries["failures"]),
                conn,
                params=params,
            )

            # 지정 기간의 센서 기록을 조회한다.
            telemetry = pd.read_sql(
                text(queries["telemetry"]),
                conn,
                params=params,
            )

    # 조회한 세 표를 한 묶음으로 저장한다.
    frames = {
        "machines": machines,
        "failures": failures,
        "telemetry": telemetry,
    }

    # 세 표를 저장하고, 기록한 메타데이터를 돌려받는다.
    result = save_snapshot(
        frames,
        args.start,
        args.end,
    )

    print("스냅샷 ID:", result["snapshot_id"])

    # 표별로 저장한 행 수를 출력한다.
    for name, info in result["files"].items():
        print(f"{name}: {info['rows']}행")

    print("저장·재읽기 검증 완료 (전처리 완료는 아님)")

if __name__ == "__main__":
    main()
