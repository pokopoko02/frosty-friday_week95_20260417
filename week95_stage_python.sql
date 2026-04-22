-- ============================================
-- Frosty Friday Week 95 — Data Loading & Staging
-- Python スクリプトをステージにアップロードしてストアドプロシージャから呼び出す
-- ============================================


-- ============================================
-- セットアップ
-- ============================================
CREATE DATABASE IF NOT EXISTS frosty_db;
CREATE SCHEMA   IF NOT EXISTS frosty_db.week95;
CREATE WAREHOUSE IF NOT EXISTS frosty_wh WITH WAREHOUSE_SIZE = 'XSMALL';
USE SCHEMA frosty_db.week95;


-- ============================================
-- Step 1: ステージ作成
-- ============================================
CREATE OR REPLACE STAGE frosty_stage;


-- ============================================
-- Step 2: success.py をステージにアップロード
-- ============================================
-- Snowsight UI からアップロード：
--   Data → Databases → frosty_db → week95 → Stages → FROSTY_STAGE
--   → 右上「+Files」→ success.py を選択 → Upload

-- アップロード確認
LIST @frosty_stage;

-- 豆知識: ステージに置いたファイルは SQL で直接中身を見られる
SELECT $1 FROM @frosty_stage/success.py;


-- ============================================
-- Step 3: ストアドプロシージャ作成
-- ============================================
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


-- ============================================
-- Step 4: 実行 → "Congratulations!"
-- ============================================
CALL frosty_challenge();


-- ============================================
-- 豆知識: Directory Table
-- ステージ内のファイル情報をテーブルとしてクエリできる
-- ============================================
ALTER STAGE frosty_stage SET DIRECTORY = (ENABLE = TRUE);
ALTER STAGE frosty_stage REFRESH;
SELECT * FROM DIRECTORY(@frosty_stage);


-- ============================================
-- お片付け
-- ============================================
DROP PROCEDURE IF EXISTS frosty_db.week95.frosty_challenge();
DROP STAGE     IF EXISTS frosty_db.week95.frosty_stage;
DROP SCHEMA    IF EXISTS frosty_db.week95;
DROP DATABASE  IF EXISTS frosty_db;
DROP WAREHOUSE IF EXISTS frosty_wh;
