"""
실습 07. 표 표시
실행: uv run streamlit run src/auto_pre_pro/practice/streamlit/07_dataframe.py
"""
import pandas as pd
import streamlit as st

st.set_page_config(layout="wide")
st.title("DataFrame 표시")

# 7-1. 실습용 DataFrame
df = pd.DataFrame({
    "machine_id": ["1", "2", "3", "4"],
    "model": ["model1", "model1", "model2", "model2"],
    "datetime": pd.to_datetime([
        "2015-01-01 00:00",
        "2015-01-01 01:00",
        "2015-01-01 02:00",
        "2015-01-01 03:00",
    ]),
    "vibration": [39.2481, 40.1237, 41.3902, 43.2115],
})

# 7-2. st.dataframe(): 정렬·스크롤·열 너비 조절이 가능한 표
st.dataframe(
    df,
    hide_index=True,    # 왼쪽 행 번호 숨김
    height=200,         # 표 높이(픽셀)
    width="stretch",    # 부모 영역 너비에 맞춤
    column_config={     # 화면에 보이는 열 이름과 표시 형식만 바꾼다.
        "machine_id": st.column_config.TextColumn("설비 ID"),
        "model": st.column_config.TextColumn("모델"),
        "datetime": st.column_config.DatetimeColumn(
            "측정 시각",
            format="YYYY-MM-DD HH:mm",
        ),
        "vibration": st.column_config.NumberColumn(
            "진동",
            format="%.2f",  # 소수점 둘째 자리
        ),
    },
)

# column_config를 적용해도 실제 열 이름은 바뀌지 않는다.
st.write("원본 컬럼:", df.columns.tolist())

# 7-3. st.table(): 정렬·스크롤이 없는 정적인 표
st.subheader("st.table 비교")
st.table(df.head(3))
