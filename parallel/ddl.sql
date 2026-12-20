-- parallel実行検証用テーブル (各10項目)
-- 再実行する場合は、先に以下を実行する
--   DROP TABLE orders PURGE;
--   DROP TABLE customers PURGE;

CREATE TABLE customers (
    customer_id     NUMBER(10)          NOT NULL,
    customer_name   VARCHAR2(50 CHAR)   NOT NULL,
    gender          CHAR(1 CHAR),
    birth_date      DATE,
    email           VARCHAR2(100 CHAR),
    prefecture      VARCHAR2(20 CHAR),
    rank_code       VARCHAR2(10 CHAR),
    point_balance   NUMBER(10),
    registered_date DATE                NOT NULL,
    updated_at      DATE                NOT NULL,
    CONSTRAINT pk_customers PRIMARY KEY (customer_id)
);

-- 駆動表。order_dateで絞り込む
-- customer_idは、LEFT JOINで不一致行が出るように外部キー制約を付けない
CREATE TABLE orders (
    order_id        NUMBER(10)          NOT NULL,
    customer_id     NUMBER(10)          NOT NULL,
    order_date      DATE                NOT NULL,
    product_code    VARCHAR2(10 CHAR)   NOT NULL,
    quantity        NUMBER(5)           NOT NULL,
    unit_price      NUMBER(10)          NOT NULL,
    amount          NUMBER(12)          NOT NULL,
    status          VARCHAR2(10 CHAR)   NOT NULL,
    payment_method  VARCHAR2(10 CHAR),
    created_at      DATE                NOT NULL,
    CONSTRAINT pk_orders PRIMARY KEY (order_id)
);
