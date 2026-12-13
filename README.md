# Oracle Training

Free, practical training courses in Oracle SQL, PL/SQL and APEX, developed by Bond & Pollard Ltd for Oracle AI Database 26ai.

The aim is to provide a structured learning pathway from writing your first SQL query to developing database applications. The courses use a common training dataset and combine technical explanations, worked examples, practical exercises and solutions.

## Licence

Copyright (c) 2026 Bond & Pollard Ltd.

Released under the MIT Licence. See [LICENSE](LICENSE) for details.

---

Developed by Bond & Pollard Ltd, established in 2008.

This is an independent educational project and is not an official Oracle training or certification programme.

## Training courses

| Course | Content | Status |
| --- | --- | --- |
| Oracle SQL for Beginners | Relational database fundamentals, queries, functions, joins, subqueries, data manipulation, transactions, database objects, SQL*Plus and modern Oracle SQL features | Under development |
| Oracle PL/SQL | Procedural programming, cursors, exception handling, procedures, functions and packages | Planned |
| Oracle APEX | Developing database applications using Oracle Application Express | Planned |

The courses are developed incrementally, one module at a time. Each completed module will include teaching material, executable SQL or PL/SQL examples as appropriate, exercises and solutions. This repository is the authoritative source for the training material and installation scripts.

### Oracle SQL for Beginners — Course modules

| Module | Teaching material | Worked examples | Solutions |
| --- | --- | --- | --- |
| 1 — Getting Started | [Module 1](sql/01-getting-started/README.md) | [SQL examples](sql/01-getting-started/examples.sql) | [Solutions](sql/01-getting-started/solutions.md) |

Further modules will be published incrementally as they are developed and tested.

## Training environment

All three courses use the dedicated `SCOTT_TRAINING` schema, based on the extended Scott/Tiger sample dataset. It contains employee, department, customer, sales order, product and price data, providing a consistent foundation for learning SQL and developing database applications.

