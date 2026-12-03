# Module 1 – Getting Started: Solutions

Use the [module notes](README.md) to review any topics you found difficult. Results assume the unchanged training dataset.

## Exercise 1

Connect using the connection details in the [repository README](../../README.md). At the SQL*Plus prompt:

```sql
SHOW USER
SHOW CON_NAME
```

Expected user: `SCOTT_TRAINING` (or the training schema assigned to you). The default local Free container is `FREEPDB1`; other installations may use a different container.

## Exercise 2

```sql
DESCRIBE emp
```

| Column | Type | Meaning |
| --- | --- | --- |
| EMPNO | NUMBER(4) | Employee number (primary key) |
| ENAME | VARCHAR2(10) | Employee name |
| JOB | VARCHAR2(9) | Job title |
| MGR | NUMBER(4) | Manager's employee number |
| HIREDATE | DATE | Hire date |
| SAL | NUMBER(7,2) | Salary |
| COMM | NUMBER(7,2) | Commission |
| DEPTNO | NUMBER(2) | Department number |

`SAL` stores salary and `MGR` stores the manager's employee number. `EMPNO` is NOT NULL; the display of type lengths and scale may vary between clients.

## Exercise 3

ALLEN belongs to department 30, SALES, in CHICAGO. Multiple employees can share a department number: it is a foreign key, not the primary key of `EMP`.

## Exercise 4

```sql
SELECT deptno, dname, loc
FROM dept
ORDER BY deptno;

SELECT deptno, dname
FROM dept
ORDER BY deptno;
```

Expected result for the second query:

| DEPTNO | DNAME |
| ---: | --- |
| 10 | ACCOUNTING |
| 20 | RESEARCH |
| 30 | SALES |
| 40 | OPERATIONS |

## Exercise 5

Use difference to find department numbers present in `DEPT` but absent from `EMP` (department 40). Use a join to combine employee rows with their associated department details. The SQL syntax for these operations will be covered later.

## Exercise 6

SQL is a language for working with relational databases. SQL*Plus is a client that executes SQL against Oracle Database and supports commands of its own, including `DESCRIBE`.

```sql
EXIT ROLLBACK
```

Reconnect using your original terminal command. Repeat `SHOW USER` to confirm the connection.
