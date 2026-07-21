set echo on feedback on serveroutput on
prompt === CREATE PLUGGABLE DATABASE ===
whenever sqlerror exit sql.sqlcode

create pluggable database &1
  using '&2'
  nocopy TEMPFILE REUSE;

alter pluggable database &1 open;

exit