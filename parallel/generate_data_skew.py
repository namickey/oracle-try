"""order_dateに偏りのあるテストデータ(CSV)を出力する。

orders_skew.csvのorder_dateは、99%が2000-01-01、残り1%は1990～2025年のばらばらな日付。

使い方:
    python generate_data_skew.py                # 20万件ずつ、このファイルと同じフォルダに出力
    python generate_data_skew.py --rows 100000  # 件数を変える
"""
import argparse
import random
import sys
from datetime import datetime
from pathlib import Path

sys.dont_write_bytecode = True  # 下のimportで__pycache__を作らない

from generate_data import (DATE_FMT, DATETIME_FMT, customer_rows, order_rows,
                           random_datetime, write_csv)

SKEW_DATE = datetime(2000, 1, 1)


def other_datetime():
    """2000-01-01以外の日時を返す。"""
    while True:
        value = random_datetime(datetime(1990, 1, 1), datetime(2026, 1, 1))
        if value.date() != SKEW_DATE.date():
            return value


def skewed_order_rows(count):
    # ばらばらな日付にする行 (全体の1%) を、ファイル全体に散らして選ぶ
    others = set(random.sample(range(1, count + 1), count // 100))
    for row in order_rows(count, count):
        order_id = row[0]
        if order_id in others:
            created = other_datetime()
        else:
            created = random_datetime(SKEW_DATE, datetime(2000, 1, 2))
        row[2] = created.strftime(DATE_FMT)       # order_date
        row[9] = created.strftime(DATETIME_FMT)   # created_at
        yield row


def main():
    parser = argparse.ArgumentParser(description="偏りのあるテストデータCSVを出力する")
    parser.add_argument("--rows", type=int, default=200_000, help="各テーブルの件数")
    parser.add_argument("--out", type=Path, default=Path(__file__).parent, help="出力先フォルダ")
    args = parser.parse_args()

    random.seed(42)  # 毎回同じデータになるように固定
    args.out.mkdir(parents=True, exist_ok=True)

    write_csv(
        args.out / "customers_skew.csv",
        ["customer_id", "customer_name", "gender", "birth_date", "email",
         "prefecture", "rank_code", "point_balance", "registered_date", "updated_at"],
        customer_rows(args.rows),
    )
    write_csv(
        args.out / "orders_skew.csv",
        ["order_id", "customer_id", "order_date", "product_code", "quantity",
         "unit_price", "amount", "status", "payment_method", "created_at"],
        skewed_order_rows(args.rows),
    )


if __name__ == "__main__":
    main()
