#!/usr/bin/env bash
set -euo pipefail
SID="${1:?source SID required}"
BACKUP_DIR="${2:?backup dir required}"
export ORACLE_SID="$SID"
export ORAENV_ASK=NO
if command -v oraenv >/dev/null 2>&1; then
  . oraenv >/dev/null 2>&1 || true
fi
mkdir -p "$BACKUP_DIR"
rman target / <<EOF
run {
  allocate channel c1 device type disk;
  backup as compressed backupset database format '$BACKUP_DIR/${SID}_%U.bkp';
  backup archivelog all format '$BACKUP_DIR/${SID}_arch_%U.bkp';
  release channel c1;
}
EOF
