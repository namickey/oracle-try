"""parallel実行検証用のテストデータ(CSV)を出力する。

使い方:
    python generate_data.py                 # 10万件ずつ、このファイルと同じフォルダに出力
    python generate_data.py --rows 1000000  # 件数を増やす
"""
import argparse
import csv
import random
from datetime import datetime, timedelta
from pathlib import Path

PREFECTURES = ["北海道", "宮城県", "東京都", "神奈川県", "愛知県", "京都府", "大阪府", "広島県", "福岡県", "沖縄県"]
RANKS = ["BRONZE", "SILVER", "GOLD", "PLATINUM"]
STATUSES = ["NEW", "PAID", "SHIPPED", "CANCELED"]
PAYMENTS = ["CARD", "BANK", "CASH", "POINT"]

DATE_FMT = "%Y-%m-%d"
DATETIME_FMT = "%Y-%m-%d %H:%M:%S"


def random_datetime(start, end):
    """start以上end未満のランダムな日時を返す。"""
    seconds = int((end - start).total_seconds())
    return start + timedelta(seconds=random.randrange(seconds))


def customer_rows(count):
    for customer_id in range(1, count + 1):
        registered = random_datetime(datetime(2020, 1, 1), datetime(2025, 1, 1))
        updated = random_datetime(registered, datetime(2027, 1, 1))
        yield [
            customer_id,
            f"顧客{customer_id:07d}",
            random.choice("MF"),
            random_datetime(datetime(1950, 1, 1), datetime(2006, 1, 1)).strftime(DATE_FMT),
            f"user{customer_id}@example.com",
            random.choice(PREFECTURES),
            random.choice(RANKS),
            random.randrange(100_000),
            registered.strftime(DATE_FMT),
            updated.strftime(DATETIME_FMT),
        ]


def order_rows(count, customer_count):
    # 約5%は存在しないcustomer_idにして、LEFT JOINの不一致行を作る
    max_customer_id = customer_count + max(1, customer_count // 20)
    for order_id in range(1, count + 1):
        created = random_datetime(datetime(2025, 1, 1), datetime(2027, 1, 1))
        quantity = random.randint(1, 10)
        unit_price = random.randint(1, 500) * 100
        yield [
            order_id,
            random.randint(1, max_customer_id),
            created.strftime(DATE_FMT),
            f"P{random.randint(1, 500):05d}",
            quantity,
            unit_price,
            quantity * unit_price,
            random.choice(STATUSES),
            random.choice(PAYMENTS),
            created.strftime(DATETIME_FMT),
        ]


def write_csv(path, header, rows):
    with path.open("w", encoding="ms932", newline="") as f:
        writer = csv.writer(f, lineterminator="\n")
        writer.writerow(header)
        writer.writerows(rows)
    print(f"出力: {path}")


def main():
    parser = argparse.ArgumentParser(description="テストデータCSVを出力する")
    parser.add_argument("--rows", type=int, default=200_000, help="各テーブルの件数")
    parser.add_argument("--out", type=Path, default=Path(__file__).parent, help="出力先フォルダ")
    args = parser.parse_args()

    random.seed(42)  # 毎回同じデータになるように固定
    args.out.mkdir(parents=True, exist_ok=True)

    write_csv(
        args.out / "customers.csv",
        ["customer_id", "customer_name", "gender", "birth_date", "email",
         "prefecture", "rank_code", "point_balance", "registered_date", "updated_at"],
        customer_rows(args.rows),
    )
    write_csv(
        args.out / "orders.csv",
        ["order_id", "customer_id", "order_date", "product_code", "quantity",
         "unit_price", "amount", "status", "payment_method", "created_at"],
        order_rows(args.rows, args.rows),
    )


if __name__ == "__main__":
    main()
