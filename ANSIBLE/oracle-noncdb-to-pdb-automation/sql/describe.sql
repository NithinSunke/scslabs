set echo on feedback on serveroutput on
prompt === DBMS_PDB.DESCRIBE ===
whenever sqlerror exit sql.sqlcode
begin
  dbms_pdb.describe(
    pdb_descr_file => '&1'
  );
end;
/
exit
