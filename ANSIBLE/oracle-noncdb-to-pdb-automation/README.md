# Oracle 19c Non-CDB to PDB Automation

This starter repository automates the DBMS_PDB plug-in method using GitLab CI and Ansible.

## What it does
- precheck host and database readiness
- run RMAN backup
- generate XML metadata with DBMS_PDB.DESCRIBE
- run compatibility checks
- create the PDB
- run noncdb_to_pdb.sql
- validate and produce a report
- trigger rollback on failure

## Required variables in GitLab
- TARGET_DB
- SOURCE_DB
- PDB_NAME
- SOURCE_ORACLE_HOME
- SOURCE_ORACLE_SID
- XML_DIR
- BACKUP_DIR
- FILE_NAME_CONVERT
- SSH_PRIVATE_KEY

## Notes
- Replace inventory IPs and Oracle paths before use.
- Add your real RMAN restore logic to shell/rollback.sh.
- Ensure the runner can reach the Oracle host over SSH.
