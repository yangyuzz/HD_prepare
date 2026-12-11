"""
6. Streamlit 기초 — 실습 12 ~ 14의 공통 파일
사용: practice/streamlit의 12 ~ 14 실행 파일과 app/pdm_views.py에서 import한다. 이 파일은 직접 실행하지 않는다.
"""
import pandas as pd
import streamlit as st
from auto_pre_pro.core.snapshot_store import latest_id, metadata_for, read_table


# =================================================================
# load_frame(): 스냅샷의 표 하나를 읽는다 (실습 12 ~ 14)
# =================================================================
# cache_data는 함수 인자가 같을 때 결과를 재사용한다. snapshot_id도 캐시 기준에 포함된다.
# 이 함수는 DB를 조회하지 않는다. core/snapshot_store.py의 read_table()을 사용한다.
@st.cache_data(show_spinner=False, max_entries=12)
def load_frame(snapshot_id, name):
    print(f'[Parquet 읽기] {snapshot_id} / {name}')
    return read_table(snapshot_id, name)


# =================================================================
# source_panel(): 사용할 스냅샷 ID를 정하고 (sid, meta)를 반환한다 (실습 12 ~ 14)
# =================================================================
# session_state는 같은 브라우저 세션에서 재실행 사이 값을 유지한다.
# "최신 추출본 불러오기" 버튼은 DB에서 새로 조회하지 않는다. 이미 저장된 latest.json을 다시 읽는다.
# 스냅샷 ID가 바뀌면 이전 조건·선택·보고서를 지운다. 서로 다른 입력의 결과가 섞이지 않게 한다.
def source_panel():
    try:
        if 'pdm_source_id' not in st.session_state:
            st.session_state['pdm_source_id'] = latest_id()
        if st.sidebar.button('최신 추출본 불러오기', key='pdm_latest'):
            new_id = latest_id()
            if new_id != st.session_state['pdm_source_id']:
                for key in list(st.session_state):
                    if key.startswith('pdm_') and key != 'pdm_latest':
                        del st.session_state[key]
                st.session_state['pdm_source_id'] = new_id
            st.rerun()
        sid = st.session_state['pdm_source_id']
        meta = metadata_for(sid)
        if meta['snapshot_id'] != sid:
            raise ValueError('metadata와 선택 버전이 다릅니다.')
    except (OSError, ValueError, KeyError):
        st.error('추출본을 읽지 못했습니다. SQL 추출 실습의 저장 폴더와 metadata를 확인하세요.')
        st.stop()
    st.sidebar.caption('현재 입력: SQL 추출본 Parquet / DB 실시간 조회 아님')
    st.sidebar.code(sid, language=None)
    st.sidebar.caption(f"원본 추출 범위: [{meta['start_inclusive']}, {meta['end_exclusive']})  ")
    return (sid, meta)


# =================================================================
# checked_frame(): 읽은 표의 필수 열·설비 ID·시간 형식을 확인한다 (실습 12 ~ 14)
# =================================================================
# required는 표별 필수 열 이름을 담은 딕셔너리이다.
# issubset: 필요한 열이 모두 있는지 확인한다. 다른 열이 더 있어도 허용한다.
# errors="raise": 변환에 실패하면 중단한다. coerce처럼 NaT로 바꿔 숨기지 않는다.
# st.stop()은 이번 실행만 멈춘다. 앱 서버를 종료하지 않는다.
def checked_frame(sid, name):
    required = {'machines': {'machine_id', 'model', 'age'}, 'failures': {'machine_id', 'datetime', 'failure'}, 'telemetry': {'machine_id', 'datetime', 'volt', 'rotate', 'pressure', 'vibration'}}
    try:
        df = load_frame(sid, name)
        if not required[name].issubset(df.columns):
            raise ValueError('필수 열이 없습니다.')
        if df['machine_id'].isna().any():
            raise ValueError('설비 ID가 결측입니다.')
        if name == 'machines' and (df.machine_id.duplicated().any() or df.model.isna().any()):
            raise ValueError('설비 키 중복 또는 모델 결측입니다.')
        if 'datetime' in df:
            df['datetime'] = pd.to_datetime(df['datetime'], errors='raise')
            if df.datetime.isna().any():
                raise ValueError('시각 결측입니다.')
        return df
    except (OSError, ValueError, KeyError, TypeError):
        st.error(f'{name} 입력을 확인하세요. 파일·필수 열·키·시간 형식에 문제가 있습니다.')
        st.stop()


