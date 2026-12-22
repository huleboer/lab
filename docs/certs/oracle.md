# Oracle Certified Professional — Database Administration

**Lab:** `oracle` (`mklab up oracle`) — Oracle AI Database Free (26ai) on RHEL 9: a
container database `FREE` with a pluggable database `FREEPDB1`, the listener on `1521`,
and JDK 21 for the Java track. Work on `db1`:

```
mklab ssh oracle root@db1
su - oracle
sqlplus / as sysdba                 # OS authentication, no password
```

(The SYS/SYSTEM/PDBADMIN password is the `ORACLE_PASSWORD` you set;
`sqlplus system@//db1.oracle.lab.internal:1521/FREEPDB1`.)

**Official certification:** Oracle Database Administration — Oracle University certification
catalog: <https://www.oracle.com/a/ocom/docs/ou-certification-catalog.pdf>. Confirm the
exact exam and its topic weights on Oracle's site before booking — the codes have moved:

- **Oracle Database 23ai Administration** — Associate **1Z0-182**, Professional **1Z0-183**
  (the current AI Database path).
- **Oracle Database Administration** (19c path) — I **1Z0-082**, II (OCP) **1Z0-083**.

The exams are multiple-choice, but the skills are hands-on; the exercises below cover the
standard DBA domains (multitenant, storage, backup & recovery, users/security, Data Pump,
performance, networking) that are stable across these versions. Oracle publishes the
authoritative per-topic list on each exam's page — this guide does not reproduce weights.

**How to use this file:** do an exercise as shown, then run:

```
mklab ssh oracle root@db1 'bash -s' < docs/certs/verify/oracle.sh
```

---

## Multitenant architecture

*CDB/PDB; create, clone, plug/unplug, open/close PDBs.*

**Exercises.** 1) Show the CDB and its PDBs. 2) Create a new PDB `PDB2` from the seed.
3) Open it and save state so it auto-opens.

```sql
-- sqlplus / as sysdba
SELECT name, cdb FROM v$database;
SHOW PDBS;
CREATE PLUGGABLE DATABASE PDB2 ADMIN USER padmin IDENTIFIED BY Welcome1
  FILE_NAME_CONVERT=('pdbseed','PDB2');
ALTER PLUGGABLE DATABASE PDB2 OPEN;
ALTER PLUGGABLE DATABASE PDB2 SAVE STATE;
```

## Storage, users, security

*Tablespaces and datafiles; users, roles, profiles, privileges.*

**Exercises.** In `FREEPDB1`: 1) A tablespace `APPDATA`. 2) A user `APPUSER` in it with a
quota, `CREATE SESSION` and a role. 3) A profile limiting failed logins.

```sql
ALTER SESSION SET CONTAINER=FREEPDB1;
CREATE TABLESPACE appdata DATAFILE SIZE 100M AUTOEXTEND ON;
CREATE USER appuser IDENTIFIED BY Welcome1 DEFAULT TABLESPACE appdata QUOTA 50M ON appdata;
GRANT CREATE SESSION, CREATE TABLE TO appuser;
CREATE PROFILE app_prof LIMIT FAILED_LOGIN_ATTEMPTS 5 PASSWORD_LIFE_TIME 90;
```

## Backup & recovery (RMAN)

*ARCHIVELOG mode; RMAN backups; restore/recover; flashback.*

**Exercises.** 1) Put the CDB in ARCHIVELOG mode. 2) Take a full RMAN backup. 3) (Drill)
restore a datafile you deliberately removed.

```bash
# as oracle, in sqlplus / as sysdba:
#   SHUTDOWN IMMEDIATE; STARTUP MOUNT; ALTER DATABASE ARCHIVELOG; ALTER DATABASE OPEN;
rman target / <<'EOF'
BACKUP DATABASE PLUS ARCHIVELOG;
LIST BACKUP SUMMARY;
EOF
```

## Data Pump · Oracle Net · performance

*expdp/impdp; listener.ora/tnsnames.ora; the optimizer and execution plans.*

**Exercises.** 1) Export the `APPUSER` schema with Data Pump. 2) Check the listener
(`lsnrctl status`) and a `tnsping`. 3) Read an execution plan with `DBMS_XPLAN`.

```bash
lsnrctl status
tnsping FREEPDB1
# Data Pump needs a directory object:
#   CREATE DIRECTORY dp AS '/home/oracle/dp'; GRANT READ,WRITE ON DIRECTORY dp TO system;
#   expdp system@FREEPDB1 schemas=APPUSER directory=dp dumpfile=appuser.dmp
```

## Java SE 21 track

The lab ships **JDK 21** (`java`, `javac`, `jshell`) for the Java SE 21 Developer OCP.
Any Linux VM with a JDK works too. Quick check: `java -version && jshell -q <<<'System.out.println("hi")'`.

---

## Verification

`docs/certs/verify/oracle.sh` runs as the `oracle` user and queries the database
(read-only SQL) to check the exercise state:

```
mklab ssh oracle root@db1 'bash -s' < docs/certs/verify/oracle.sh
```
