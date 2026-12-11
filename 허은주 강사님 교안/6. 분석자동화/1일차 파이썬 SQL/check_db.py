"""
2. DB연결 — 4. DB 연결 확인
실행: uv run python -m auto_pre_pro.scripts.check_db
"""
from sqlalchemy import text

from auto_pre_pro.db.connection import get_engine


def main():
    engine = get_engine()

    # DB에 연결하고, 사용이 끝나면 연결을 반환한다.
    with engine.connect() as conn:
        result = conn.execute(text("SELECT current_database()"))
        print("현재 DB:", result.scalar())  # 조회 결과에서 DB 이름을 꺼낸다.


if __name__ == "__main__":
    main()  # 이 파일을 실행했을 때 연결 확인을 시작한다.
