"""DAY1 실습용 데이터 초기화 도구

노트북에서 이렇게 쓴다.
    ai4i, log = 초기화("핵심실습 2")   # 핵심실습 2 를 시작할 때의 데이터와 처리 기록
    ai4i, log = 초기화("예제 8")       # 예제 8 을 시작할 때의 데이터와 처리 기록
    ai4i, new = 초기화("핵심실습 7")   # 자동화 실습은 (기존 데이터, 새 배치)를 돌려준다

이 파일은 data 폴더에 CSV 파일들과 함께 둔다. 앞 실습을 끝내지 못했거나 건너뛰어도
초기화(...) 를 부르면 모두 같은 상태에서 그 실습을 시작할 수 있다.
"""
import os
import numpy as np
import pandas as pd

DATA = os.path.dirname(os.path.abspath(__file__))
SENSOR_COLS = ["air_temperature_k", "process_temperature_k", "rotational_speed_rpm", "torque_nm"]
NUM_COLS = ["air_temperature_k", "process_temperature_k", "rotational_speed_rpm", "torque_nm", "tool_wear_min"]
FAILURE_COLS = ["twf", "hdf", "pwf", "osf", "rnf"]
VALID_TYPES = ["L", "M", "H"]


def _read(name):
    return pd.read_csv(os.path.join(DATA, name))


# ---------------------------------------------------------------- 수업 실습의 데이터 처리 (초기화에서 사용, 번호는 내부 순서)
def _step7(df, log):
    n_before = len(df)
    dup = df[df.duplicated()].copy()
    df = df.drop_duplicates().reset_index(drop=True)
    log.append(["완전 중복", n_before - len(df), "삭제", dup.to_dict("records")])
    return df


def _step8(df, log):
    before = df["product_type"].copy()
    df["product_type"] = df["product_type"].str.strip().str.upper()
    log.append(["product_type 표기 불일치 (소문자 · 공백)", int((before != df["product_type"]).sum()),
                "대문자 L · M · H 로 통일", None])
    return df


def _step9(df, log):
    raw = df["rotational_speed_rpm"].astype("string")
    failed = raw.notna() & pd.to_numeric(raw, errors="coerce").isna()
    cleaned = raw.str.replace(",", "", regex=False).str.replace("rpm", "", regex=False)
    df["rotational_speed_rpm"] = pd.to_numeric(cleaned, errors="coerce").astype(float)
    n_na = int((raw.notna() & df["rotational_speed_rpm"].isna()).sum())
    log.append(["rotational_speed_rpm 이 문자열로 저장됨", int(failed.sum()),
                f"쉼표 · rpm 을 지운 {int(failed.sum()) - n_na}건은 숫자로 변환, 나머지 {n_na}건은 결측값", None])
    return df


def _step10(df, log):
    bad = (df["air_temperature_k"] <= 0) | (df["air_temperature_k"] > 400)
    df["air_temperature_k_bad"] = bad.astype(int)
    vals = ", ".join(f"{v:g}" for v in df.loc[bad, "air_temperature_k"].tolist())
    log.append([f"air_temperature_k 가 유효 범위(0 K 초과) · 추가 점검 기준(400 K 이하) 밖: {vals}", int(bad.sum()),
                "결측값으로 변경, air_temperature_k_bad 열에 표시", "400 K 는 실습에서 정한 기준 (장비 규격이 아님)"])
    df.loc[bad, "air_temperature_k"] = np.nan
    return df


def _step11(df, log):
    df["has_failure_type"] = (df[FAILURE_COLS].sum(axis=1) > 0).astype(int)
    a = (df["has_failure_type"] == 1) & (df["machine_failure"] == 0)
    b = (df["has_failure_type"] == 0) & (df["machine_failure"] == 1)
    log.append(["machine_failure 와 고장 유형 불일치", int(a.sum() + b.sum()),
                "값 유지 (어느 열이 틀렸는지 확정할 근거 없음)", None])
    return df


def _step12(df, log):
    p = df["process_temperature_k"]
    q1, q3 = p.quantile(0.25), p.quantile(0.75)
    lower, upper = q1 - 1.5 * (q3 - q1), q3 + 1.5 * (q3 - q1)
    out = (p < lower) | (p > upper)
    df["process_temperature_k_out"] = out.astype(int)
    log.append([f"process_temperature_k 가 IQR 기준 범위 밖 ({lower:.1f} ~ {upper:.1f} K)", int(out.sum()),
                "값 유지, process_temperature_k_out 열에 표시 (원인 확인 필요)", None])
    return df


def _step13(df, log):
    df["torque_nm_missing"] = df["torque_nm"].isna().astype(int)
    df["process_temperature_k_missing"] = df["process_temperature_k"].isna().astype(int)
    log.append(["process_temperature_k 결측", int(df["process_temperature_k"].isna().sum()),
                "결측 유지, 공정 온도가 필요한 분석에서만 제외",
                f"고장 기록 {int(df.loc[df['process_temperature_k'].isna(), 'machine_failure'].sum())}건 포함"])
    return df


def _step15(df, log):
    df["torque_nm_filled"] = df["torque_nm"].fillna(df["torque_nm"].median())
    log.append(["torque_nm 결측", int(df["torque_nm"].isna().sum()), "원본 결측 유지, 토크 분석에서만 제외",
                "중앙값 대치 비교용 torque_nm_filled 열 생성"])
    return df


