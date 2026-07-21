set echo on feedback on serveroutput on
prompt === noncdb_to_pdb.sql ===
alter session set container = &1;
@?/rdbms/admin/noncdb_to_pdb.sql
exit
