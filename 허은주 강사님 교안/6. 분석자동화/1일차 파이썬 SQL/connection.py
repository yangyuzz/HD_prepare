"""
2. DB연결 — 3. DB 연결 함수
사용: db/repository.py와 scripts의 실행 파일에서 import한다. 이 파일은 직접 실행하지 않는다.
"""
from pathlib import Path

from dotenv import dotenv_values
from sqlalchemy import URL, create_engine


def get_engine():
    # 프로젝트 루트에 있는 .env 파일에서 접속정보를 읽는다.
    config = dotenv_values(Path.cwd() / ".env")

    # 접속정보를 항목별로 넣어 DB 주소를 만든다.
    url = URL.create(
        "postgresql+psycopg",
        username=config["DB_USER"],
        password=config["DB_PASSWORD"],
        host=config["DB_HOST"],
        port=int(config["DB_PORT"]),  # 포트 번호를 숫자로 바꾼다.
        database=config["DB_NAME"],
    )

    # DB 연결을 관리하는 엔진을 반환한다.
    return create_engine(url, pool_pre_ping=True)
