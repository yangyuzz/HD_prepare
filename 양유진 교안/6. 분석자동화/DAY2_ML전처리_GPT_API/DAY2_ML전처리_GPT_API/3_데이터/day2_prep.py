"""DAY2 실습 도구 — ML을 위한 전처리와 GPT API 첫걸음

노트북에서 이렇게 쓴다.
    ai4i = 초기화("예제 1")                                   # 1일차 정제가 끝난 AI4I 표
    X_train, X_test, y_train, y_test = 초기화("핵심실습 4")    # 나눈 데이터
    client = get_client()                                     # GPT 클라이언트 (키가 없으면 연습 모드)

이 파일은 day1_prep.py 와 CSV 파일들이 있는 data 폴더에 함께 둔다.
"""
import json
import os
import re
import typing

import numpy as np
import pandas as pd
from sklearn.model_selection import train_test_split

from day1_prep import _base_until, _read, clean_quality

TARGET = "machine_failure"
ID_COLS = ["udi", "product_id"]
LEAK_COLS = ["twf", "hdf", "pwf", "osf", "rnf", "has_failure_type"]
NUM_FEATURES = ["air_temperature_k", "process_temperature_k", "rotational_speed_rpm", "torque_nm", "tool_wear_min"]
CAT_FEATURES = ["product_type"]
FEATURES = CAT_FEATURES + NUM_FEATURES
MODEL = "gpt-5.6-luna"          # 강사가 수업 전에 정한다 (비용이 낮은 모델)


# ---------------------------------------------------------------- 데이터
def load_clean():
    """1일차 정제 결과 (1일차 예제 12 에서 저장한 ai4i_clean.csv 와 같은 표)"""
    base, _ = _base_until(16)
    return base


def load_new():
    """다음 달 새 배치에 1일차 품질 처리 함수(clean_quality)를 적용한 표"""
    new, _, _ = clean_quality(_read("ai4i_new_batch.csv"))
    return new


def split(df):
    """학습 80% · 평가 20%, 고장 비율을 맞춰(stratify) 나눈다"""
    X = df[FEATURES]
    y = df[TARGET]
    return train_test_split(X, y, test_size=0.2, stratify=y, random_state=42)


def make_preprocessor(num_cols=None, cat_cols=None):
    """핵심실습 6 의 참고 답: 수치형은 중앙값 대치 → 표준화, 범주형은 원-핫(처음 보는 범주는 모두 0)"""
    from sklearn.compose import ColumnTransformer
    from sklearn.impute import SimpleImputer
    from sklearn.pipeline import make_pipeline
    from sklearn.preprocessing import OneHotEncoder, StandardScaler
    num_tf = make_pipeline(SimpleImputer(strategy="median"), StandardScaler())
    cat_tf = OneHotEncoder(handle_unknown="ignore", sparse_output=False)
    return ColumnTransformer([("num", num_tf, num_cols or NUM_FEATURES), ("cat", cat_tf, cat_cols or CAT_FEATURES)])


# 실습 이름 → 시작 상태 (교재 흐름 순서)
_RET = {
    "df": ["예제1", "핵심실습1", "예제2", "핵심실습2", "예제3"],
    "df_new": ["핵심실습3"],
    "split": ["예제4", "예제6", "예제7", "예제8", "예제9", "핵심실습6"],
    "split_new": ["예제5", "핵심실습4", "핵심실습5", "핵심실습7"],
    "client": ["핵심실습8", "예제10", "예제11", "핵심실습9", "예제13"],
}


def 초기화(name):
    """노트북의 실습 이름("핵심실습 1" ~ "핵심실습 9", "예제 1" ~ "예제 14")을 시작할 때의 데이터를 돌려준다"""
    key = str(name).replace(" ", "")
    kind = next((k for k, v in _RET.items() if key in v), None)
    if kind is None:
        raise ValueError('실습 이름은 "핵심실습 1" ~ "핵심실습 9" 또는 "예제 1" ~ "예제 14" 이다')
    if kind == "client":
        return get_client()
    df = load_clean()
    if kind == "df":
        return df
    if kind == "df_new":
        return df, load_new()
    X_train, X_test, y_train, y_test = split(df)
    if kind == "split":
        return X_train, X_test, y_train, y_test
    return X_train, X_test, y_train, y_test, load_new()[FEATURES]


