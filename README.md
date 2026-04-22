# Frosty Friday Week 95 — Data Loading & Staging

[Week 95 の課題ページ](https://www.frostyfri.day/en/challenges/blog/2024/05/24/week-95-data-loading-staging)

## 課題

Python スクリプトを Snowflake のステージにアップロードし、ストアドプロシージャから呼び出して `"Congratulations!"` を返す。

## 解法の概要

1. `success.py` を作成（`success()` 関数で `'Congratulations!'` を返す）
2. Snowflake の名前付きステージを作成
3. Snowsight UI から `success.py` をステージにアップロード
4. ストアドプロシージャを `IMPORTS` でステージ上のファイルを参照するよう定義
5. プロシージャの中で `from success import success` してハンドラから呼び出し

## ファイル

| ファイル | 内容 |
|---|---|
| `success.py` | ステージにアップロードする Python ファイル |
| `week95_stage_python.sql` | セットアップから実行・お片付けまで通しの SQL |

## 実行手順

### 1. SQL を Snowsight に貼り付けてセットアップを実行

```sql
CREATE DATABASE IF NOT EXISTS frosty_db;
CREATE SCHEMA   IF NOT EXISTS frosty_db.week95;
CREATE WAREHOUSE IF NOT EXISTS frosty_wh WITH WAREHOUSE_SIZE = 'XSMALL';
USE SCHEMA frosty_db.week95;

CREATE OR REPLACE STAGE frosty_stage;
```

### 2. `success.py` を Snowsight UI からアップロード

```
Data → Databases → frosty_db → week95 → Stages → FROSTY_STAGE
→ 右上「+Files」→ success.py を選択 → Upload
```

### 3. ストアドプロシージャ作成

```sql
CREATE OR REPLACE PROCEDURE frosty_challenge()
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.9'
PACKAGES = ('snowflake-snowpark-python')
IMPORTS = ('@frosty_stage/success.py')
HANDLER = 'func'
AS
$$
from success import success

def func(session):
    r = success()
    return r
$$;
```

### 4. 実行

```sql
CALL frosty_challenge();
-- → "Congratulations!"
```

## ポイント

- `IMPORTS` パラメータでステージ上のファイルを指定することで、プロシージャ内で Python モジュールとして読み込める
- `HANDLER` で呼び出す関数を指定（今回は `func`）
- AS 内で `from success import success` してインポートした関数を呼び出す

## 豆知識

### ステージのファイルを直接クエリ

```sql
SELECT $1 FROM @frosty_stage/success.py;
```

### Directory Table

```sql
ALTER STAGE frosty_stage SET DIRECTORY = (ENABLE = TRUE);
ALTER STAGE frosty_stage REFRESH;
SELECT * FROM DIRECTORY(@frosty_stage);
```

ファイルのパス・サイズ・更新日時・ハッシュ値がテーブルとして返ってくる。

### インラインでも書ける

外部ファイルを使わず AS の中に直接 Python を書くこともできる。

```sql
CREATE OR REPLACE PROCEDURE frosty_challenge_inline()
RETURNS STRING
LANGUAGE PYTHON
RUNTIME_VERSION = '3.9'
PACKAGES = ('snowflake-snowpark-python')
HANDLER = 'run'
AS
$$
def run(session):
    return "Congratulations!"
$$;
```

コードが大きくなる場合はステージ方式で外部ファイル管理した方が扱いやすい。