Oracle Training is independent of the [Oracle APPSDEMO](https://github.com/bondandpollard/oracle-appsdemo) project, which uses its own `APPSDEMO` schema. You do not need to install APPSDEMO to complete any of these courses.

Oracle AI Database 26ai Free is the primary local training platform. The training installation is designed to work with local, remote and cloud-hosted Oracle databases using SQL*Plus or SQLcl. Individual course modules will identify SQL features that require a particular database release or release update.

**Always use a dedicated, non-production schema.** The installation requires an empty schema and the exercises may modify data or create and remove database objects.

## Installation scripts

The scripts are located in the [`install/`](install/) directory.

| Script | Purpose |
| --- | --- |
| [`create_scott_user.sql`](install/create_scott_user.sql) | Optional DBA script to create the `SCOTT_TRAINING` account. Never drops an existing user. |
| [`install_scott_schema.sql`](install/install_scott_schema.sql) | Creates the training database objects and loads 144 seed rows. Automatically runs the verification script before committing the data. |
| [`verify_scott_schema.sql`](install/verify_scott_schema.sql) | Verifies the initial dataset, constraints, indexes, view, sequences, triggers and object validity. |

Keep all three scripts together in the same directory.

## Installing the training schema locally

The following instructions use Oracle AI Database 26ai Free and SQL*Plus with the default local pluggable database service, `FREEPDB1`. Adapt the service name and connection details to your installation.

### 1. Download the repository

Clone the repository using Git:

```text
git clone https://github.com/bondandpollard/oracle-training.git
cd oracle-training/install
```

Alternatively, download the repository as a ZIP file using **Code > Download ZIP** on GitHub, extract it and open a terminal in the extracted `install` directory.

### 2. Create the training account

If your DBA has already provided an empty training schema with the required privileges, skip this step and proceed to step 3.

On the database host, connect using an authorised operating-system account:

```text
sqlplus / as sysdba
```

Alternatively, connect using your authorised DBA credentials. At the SQL prompt, enter:

```sql
SHOW CON_NAME
ALTER SESSION SET CONTAINER = FREEPDB1;
SHOW CON_NAME
@create_scott_user.sql
EXIT ROLLBACK
```

If you are already connected to the intended pluggable database, omit the `ALTER SESSION` statement. Do not create the training account in the root container.

The script prompts for a unique password (avoid double quotes and ampersands in the password used with this script). It creates `SCOTT_TRAINING` with a 50 MB quota on the `USERS` tablespace. Change the `DEFINE training_user` and tablespace settings only if required by your environment.

If the account already exists, the script stops rather than deleting it. Use a fresh, empty training schema for installation.

### 3. Connect to the training account

From the terminal, enter:

```text
sqlplus scott_training@//localhost:1521/FREEPDB1
```

Enter your password when prompted. At the SQL prompt, check that you are connected to the correct user and container:

```sql
SHOW USER
SHOW CON_NAME
```

### 4. Install the training objects and data

```sql
@install_scott_schema.sql
```

The installer creates the database objects, loads the sample data and runs the verification script before committing the seed data. It leaves the session connected on success.

### 5. Verify the installation

```sql
@verify_scott_schema.sql
```

A successful fresh installation should report 19 passing checks. Check the output for any failures or ORA-, PLS- or SP2- errors.

You can now execute your first query:

```sql
SELECT empno, ename, sal
FROM emp
ORDER BY empno;
```

This should return 14 employees.

The verification script is intended for the initial baseline, before completing exercises that change data or advance sequences. It is not a general-purpose database health check.

If installation fails, stop and investigate the error before proceeding. Oracle DDL implicitly commits, so a failed installation may leave database objects even if uncommitted data is rolled back. Do not simply rerun the installer against a partially installed schema. The scripts do not automatically delete users or clean up an existing installation. SQL*Plus command errors must also be checked in the output because `WHENEVER SQLERROR` does not catch every client-side error.

## Other platforms and cloud databases

The schema loader does not contain a hard-coded username, host, port or pluggable database name. It runs in the connected training schema.

For a remote or cloud-hosted Oracle database, ask your DBA or cloud administrator to provide an empty training account with the following privileges:

- `CREATE SESSION`
- `CREATE TABLE`
- `CREATE VIEW`
- `CREATE SEQUENCE`
- `CREATE TRIGGER`
- `CREATE SYNONYM` (optional for the initial installation; required for synonym exercises)

The account also needs a sufficient quota on the appropriate tablespace. Oracle Autonomous Database may require account provisioning by `ADMIN` and use of the `DATA` tablespace.

Skip the optional account creation script if the account has already been provisioned. Connect to the database using the actual username, service name and any required TLS or wallet configuration. Run the installer and verifier using SQL*Plus or SQLcl from the directory containing both scripts.

Additional privileges or APEX workspace provisioning may be required for later PL/SQL and APEX lessons.

## Training dataset

| Table | Initial rows | Description |
| --- | ---: | --- |
| BONUS | 0 | Employee bonus data |
| CUSTOMER | 9 | Customer accounts |
| DEPT | 4 | Departments |
| DUMMY | 0 | General-purpose training table |
| EMP | 14 | Employees |
| ITEM | 64 | Sales order line items |
| ORD | 21 | Sales order headers |
| PRICE | 17 | Product price history |
| PRODUCT | 10 | Products |
| SALGRADE | 5 | Salary grades |
| **Total** | **144** | |

The schema also includes the `SALES` view, three sequences, three triggers and supporting constraints and indexes.

The original seed data has been preserved. Existing anomalies, including two orders shipped before their order dates and one invalid price interval, are deliberately retained for data validation exercises. The legacy `CUSTOMER.COMMENTS` column uses `LONG` for compatibility with the existing dataset; the course will introduce `CLOB` for new designs.

The installer uses explicit date and numeric literals to avoid dependence on session date and numeric formatting. It uses ANSI joins in the `SALES` view and does not switch accounts or embed a sample password.

## Development and testing status

**Training schema version 0.1 — local baseline verified on 3 December 2026.**

The training schema was successfully installed on Oracle AI Database 26ai Free using SQL*Plus. All 19 baseline verification checks passed.

| Verification area | Result |
| --- | --- |
| Table row counts | 10 checks passed |
| Employee monthly payroll total | 29,025 — passed |
| Shipment and price date exceptions | 2 checks passed |
| SALES view | Passed |
| Sequence initial values | 3 sequences — passed |
| Enabled training triggers | 3 triggers — passed |
| Invalid objects | 0 — passed |
| Named training constraints | 14 — passed |
| Primary-key indexes | 7 — passed |
| **Total** | **19 passed, 0 failed** |

All 144 seed rows were also compared with the original source data after normalising date, numeric and null literal syntax. The verification script checks sequence metadata without advancing the sequences; it is not a full data equality or trigger-behaviour regression test.

Further acceptance testing:

- [ ] Record the exact database release update and SQL*Plus client version.
- [ ] Reconnect and verify the committed baseline independently.
- [ ] Confirm that a second installation attempt is rejected before creating new objects.
- [ ] Test automatic ID generation for all three sequence-driven triggers in a disposable schema (rolling back an insert does not reset a sequence).
- [ ] Test SQLcl and installation on a non-Windows or cloud-hosted database.

The training courses remain under development. Course modules and examples will be added and tested progressively against Oracle AI Database 26ai.

## Related projects

- [Bond & Pollard Ltd](https://www.bondpollard.co.uk/) — Oracle development resources, technical articles and training materials.
- [Oracle APPSDEMO](https://github.com/bondandpollard/oracle-appsdemo) — an independent demonstration of modular Oracle application development, using reusable PL/SQL packages, data processing and automated testing. It is a natural next step after completing the training courses.

## Contributions

Corrections, suggestions and reproducible reports of errors are welcome. When reporting an issue, please include the course module and exercise number (where applicable), Oracle Database version, SQL client, relevant code and error messages or unexpected results.