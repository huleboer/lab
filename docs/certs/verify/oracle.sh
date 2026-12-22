#!/bin/bash
# oracle.sh - check the Oracle OCP DBA exercises (docs/certs/oracle.md) on db1. Read-only.
# Run as root (mklab ssh oracle root@db1); it invokes sqlplus/lsnrctl as the oracle user.
#   mklab ssh oracle root@db1 'bash -s' < docs/certs/verify/oracle.sh
pass=0 fail=0
ck() { local l=$1 want=$2; shift 2
    if "$@" 2>/dev/null | grep -qi "$want"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
q() { su - oracle -c "sqlplus -s / as sysdba" <<SQL
set heading off feedback off pagesize 0
$1
exit
SQL
}
lsnr() { su - oracle -c "lsnrctl status"; }
javav() { su - oracle -c "java -version" 2>&1; }

ck "listener on 1521"   "READY"      lsnr
ck "FREEPDB1 open"      "READ WRITE" q "SELECT open_mode FROM v\$pdbs WHERE name='FREEPDB1';"
ck "PDB2 created"       "PDB2"       q "SELECT name FROM v\$pdbs WHERE name='PDB2';"
ck "ARCHIVELOG mode"    "ARCHIVELOG" q "SELECT log_mode FROM v\$database;"
ck "tablespace APPDATA" "APPDATA"    q "ALTER SESSION SET CONTAINER=FREEPDB1; SELECT tablespace_name FROM dba_tablespaces WHERE tablespace_name='APPDATA';"
ck "user APPUSER"       "APPUSER"    q "ALTER SESSION SET CONTAINER=FREEPDB1; SELECT username FROM dba_users WHERE username='APPUSER';"
ck "profile APP_PROF"   "APP_PROF"   q "ALTER SESSION SET CONTAINER=FREEPDB1; SELECT DISTINCT profile FROM dba_profiles WHERE profile='APP_PROF';"
ck "RMAN backup exists" "COMPLETED"  q "SELECT status FROM v\$rman_backup_job_details WHERE ROWNUM=1;"
ck "JDK 21"             "21"         javav

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
