set echo on feedback on serveroutput on
whenever sqlerror exit sql.sqlcode
column compatible new_value compatible
prompt === Plug Compatibility Check ===
declare
  l_ok boolean;
begin
  l_ok := dbms_pdb.check_plug_compatibility(
             pdb_descr_file => '&1',
             pdb_name       => '&2');
  if l_ok then
    dbms_output.put_line('Compatibility check passed.');
  else
     raise_application_error(-20001, 'Compatibility check failed.');
  end if;
end;
/
select name, cause, message, status from pdb_plug_in_violations order by name;
exit
