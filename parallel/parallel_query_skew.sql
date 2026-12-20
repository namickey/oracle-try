
ALTER SESSION SET parallel_min_time_threshold = 10;

-- 統計情報の収集。
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'CUSTOMERS_SKEW')
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'ORDERS_SKEW')

-- この時点では、ORDERS_SKEWにヒストグラム統計は作成されない。
-- COL_USAGEテーブルに、カラムの使用履歴が記録されていないため。

SELECT 
       o.order_id, o.order_date, o.product_code, o.quantity, o.amount, o.status,
       c.customer_id, c.customer_name, c.prefecture, c.rank_code,
       h.prior_count, h.prior_amount,
       SUM(o.amount) OVER (PARTITION BY c.prefecture
                           ORDER BY o.order_date, o.order_id) AS pref_running_amount,
       RANK() OVER (PARTITION BY c.rank_code
                    ORDER BY o.amount DESC)                   AS amount_rank
  FROM orders_skew o
  LEFT JOIN customers_skew c
    ON c.customer_id = o.customer_id
  JOIN (SELECT o.order_id,
               COUNT(p.order_id)    AS prior_count,
               NVL(SUM(p.amount),0) AS prior_amount
          FROM orders_skew o
          LEFT JOIN orders_skew p
            ON p.product_code = o.product_code
           AND p.order_id     < o.order_id
         WHERE o.order_date = DATE '2000-01-01'
         GROUP BY o.order_id) h
    ON h.order_id = o.order_id
 WHERE o.order_date = DATE '2000-01-01'
 ORDER BY o.order_id, o.order_date, c.prefecture;

-- 上記は、非パラレル実行される。実行計画を確認する。
-- order_dateのNUM_DISTINCTが1,854個であるため、'2000-01-01'の指定により、均等割りで評価され、インデックススキャンとなる。
-- インデックススキャンではパラレル実行されない。

-- 上記より、COL_USAGEテーブルに、カラムの使用履歴が記録される。

EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'CUSTOMERS_SKEW')
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'ORDERS_SKEW')

-- この時点では、ORDERS_SKEWのorder_dateにヒストグラム統計が作成される。

SELECT 
       o.order_id, o.order_date, o.product_code, o.quantity, o.amount, o.status,
       c.customer_id, c.customer_name, c.prefecture, c.rank_code,
       h.prior_count, h.prior_amount,
       SUM(o.amount) OVER (PARTITION BY c.prefecture
                           ORDER BY o.order_date, o.order_id) AS pref_running_amount,
       RANK() OVER (PARTITION BY c.rank_code
                    ORDER BY o.amount DESC)                   AS amount_rank
  FROM orders_skew o
  LEFT JOIN customers_skew c
    ON c.customer_id = o.customer_id
  JOIN (SELECT o.order_id,
               COUNT(p.order_id)    AS prior_count,
               NVL(SUM(p.amount),0) AS prior_amount
          FROM orders_skew o
          LEFT JOIN orders_skew p
            ON p.product_code = o.product_code
           AND p.order_id     < o.order_id
         WHERE o.order_date = DATE '2000-01-01'
         GROUP BY o.order_id) h
    ON h.order_id = o.order_id
 WHERE o.order_date = DATE '2000-01-01'
 ORDER BY o.order_id, o.order_date, c.prefecture;

 -- パラレル実行される
 -- ヒストグラム統計が作成されたことで、'2000-01-01'が指定されてもフルスキャンとなる。
 -- フルスキャンならば、パラレル実行される。

 -- また以下の条件の変更や、使用しているマシンスペックによっても、パラレル実行/非パラレル実行が、想定通りに切り替わるかどうかは、変化する見込み。
   -- データ数は、各テーブル20万件ずつ。
   -- parallel_min_time_threshold = 10;