def _step17(df, log):
    df["wear_bin"] = pd.cut(df["tool_wear_min"], bins=[0, 100, 200, 253],
                            labels=["0~100", "101~200", "201~253"], include_lowest=True)
    return df


def _step18(df, log):
    df["temp_diff"] = df["process_temperature_k"] - df["air_temperature_k"]
    return df


_STEPS = {7: _step7, 8: _step8, 9: _step9, 10: _step10, 11: _step11, 12: _step12,
          13: _step13, 15: _step15, 17: _step17, 18: _step18}


def _base_until(n):
    """내부 순서 n 직전까지 처리한 기존 데이터와 처리 기록"""
    df, log = _read("ai4i_dirty.csv"), []
    for k in sorted(_STEPS):
        if k < n:
            df = _STEPS[k](df, log)
    return df, log


# ---------------------------------------------------------------- 자동화 실습용 참고 함수
def clean_quality(df):
    """핵심실습 5 의 참고 답: 품질 규칙(중복 · 표기 · 숫자 변환 · 범위 · 일관성)을 한 번에 적용하고, 규칙으로 처리하지 못한 값을 보고한다"""
    df, log = df.copy(), []
    df = _step7(df, log)
    df = _step8(df, log)
    raw = df["rotational_speed_rpm"].astype("string")
    num = pd.to_numeric(raw.str.replace(",", "", regex=False).str.replace("rpm", "", regex=False), errors="coerce").astype(float)
    not_converted = sorted(set(raw[raw.notna() & num.isna()]) - {"-", "미측정"})   # 알려진 결측 표기는 제외
    for step in (_step9, _step10, _step11):
        df = step(df, log)
    report = {"알 수 없는 product_type": sorted(set(df["product_type"].dropna()) - set(VALID_TYPES)),
              "규칙으로 숫자가 되지 않은 회전속도": not_converted}
    return df, log, report


def learn_params(base):
    """핵심실습 7 · 8 의 참고 답: 기존(학습) 데이터에서 대치값과 이상치 기준을 한 번만 계산해 저장한다"""
    params = {"fill": {c: float(base[c].median()) for c in ["torque_nm", "process_temperature_k"]}, "bounds": {}}
    for c in ["air_temperature_k", "process_temperature_k"]:
        q1, q3 = base[c].quantile(0.25), base[c].quantile(0.75)
        params["bounds"][c] = (float(q1 - 1.5 * (q3 - q1)), float(q3 + 1.5 * (q3 - q1)))
    return params


def apply_params(df, params):
    """저장한 기준을 새 데이터에 그대로 적용한다 (새 데이터로 다시 계산하지 않는다)"""
    df = df.copy()
    for c, v in params["fill"].items():
        df[c + "_missing"] = df[c].isna().astype(int)
        df[c + "_filled"] = df[c].fillna(v)
    for c, (lo, hi) in params["bounds"].items():
        df[c + "_out"] = ((df[c] < lo) | (df[c] > hi)).astype(int)
    return df


def add_features(df):
    """예제 16 의 참고 답: 파생변수 규칙. 구간 경계는 새 데이터 범위에 상관없이 고정한다"""
    df = df.copy()
    df["temp_diff"] = df["process_temperature_k"] - df["air_temperature_k"]
    df["power_w"] = df["rotational_speed_rpm"] * df["torque_nm"] * 2 * np.pi / 60
    df["wear_bin"] = pd.cut(df["tool_wear_min"], bins=[0, 100, 200, np.inf],
                            labels=["0~100", "101~200", "201 이상"], include_lowest=True)
    return df


# ---------------------------------------------------------------- 초기화
# 노트북의 실습 이름 → 내부 처리 단계 (교재 흐름 순서)
_LABELS = {
    "예제1": 3, "예제2": 1, "예제3": 2, "예제4": 4, "예제5": 5, "예제6": 6, "예제7": "자동화1",
    "핵심실습1": 7, "예제8": 8, "핵심실습2": 9, "핵심실습3": 10, "예제9": 11, "핵심실습4": 12, "핵심실습5": "자동화2",
    "예제10": 13, "핵심실습6": 14, "예제11": 15, "핵심실습7": "자동화3",
    "예제12": 16, "핵심실습8": "자동화4",
    "예제13": 16, "예제14": 17, "예제15": 18, "예제16": "자동화5", "핵심실습9": "자동화6",
}


def 초기화(name):
    """노트북의 실습 이름("핵심실습 1" ~ "핵심실습 9", "예제 1" ~ "예제 16")을 시작할 때의 데이터를 돌려준다.
    일반 실습: (ai4i, log) / 자동화 실습(예제 7 · 16, 핵심실습 5 · 7 · 8 · 9): (기존 데이터, 새 배치)"""
    key = _LABELS.get(str(name).replace(" ", ""))
    if key is None:
        raise ValueError('실습 이름은 "핵심실습 1" ~ "핵심실습 9" 또는 "예제 1" ~ "예제 16" 이다')
    if isinstance(key, str):
        k = int(key.replace("자동화", ""))
        if k in (1, 2, 6):                               # 원자료 그대로 시작
            return _read("ai4i_dirty.csv"), _read("ai4i_new_batch.csv")
        base, _ = _base_until(16)                          # 결측 처리까지 마친 기존 데이터
        new, _, _ = clean_quality(_read("ai4i_new_batch.csv"))
        if k == 5:
            p = learn_params(base)
            new = apply_params(new, p)
        return base, new
    return _base_until(key)


reset_data = 초기화   # 영문 이름으로도 부를 수 있다
