"""
2. DB연결 — 6. 조회 결과 확인
실행: uv run python -m auto_pre_pro.scripts.load_machines
"""
from auto_pre_pro.db.repository import get_machines


def main():
    df = get_machines()
    print(df.head()) 
    print("행 수, 열 수:", df.shape)  
    print() 
    print("행 수:", len(df))  
    print("열 수:", len(df.columns))  
    print(df.isna().sum())  
    print(df.dtypes)  


if __name__ == "__main__":
    main()
