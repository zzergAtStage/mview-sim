#!/bin/bash
set -euo pipefail

echo ">> [init] Ensuring APP_USER=${APP_USER:-MVOWNER} exists in XEPDB1..."
sqlplus -s / as sysdba <<'SQL'
WHENEVER SQLERROR EXIT SQL.SQLCODE
ALTER SESSION SET CONTAINER = XEPDB1;
SQL

# Create/ensure the APP_USER
sqlplus -s / as sysdba <<SQL
WHENEVER SQLERROR EXIT SQL.SQLCODE
DECLARE
  v_cnt NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_cnt FROM dba_users WHERE username = UPPER('${APP_USER}');
  IF v_cnt = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER ${APP_USER} IDENTIFIED BY "${APP_USER_PASSWORD}"';
  END IF;
  -- Minimum grants + quota for app schema
  EXECUTE IMMEDIATE 'ALTER USER ${APP_USER} ACCOUNT UNLOCK';
  EXECUTE IMMEDIATE 'ALTER USER ${APP_USER} QUOTA UNLIMITED ON USERS';
  EXECUTE IMMEDIATE 'GRANT CONNECT, RESOURCE TO ${APP_USER}';
  EXECUTE IMMEDIATE 'GRANT CREATE VIEW, CREATE SEQUENCE, CREATE TRIGGER, CREATE PROCEDURE TO ${APP_USER}';
END;
/
SQL

echo ">> [init] Running schema DDL as ${APP_USER} on XEPDB1 ..."
sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 @/container-entrypoint-initdb.d/01_schema.sql

echo ">> [init] Seeding demo data as ${APP_USER} ..."
sqlplus -s ${APP_USER}/${APP_USER_PASSWORD}@XEPDB1 @/container-entrypoint-initdb.d/02_seed.sql

echo ">> [init] Done."
