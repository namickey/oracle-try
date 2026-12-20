-- parallel実行の検証 (SQL*Plus)
-- 前提: データロード済み。V$ビューとDBMS_XPLAN.DISPLAY_CURSORを参照できる権限が必要

-- 権限を付与する。
-- sysユーザでPDB接続して、権限を付与する。
GRANT SELECT_CATALOG_ROLE TO APP;

-- sysユーザでPDB接続して、
ALTER SESSION SET CONTAINER = ORCLPDB1;
SHOW PARAMETER parallel_degree_policy
ALTER SYSTEM SET parallel_degree_policy = AUTO SCOPE = BOTH;
SHOW PARAMETER parallel_degree_policy

-- Parallel executionが使えるか確認する (TRUEなら可。SEはFALSE)
SELECT value FROM v$option WHERE parameter = 'Parallel execution';

-- パラレル実行可否の確認。pq_statusがENABLEDならば可能
SELECT pq_status, pdml_status, pddl_status
  FROM v$session
 WHERE sid = SYS_CONTEXT('USERENV', 'SID');
-- もしENABLEDでないならば、設定を変更する
ALTER SESSION ENABLE PARALLEL QUERY;


-- 以下、検証用。APPユーザで接続

-- 統計情報の収集
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'CUSTOMERS')
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'ORDERS')

-- 閾値を一時的にデフォルト10秒から1秒に下げる。
ALTER SESSION SET parallel_min_time_threshold = 1;

-- 以下SQLの実行計画を取得する。おそらく20万件データでは、パラレル実行されるはず。
SELECT
       o.order_id, o.order_date, o.product_code, o.quantity, o.amount, o.status,
       c.customer_id, c.customer_name, c.prefecture, c.rank_code,
       h.prior_count, h.prior_amount,
       SUM(o.amount) OVER (PARTITION BY c.prefecture
                           ORDER BY o.order_date, o.order_id) AS pref_running_amount,
       RANK() OVER (PARTITION BY c.rank_code
                    ORDER BY o.amount DESC)                   AS amount_rank
  FROM orders o
  LEFT JOIN customers c
    ON c.customer_id = o.customer_id
  JOIN (SELECT o.order_id,
           COUNT(p.order_id)    AS prior_count,
           NVL(SUM(p.amount),0) AS prior_amount
      FROM orders o
      LEFT JOIN orders p
        ON p.product_code = o.product_code
       AND p.order_date   < o.order_date
     GROUP BY o.order_id) h
    ON h.order_id = o.order_id
 ORDER BY  o.order_id,o.order_date, c.prefecture;

-- 閾値を一時的にデフォルト10秒から30秒に上げる。
ALTER SESSION SET parallel_min_time_threshold = 1;

-- 以下SQLの実行計画を取得する。おそらく20万件データでは、シングル実行に変わるはず。
SELECT
       o.order_id, o.order_date, o.product_code, o.quantity, o.amount, o.status,
       c.customer_id, c.customer_name, c.prefecture, c.rank_code,
       h.prior_count, h.prior_amount,
       SUM(o.amount) OVER (PARTITION BY c.prefecture
                           ORDER BY o.order_date, o.order_id) AS pref_running_amount,
       RANK() OVER (PARTITION BY c.rank_code
                    ORDER BY o.amount DESC)                   AS amount_rank
  FROM orders o
  LEFT JOIN customers c
    ON c.customer_id = o.customer_id
  JOIN (SELECT o.order_id,
           COUNT(p.order_id)    AS prior_count,
           NVL(SUM(p.amount),0) AS prior_amount
      FROM orders o
      LEFT JOIN orders p
        ON p.product_code = o.product_code
       AND p.order_date   < o.order_date
     GROUP BY o.order_id) h
    ON h.order_id = o.order_id
 ORDER BY  o.order_id,o.order_date, c.prefecture;







