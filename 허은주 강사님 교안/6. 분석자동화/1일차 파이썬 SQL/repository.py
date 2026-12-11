import pandas as pd
from auto_pre_pro.db.connection import get_engine


def get_machines():
    engine = get_engine()

    # 설비 데이터를 설비 번호 순서로 조회한다.
    query = """
        SELECT
            machineid AS machine_id,
            model,
            age
        FROM pdm.pdm_machines
        ORDER BY machineid
    """

    # 조회 결과를 DataFrame으로 반환한다.
    return pd.read_sql(query, engine)