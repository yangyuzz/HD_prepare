"""
실습 12-2. 차트 함수 사용과 결과 저장
실행: uv run python -m auto_pre_pro.practice.plotly.o_chart_function_export
준비: 4. Parquet 스냅샷에서 저장한 스냅샷, charts/pdm_figures.py
"""
from pathlib import Path
import json
import pandas as pd
from auto_pre_pro.core.snapshot_store import latest_id, read_table
from auto_pre_pro.charts.pdm_figures import make_failure_bar
from auto_pre_pro.core.paths import ROOT_DIR


# 12-2-1. 부품별 기록 수 집계 (11-1과 같은 방법)
snapshot_id = latest_id()
failures = read_table(snapshot_id, "failures")
counts = failures.groupby("failure", dropna=False).size().reset_index(name="failure_count")
counts["failure"] = counts["failure"].fillna("미기록")


# 12-2-2. 차트 함수 호출 후 입력 표가 바뀌지 않았는지 확인
before = counts.copy()  # 비교용 사본
fig = make_failure_bar(counts)
pd.testing.assert_frame_equal(before, counts)  # 다르면 AssertionError


# 12-2-3. 저장 위치: 프로젝트 루트/outputs/plotly/스냅샷 ID
root = ROOT_DIR
output = root / "outputs" / "plotly" / snapshot_id
output.mkdir(parents=True, exist_ok=True)


# 12-2-4. HTML·CSV·JSON 저장
fig.write_html(output / "failure_bar.html", include_plotlyjs=True, auto_open=False)
counts.to_csv(output / "failure_counts.csv", index=False, encoding="utf-8-sig")
(output / "chart_context.json").write_text(
    json.dumps({"snapshot_id": snapshot_id, "chart": "failure_bar", "count_unit": "component_record"},
               ensure_ascii=False, indent=2), encoding="utf-8"
)
print("저장 폴더:", output)
fig.show()