# =================================================================
# date_bounds(): metadata의 조회 범위를 화면에서 고를 시작·마지막 날짜로 바꾼다 (실습 13)
# =================================================================
# 스냅샷의 조회 범위는 시작 포함·종료 미포함이다. 화면의 날짜 선택은 종료일도 포함한다.
# 종료 시각에서 1ns를 빼면 다음 달 1일 00:00을 이전 달 마지막 날짜로 표시할 수 있다.
def date_bounds(meta):
    start = pd.to_datetime(meta['start_inclusive'])
    end = pd.to_datetime(meta['end_exclusive'])
    if start >= end:
        raise ValueError('추출 범위가 잘못됐습니다.')
    return (start.date(), (end - pd.Timedelta('1ns')).date())


# =================================================================
# with_model(): 고장 기록에 설비 모델을 연결한다 (실습 13)
# =================================================================
# how="left": 왼쪽 고장 기록을 모두 유지한다.
# validate="many_to_one": 오른쪽 설비 ID가 유일해야 한다. 잘못된 결합으로 행이 늘어나는 것을 막는다.
def with_model(df, machines):
    linked = df.merge(machines[['machine_id', 'model']], on='machine_id', how='left', validate='many_to_one')
    if linked.model.isna().any():
        st.error('설비 목록에 없는 machine_id가 있습니다.')
        st.stop()
    return linked


# =================================================================
# failure_conditions(): 날짜·모델 조건을 받아 session_state에 저장한다 (실습 13)
# =================================================================
# form: 입력값을 제출 버튼을 누를 때 한꺼번에 전달한다.
# 제출 전 입력과 적용된 조건은 다르다. 실제로 적용한 조건만 session_state에 저장한다.
# 기간을 하나만 선택하거나 모델을 비우면 이전에 적용한 조건을 유지한다.
# 조건이 달라지면 이전 차트 선택과 보고서 상태를 지운다.
def failure_conditions(sid, meta, machines):
    first, last = date_bounds(meta)
    models = sorted(machines.model.unique().tolist())
    with st.sidebar.form('pdm_filter_form'):
        period = st.date_input('분석 기간 (종료 날짜 포함)', value=(first, last), min_value=first, max_value=last)
        selected = st.multiselect('설비 모델', models, default=models)
        submitted = st.form_submit_button('조건 적용')
    if submitted:
        if len(period) != 2 or not selected:
            st.warning('시작·종료일과 모델을 모두 선택하세요. 이전 조건은 유지됩니다.')
        else:
            new = {'sid': sid, 'start': period[0], 'end': period[1], 'models': selected}
            if new != st.session_state.get('pdm_conditions'):
                st.session_state.pop('pdm_picked', None)
                st.session_state['pdm_chart_epoch'] = st.session_state.get('pdm_chart_epoch', 0) + 1
                st.session_state.pop('pdm_report', None)
            st.session_state['pdm_conditions'] = new
    if 'pdm_conditions' not in st.session_state:
        st.info('왼쪽에서 조건 적용을 눌러 주세요.')
        st.stop()
    applied = st.session_state['pdm_conditions']
    st.caption(f"적용된 조건: {applied['start']} ~ {applied['end']} / {', '.join(applied['models'])}")
    return applied


# =================================================================
# select_failures(): 조건에 맞는 고장 기록만 고른다 (실습 13)
# =================================================================
# 종료 날짜에 하루를 더한 뒤 미만(<)으로 비교하면 종료 날짜의 마지막 시각도 포함된다.
# isin: 선택한 모델 목록에 포함되는지 검사한다.
# copy(): 선택 결과를 별도 DataFrame으로 만든다. 원본 Parquet은 변경하지 않는다.
def select_failures(sid, conditions, machines):
    df = with_model(checked_frame(sid, 'failures'), machines)
    start = pd.Timestamp(conditions['start'])
    end = pd.Timestamp(conditions['end']) + pd.Timedelta(days=1)
    # 기간 조건과 모델 조건을 따로 만든 뒤 합친다.
    in_period = df['datetime'].ge(start) & df['datetime'].lt(end)
    in_models = df['model'].isin(conditions['models'])
    selected = df.loc[in_period & in_models].copy()
    return selected


# =================================================================
# failure_counts(): 부품별 고장 기록 수를 센다 (실습 13 ~ 14)
# =================================================================
# groupby는 같은 부품끼리 묶고 size는 행 수를 센다. 고장 사건 수가 아니라 부품 기록 수이다.
# dropna=False: 부품명이 결측인 기록도 집계에 포함한다.
# reset_index는 그룹 키를 일반 열로 만든다. 반환 열은 failure, failure_count이다.
def failure_counts(df):
    counts = df.groupby('failure', dropna=False).size().reset_index(name='failure_count')
    counts['failure'] = counts.failure.fillna('미기록')
    return counts
