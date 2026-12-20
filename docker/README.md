oracle公式のDockerイメージを使ってDB起動する。
https://github.com/oracle/docker-images/tree/main/OracleDatabase/SingleInstance

# ビルド済みイメージのダウンロード
```shell
以下にブラウザからログインする。認証情報はOracleアカウントと同じ
https://container-registry.oracle.com/

ログイン後、認証トークンを発行する。
右上のアカウントのAuth Tokenをクリックして、発行する。

ブラウザで、database/enterpriseのリポジトリに移動し、以下の規約に同意する。
Oracle Container Registry からダウンロードする前に、オラクル標準の条件および規制に同意する必要があります。次のページに記載されたライセンス契約をよくお読みください。


コマンドプロンプトでログインする。以下、ユーザ名はメールアドレス。パスワードは認証トークンを設定する。
docker login container-registry.oracle.com

docker pull container-registry.oracle.com/database/enterprise:19.3.0.0

docker run -d --name oracledb -p 1521:1521 -e ORACLE_PWD=admin container-registry.oracle.com/database/enterprise:19.3.0.0
```

## もしくはdockerイメージを作成する場合
```shell
以下、gitbashで実行する

git clone https://github.com/oracle/docker-images.git
cd docker-images/OracleDatabase/SingleInstance/dockerfiles

# 23ai Free
./buildContainerImage.sh -v 23.26.0 -f

# 19c Enterprise Edition
`LINUX.X64_193000_db_home.zip`をOracleからダウンロードして、19.3.0フォルダに配置する。
./buildContainerImage.sh -v 19.3.0 -e

# コンテナ起動
docker run -d --name oracledb -p 1521:1521 -e ORACLE_PWD=admin oracle/database:23.26.0-free

# 19cは起動しない。作成したイメージのOracle本体が正しくインストールされていない。
# ビルド済みのイメージを使う必要がある。
docker run -d --name oracledb -p 1521:1521 -e ORACLE_PWD=admin oracle/database:19.3.0-ee
```

## 全てのユーザにパスワード設定
```shell
docker exec -it oracledb bash
bash setPassword.sh admin
```

## SQLPLUSでDB接続(CDBに接続)
```shell
docker exec -it oracledb sqlplus sys/admin@//localhost:1521/ORCLCDB as sysdba

docker exec -it oracledb sqlplus / as sysdba
```

## SQLPLUSでDB接続(PDBに接続)
```shell
docker exec -it oracledb sqlplus sys/admin@//localhost:1521/orclpdb1 as sysdba
docker exec -it oracledb sqlplus system/admin@//localhost:1521/orclpdb1

docker exec -it oracledb bash
sqlplus system/admin@//localhost/orclpdb1

docker exec -it oracledb bash
sqlplus system/admin@//localhost/FREEPDB1

```

```sql
PDBに接続していれば、PDBのサービス名だけが表示される。CDBに接続していれば、全てのサービス名が表示される。
SELECT con_id, name FROM v$active_services ORDER BY con_id, name;

接続しているインスタンス名（サービス名）の確認
select instance_name from V$instance;

PDBのインスタンス名（サービス名）の確認
select pdb_name from cdb_pdbs;
```

接続情報
ホスト名：localhost
ポート：1521
ユーザ：system
パスワード：admin
PDBサービス名：ORCLPDB1

接続情報
ホスト名：localhost
ポート：1521
ユーザ：system
パスワード：admin
PDBサービス名：FREEPDB1

## APPユーザ作成
```
CREATE USER "APP" IDENTIFIED BY "APP";
ALTER USER "APP" DEFAULT TABLESPACE "USERS" TEMPORARY TABLESPACE "TEMP" ACCOUNT UNLOCK ;
GRANT CREATE SESSION TO "APP";
GRANT UNLIMITED TABLESPACE TO "APP";
GRANT CREATE TABLE TO "APP";
```

```shell
APPユーザでログイン
docker exec -it oracledb sqlplus APP/APP@//localhost:1521/orclpdb1
```

## テーブル作成
```
CREATE TABLE KOKYAKU (
    "KOKYAKU_ID"   VARCHAR2(10) NOT NULL,
    "NAME" VARCHAR2(60),
    "JUSHO" VARCHAR2(100),
    "CREATED_AT" DATE,
    CONSTRAINT "KOKYAKU_PK" PRIMARY KEY ( "KOKYAKU_ID" )
);
```


