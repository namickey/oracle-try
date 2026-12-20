# parallel実行の検証

## ファイル

| ファイル | 内容 |
| --- | --- |
| ddl.sql | CUSTOMERS、ORDERSテーブルの作成 (各10項目) |
| generate_data.py | テストデータCSVの出力 (MS932、各10万件) |
| customers.ctl / orders.ctl | SQL*Loaderの制御ファイル |
| parallel_query.sql | シリアル実行とparallel実行、および検証用SQL |

## 前提確認

```
-- Parallel executionが使えるか確認する (TRUEなら可。SEはFALSE)
SELECT value FROM v$option WHERE parameter = 'Parallel execution';

SELECT banner_full FROM v$version;
```

## 手順 (このフォルダで実行)

1. `ddl.sql` を実行してテーブルを作成する
2. `python generate_data.py` でCSVを出力する
3. トランケートする
```
truncate table customers;
truncate table orders;
```
4. SQL DeveloperでCSVデータをロードする
5. SQL Developerで `parallel_query.sql` を確認していく

## 注意

- Parallel executionはEnterprise Editionの機能で、Standard Editionでは使えない
- 件数が少ないとparallel実行の方が遅くなることがある。速度を比べる場合は `python generate_data.py --rows 1000000` のように件数を増やす
- 制御ファイルは `TRUNCATE` 指定なので、ロードするたびにテーブルの中身が入れ替わる
