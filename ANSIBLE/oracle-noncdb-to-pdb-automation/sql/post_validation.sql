set pages 100 lines 200 feedback on
prompt === Post Validation ===
select name, open_mode, restricted, con_id from v$pdbs where name = upper('&1');
select status, count(*) cnt from dba_objects group by status order by status;
select name, cause, type, message, status from pdb_plug_in_violations order by name;
set pagesize 100 linesize 200
col container_name for a15
col comp_id for a15
col comp_name for a35
col version for a10
col status for a10
SELECT
    c.name              AS container_name,
    r.comp_id,
    r.comp_name,
    r.version,
    r.status,
    r.modified
FROM cdb_registry r
JOIN v$containers c
  ON c.con_id = r.con_id
ORDER BY c.con_id, r.comp_name;
