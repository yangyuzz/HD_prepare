"""
4. Parquet 스냅샷 — 3. 표 하나를 저장하고 다시 읽기
실행: uv run python -m auto_pre_pro.scripts.snapshot.parquet_basic
"""
import pandas as pd

from auto_pre_pro.core.paths import ROOT_DIR
from auto_pre_pro.db.repository import get_machines


def main():
    # DB에서 설비 표를 가져온다.
    machines = get_machines()
    # 저장 폴더: 프로젝트 루트/outputs/sql_practice
    output = ROOT_DIR / "outputs" / "sql_practice"
    # 없는 폴더는 만들고, 이미 있는 폴더는 그대로 사용한다.
    output.mkdir(parents=True, exist_ok=True)
    # 저장할 파일 경로
    path = output / "machines.parquet"

    # 행 번호를 빼고 저장한 뒤 파일을 다시 읽는다.
    # engine="pyarrow": 1. 환경설정에서 설치한 pyarrow로 저장·읽기를 한다.
    machines.to_parquet(path, index=False, engine="pyarrow")
    restored = pd.read_parquet(path, engine="pyarrow")
    # 저장 전후의 값과 자료형이 같은지 확인한다. 다르면 AssertionError가 발생한다.
    pd.testing.assert_frame_equal(
        machines.reset_index(drop=True), restored, check_exact=True
    )
    print("파일:", path)
    print("행·열:", restored.shape)
    print(restored.dtypes)  # 열별 자료형이 그대로 유지되었는지 확인한다.
    print(restored.head())
    print("저장 전후 일치 확인 완료")


if __name__ == "__main__":
    main()
