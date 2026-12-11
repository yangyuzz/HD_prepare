"""
6. Streamlit 기초 — 실습 12·14의 공통 파일
사용: practice/streamlit의 12·14 실행 파일에서 import한다. 이 파일은 직접 실행하지 않는다.
"""
import pandas as pd
import streamlit as st
from auto_pre_pro.app.snapshot_ui import (
    source_panel, checked_frame, failure_conditions, select_failures,
)


# =================================================================
# show_input(): 스냅샷의 표를 골라 크기·미리보기·자료형·결측 수를 표시한다 (실습 12)
# =================================================================
# head(100)은 화면에 보여 주는 행 수만 줄인다. 원본의 행을 삭제하지 않는다.
# metric은 숫자를 표시하는 위젯이다. 여기서는 데이터 크기(행 수·열 수)를 표시한다.
def show_input():
    st.title('입력 데이터 확인')
    sid, meta = source_panel()
    name = st.selectbox('DataFrame 선택', ['machines', 'failures', 'telemetry'])
    df = checked_frame(sid, name)
    a, b = st.columns(2)
    a.metric('행 수', f'{len(df):,}')
    b.metric('열 수', len(df.columns))
    st.caption('DataFrame은 행과 열로 구성된 pandas 데이터 구조입니다.')
    st.dataframe(df.head(100), hide_index=True, width='stretch')
    schema = pd.DataFrame({'column': df.columns, 'dtype': df.dtypes.astype(str).values, 'missing': df.isna().sum().values})
    st.subheader('열·자료형·결측 개수')
    st.dataframe(schema, hide_index=True, width='stretch')
    with st.expander('입력 버전 metadata'):
        st.json(meta)
    st.info('파일을 읽음')


# =================================================================
# prepare_failures(): 스냅샷 ID·적용 조건·조건에 맞는 고장 기록을 반환한다 (실습 14)
# =================================================================
# snapshot_ui.py의 source_panel(), checked_frame(), failure_conditions(), select_failures()를 사용한다.
# 반환값 (sid, conditions, df)를 호출한 곳에서 세 변수로 받는다.
# spinner는 처리 중이라는 안내이며 데이터 처리 방법을 바꾸지 않는다.
def prepare_failures():
    sid, meta = source_panel()
    machines = checked_frame(sid, 'machines')
    conditions = failure_conditions(sid, meta, machines)
    with st.spinner('저장된 추출본에서 조건 적용 중'):
        df = select_failures(sid, conditions, machines)
    return (sid, conditions, df)
