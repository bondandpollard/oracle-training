# Oracle training schema — development candidate 0.1

Bond & Pollard Ltd | Shared foundation for SQL, PL/SQL and APEX training.

## Files

- `create_scott_user.sql`: optional DBA account setup, defaults to SCOTT_TRAINING for testing. Never drops users.
- `install_scott_schema.sql`: creates the complete extended Scott schema and inserts the original 144 seed rows. Requires an empty schema and the adjacent verification file.
- `verify_scott_schema.sql`: checks counts, core totals, named constraints, indexes, enabled triggers, sequence initial values and object validity. Intended only for the initial baseline, not after exercises.

## Local acceptance test (Oracle AI Database 26ai Free)

Extract all files into the same folder and open a terminal there. Run `sqlplus / as sysdba` on the database host under an authorised operating-system account. If that does not work, connect using your authorised DBA credentials. At SQL>:

```sql
SHOW CON_NAME
ALTER SESSION SET CONTAINER = FREEPDB1;
SHOW CON_NAME
@create_scott_user.sql
EXIT ROLLBACK
```

The script prompts for a unique password (avoid double quotes and ampersands in this password). It creates SCOTT_TRAINING with a 50 MB quota on USERS. Change the `DEFINE training_user` and tablespace settings only if necessary. If the account exists, the script stops rather than deleting it. Use a fresh account for a clean test. Do not run against production.

Reconnect from the terminal (enter the password when prompted):

```text
sqlplus scott_training@//localhost:1521/FREEPDB1
```

At SQL>:

```sql
SHOW USER
SHOW CON_NAME
@install_scott_schema.sql
@verify_scott_schema.sql
SELECT empno, ename, sal FROM emp ORDER BY empno;
```

The installer automatically invokes its sibling verifier before committing; the second invocation confirms the committed baseline. Confirm the expected successful message and no ORA-, PLS- or SP2- errors. Oracle DDL implicitly commits, so a failed run can leave objects even when the data is rolled back. Stop and investigate; do not rerun on a partially installed schema. The installer leaves the session open on success and exits on SQL/OS errors; SQL*Plus command errors must also be checked in the output.

## Other platforms or cloud databases

Use SQL*Plus or SQLcl on a supported client. Ask the DBA to provide an empty schema with CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE, CREATE TRIGGER, optionally CREATE SYNONYM, and quota on the appropriate tablespace. Autonomous Database may require ADMIN to provision the account and quota on DATA. Skip the account creation script. Connect using the actual service, TLS/wallet settings and username, then run the installer and verifier in that schema. No host, port, PDB name or username is embedded in the loader. APEX and PL/SQL may require additional privileges or workspace provisioning in future lessons.

## Scope and changes

The original ten tables (including empty BONUS and DUMMY), SALES view, three sequences and three triggers are retained. All 144 inserted rows were compared against the source at the value level after normalising date syntax, numeric literals and nulls. Original anomalies (two orders shipped before their order dates, one invalid price interval) remain intentionally available for exercises. The legacy CUSTOMER.COMMENTS LONG datatype remains to avoid changing the existing dataset definition; teach CLOB for new tables. ANSI joins replace the comma joins in SALES. Redundant NOT NULL declarations are applied before primary-key creation. No user is dropped, no sample password is embedded, no account switch is performed and date/number literals no longer depend on session formatting.

The loader requires an empty training schema and does not automatically clean up a previous installation. The verification script checks baseline sequence metadata without calling NEXTVAL. A successful check is not proof of complete equality of every database row, nor a full regression test of triggers.

## Acceptance tests still required

- Fresh installation on 26ai Free with SQL*Plus; note exact release update and client version.
- Run the verifier after reconnecting, ensuring seed data was committed.
- Attempt installation a second time: expect rejection before any new objects are created.
- Verify inserts without an ID invoke each sequence/trigger in a separate disposable test schema or at the end of testing; rollback does not reset sequences.
- Test on SQLcl and a non-Windows or cloud database if available.
- Check client output for ORA-, PLS-, SP2- messages (WHENEVER SQLERROR does not catch all client command errors).
- Only after acceptance: commit to oracle-training, agree release version, update Blog 0 and Downloads links. Keep APPSDEMO's existing installer unchanged until its compatibility is verified.

Status: static source comparison and review only; no live Oracle database was available in the authoring environment. This is not yet a publication-ready release.
