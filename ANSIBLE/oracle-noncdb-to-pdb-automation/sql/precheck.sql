whenever oserror exit failure rollback
whenever sqlerror exit sql.sqlcode rollback
set echo on
set heading on
set pagesize 100
set linesize 200
set pages 100 lines 200 feedback on heading on
prompt === Precheck ===
select name, open_mode, database_role, cdb from v$database;
select instance_name, status from v$instance;
show parameter compatible