reset_data = 초기화


# ---------------------------------------------------------------- 과제: 사출 성형 품질 데이터
INJ_NUM = ["barrel_temp_c", "inj_pressure_bar", "cycle_time_s", "inspected_qty"]
INJ_CAT = ["line", "shift", "mold_id", "material"]


def clean_injection(df):
    """1일차 과제의 품질 처리(참고 답): 중복 제거 · line 표기 · 온도 숫자 변환 · 범위 · 일관성 표시"""
    df = df.copy().drop_duplicates().reset_index(drop=True)
    df["line"] = df["line"].str.strip().str.upper().str.replace("라인", "", regex=False)
    raw = df["barrel_temp_c"].astype("string")
    df["barrel_temp_c"] = pd.to_numeric(raw.str.replace("℃", "", regex=False).str.strip(), errors="coerce").astype(float)
    bad = (df["barrel_temp_c"] < 150) | (df["barrel_temp_c"] > 300)
    df.loc[bad, "barrel_temp_c"] = np.nan
    df["qty_inconsistent"] = (df["defect_qty"] > df["inspected_qty"]).astype(int)
    return df


def load_injection():
    """9 ~ 10월 검사 기록에 1일차 품질 처리를 적용한 표"""
    return clean_injection(_read("injection_qc_dirty.csv"))


def load_injection_new():
    """11월 새 배치에 같은 품질 처리를 적용한 표"""
    return clean_injection(_read("injection_qc_new_batch.csv"))


# ---------------------------------------------------------------- GPT 클라이언트
def get_client():
    """API 키가 있으면 실제 OpenAI 클라이언트, 없으면 연습 모드 클라이언트를 돌려준다.
    키는 Colab 왼쪽 열쇠 아이콘(보안 비밀)에 OPENAI_API_KEY 로 등록한다. 노트북에 직접 적지 않는다."""
    key = None
    try:
        from google.colab import userdata
        key = userdata.get("OPENAI_API_KEY")
    except Exception:
        pass
    key = key or os.environ.get("OPENAI_API_KEY")
    if key:
        from openai import OpenAI
        return OpenAI(api_key=key)
    print("[연습 모드] API 키를 찾지 못해 미리 정해 둔 예시 응답을 돌려준다. 실제 GPT 응답과 다를 수 있다.")
    return MockClient()


# ---------------------------------------------------------------- 연습 모드 (API 없이 같은 코드가 돌아가게)
class _Usage:
    def __init__(self, i, o):
        self.input_tokens, self.output_tokens, self.total_tokens = i, o, i + o

    def __repr__(self):
        return f"Usage(input_tokens={self.input_tokens}, output_tokens={self.output_tokens}, total_tokens={self.total_tokens})"


class _Response:
    def __init__(self, model, text, parsed=None, n_in=0):
        self.model, self.output_text, self.output_parsed, self.status = model, text, parsed, "completed"
        self.usage = _Usage(n_in, _tokens(text))


