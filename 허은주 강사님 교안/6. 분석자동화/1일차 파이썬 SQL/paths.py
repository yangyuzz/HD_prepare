"""
사용: 다른 파일에서 import한다. 이 파일은 직접 실행하지 않는다.
"""
from pathlib import Path

# 이 파일에서 두 단계 위의 auto_pre_pro 폴더를 찾는다.
PACKAGE_DIR = Path(__file__).resolve().parent.parent
# auto_pre_pro에서 두 단계 위의 프로젝트 폴더를 찾는다.
ROOT_DIR = PACKAGE_DIR.parent.parent
# SQL 파일을 모아 둔 폴더
SQL_DIR = PACKAGE_DIR / "sql"

# 프로젝트 폴더의 .env 파일 경로를 정한다.
ENV_FILE = ROOT_DIR / ".env"