def _tokens(s):
    """연습 모드의 토큰 수는 글자 수로 어림한 값이다 (한글 약 1글자 = 1토큰, 영문 약 4글자 = 1토큰)"""
    s = str(s)
    ko = len(re.findall(r"[가-힣]", s))
    return ko + max(1, (len(s) - ko) // 4)


def _flat(x):
    if isinstance(x, str):
        return x
    if isinstance(x, list):
        return "\n".join(_flat(m.get("content", "")) if isinstance(m, dict) else _flat(m) for m in x)
    return str(x)


_PTYPE = {"L": "L", "M": "M", "H": "H", "LOW": "L", "MEDIUM": "M", "MID": "M", "HIGH": "H"}


def _map_ptype(raw):
    s = str(raw).strip().upper()
    if s in _PTYPE:
        std = _PTYPE[s]
        if len(s) > 1:
            return std, f"영문 단어 '{raw}' 는 {std} 등급을 뜻하는 것으로 보인다"
        return std, "표준 표기와 같다" if raw == std else f"'{raw}' 는 대소문자 · 공백만 다른 {std} 표기다"
    m = re.match(r"^([LMH])(-?TYPE|급|형)$", s)
    if m:
        return m.group(1), f"'{raw}' 는 {m.group(1)} 에 등급 표시가 붙은 표기로 보인다"
    if s in ("저", "저급", "하"):
        return "L", "'저' 는 낮은 품질 등급으로 보인다"
    if s in ("중", "중급"):
        return "M", "'중' 은 중간 품질 등급으로 보인다"
    if s in ("고", "고급", "상"):
        return "H", "'고' 는 높은 품질 등급으로 보인다"
    return "확인 필요", "어느 등급인지 판단할 근거가 없다"


_ROLE_RULES = [
    (r"(^|_)(id|udi)$|record_id|product_id", "식별자", "행을 구분하는 번호라 예측에 의미가 없다"),
    (r"machine_failure|high_defect|^target$|^y$", "타깃", "예측하려는 값이다"),
    (r"^(twf|hdf|pwf|osf|rnf)$|has_failure|defect_qty|defect_rate", "누수 위험", "타깃이 정해진 뒤에 알 수 있는 값이라 입력에 쓰면 정답을 미리 보게 된다"),
    (r"memo", "제외", "자유 텍스트 열이라 그대로는 모델 입력에 쓸 수 없다"),
    (r"date", "제외", "날짜는 그대로 넣지 않고, 필요하면 요일 · 월 같은 파생변수로 바꾼다"),
    (r"_missing$|_bad$|_out$|_filled$|_inconsistent$", "제외", "처리 과정에서 만든 표시 열이다"),
]


def _role(col):
    for pat, role, why in _ROLE_RULES:
        if re.search(pat, col, re.I):
            return role, why
    return "입력 변수", "예측 시점에 알 수 있는 측정값이나 조건이다"


def _labels_in(text):
    """프롬프트 안의 목록(['a', 'b'] 또는 줄마다 - a)에서 값을 꺼낸다"""
    lists = re.findall(r"\[([^\[\]]*)\]", text)              # 파이썬 목록 [ ... ] 이 있으면 그 안만 본다
    src = lists[-1] if lists else text
    found = re.findall(r"'([^']+)'|\"([^\"]+)\"", src)
    vals = [a or b for a, b in found]
    if not lists:
        vals += [ln.strip()[2:].strip() for ln in text.splitlines() if ln.strip().startswith("- ")]
    out = []
    for v in vals:
        if v and v not in out and len(v) <= 30:
            out.append(v)
    return out


def _fake_value(ann, name, text):
    origin = typing.get_origin(ann)
    if origin is typing.Literal:
        return typing.get_args(ann)[0]
    if origin in (list, typing.List):
        item = typing.get_args(ann)[0]
        if hasattr(item, "model_fields"):
            return _fake_list(item, text)
        return []
    if typing.get_origin(ann) is typing.Union:
        args = [a for a in typing.get_args(ann) if a is not type(None)]
        return _fake_value(args[0], name, text) if args else None
    if hasattr(ann, "model_fields"):
        return _fake_obj(ann, text)
    if ann is int:
        return 0
    if ann is float:
        return 0.0
    if ann is bool:
        return False
    return "(연습 모드 예시)"


def _fake_list(item, text):
    fields = set(item.model_fields)
    rows = []
    if "raw" in fields:                                   # 표기 → 표준값 매핑
        for v in _labels_in(text):
            std, why = _map_ptype(v)
            rows.append({"raw": v, "standard": std, "reason": why})
    elif "column" in fields:                              # 열 → 역할
        cols = [v for v in _labels_in(text) if re.fullmatch(r"[A-Za-z_]+", v)]
        for c in cols:
            role, why = _role(c)
            rows.append({"column": c, "role": role, "reason": why})
    out = []
    for r in rows:
        d = {}
        for f, info in item.model_fields.items():
            d[f] = r.get(f, _fake_value(info.annotation, f, text))
            ann = info.annotation
            if typing.get_origin(ann) is typing.Literal and d[f] not in typing.get_args(ann):
                d[f] = typing.get_args(ann)[-1]
        out.append(item(**d))
    return out


def _fake_obj(model, text):
    return model(**{f: _fake_value(info.annotation, f, text) for f, info in model.model_fields.items()})


_CANNED = [
    (("전처리", "한 문장"), "데이터 전처리는 원자료의 오류 · 결측 · 형식 문제를 정리해 분석이나 머신러닝 모델이 바로 쓸 수 있는 형태로 바꾸는 과정입니다."),
    (("원-핫",), "원-핫 인코딩은 범주 하나를 0과 1로 된 열 여러 개로 바꾸는 방법입니다. 예를 들어 L · M · H 세 범주는 product_type_L, product_type_M, product_type_H 세 열이 되고, 해당하는 열에만 1이 들어갑니다."),
    (("누수",), "데이터 누수는 모델이 학습할 때 실제 예측 시점에는 알 수 없는 정보를 보게 되는 문제입니다. 평가 점수는 높게 나오지만 새 데이터에서는 성능이 크게 떨어집니다."),
    (("열 이름", "설명"), "air_temperature_k: 공기 온도(K)\nprocess_temperature_k: 공정 온도(K)\nrotational_speed_rpm: 회전속도(rpm)\ntorque_nm: 토크(N·m)\ntool_wear_min: 공구 마모 시간(분)"),
]


def _canned(text):
    for keys, ans in _CANNED:
        if all(k in text for k in keys):
            return ans
    head = text.strip().splitlines()[0][:40] if text.strip() else ""
    return f"(연습 모드 예시 응답) 요청 '{head}…' 에 대한 실제 답은 API 키를 등록한 뒤 확인한다."


class _Responses:
    def create(self, model=MODEL, input="", instructions=None, text=None, **kw):
        prompt = _flat(input) + "\n" + (instructions or "")
        if text and text.get("format", {}).get("type") == "json_schema":
            out = json.dumps(_fake_from_schema(text["format"]["schema"], prompt), ensure_ascii=False)
        else:
            out = _canned(prompt)
        return _Response(model, out, None, _tokens(prompt))

    def parse(self, model=MODEL, input="", instructions=None, text_format=None, **kw):
        prompt = _flat(input) + "\n" + (instructions or "")
        obj = _fake_obj(text_format, prompt)
        return _Response(model, obj.model_dump_json(), obj, _tokens(prompt))


def _fake_from_schema(schema, text):
    t = schema.get("type")
    if "enum" in schema:
        return schema["enum"][0]
    if t == "object":
        props = schema.get("properties", {})
        return {k: _fake_from_schema(v, text) for k, v in props.items()}
    if t == "array":
        items = schema.get("items", {})
        props = items.get("properties", {})
        if "raw" in props:
            return [{"raw": v, "standard": _map_ptype(v)[0], "reason": _map_ptype(v)[1]} for v in _labels_in(text)]
        if "column" in props:
            return [{"column": c, "role": _role(c)[0], "reason": _role(c)[1]} for c in _labels_in(text) if re.fullmatch(r"[A-Za-z_]+", c)]
        return []
    if t == "integer":
        return 0
    if t == "number":
        return 0.0
    if t == "boolean":
        return False
    return "(연습 모드 예시)"


class MockClient:
    """OpenAI 클라이언트와 같은 모양(client.responses.create / parse)으로 예시 응답을 돌려준다"""
    def __init__(self):
        self.responses = _Responses()
