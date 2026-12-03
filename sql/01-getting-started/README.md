# Oracle SQL for Beginners

## Module 1 – Getting Started

Oracle AI Database 26ai | Bond & Pollard Ltd | Version 0.1

This course introduces SQL and SQL*Plus through practical examples and exercises. You will learn how to retrieve and analyse data, combine information from different tables, modify data and create database objects.

Before starting, follow the [repository README](../../README.md) to install and verify the `SCOTT_TRAINING` schema. Use your own dedicated training schema, not a production database. No previous programming experience is required.

### Learning objectives

By the end of this module, you should be able to:

- Explain what a relational database is and identify tables, rows, columns and keys.
- Recognise the basic relational operations.
- Distinguish Oracle Database, SQL and SQL*Plus.
- Connect to your training database, inspect a table and execute a simple query.

### 1. What is a relational database?

A database is an organised collection of data. A relational database represents data logically as tables and allows information from different tables to be combined using related values.

Oracle AI Database 26ai is a relational database management system (RDBMS). It provides facilities for storing and retrieving data, enforcing integrity rules, controlling access, managing concurrent users and recovering data after a failure. It also supports other forms of data, but this course concentrates on the relational model.

For example, a company may store its employees in a table called `EMP` and its departments in a table called `DEPT`. Each employee can be associated with a department without storing the department's name and location repeatedly in the employee table.

A **schema** is a collection of database objects owned by a database user. Our training tables belong to the `SCOTT_TRAINING` schema. The Oracle database may contain many other schemas.

### 2. Tables, rows, columns and fields

The following is an extract from the `EMP` table in the training schema. Only four of its eight columns are shown.

| EMPNO | ENAME | JOB | DEPTNO |
| ---: | --- | --- | ---: |
| 7369 | SMITH | CLERK | 20 |
| 7499 | ALLEN | SALESMAN | 30 |
| 7782 | CLARK | MANAGER | 10 |
| 7839 | KING | PRESIDENT | 10 |

| Term | Meaning | Example |
| --- | --- | --- |
| Table | A collection of rows with defined columns. | `EMP` |
| Row (record) | Information about one occurrence of an entity. | Employee 7369 |
| Column | A named attribute with a defined data type. | `ENAME` contains employee names. |
| Field | The value at a particular row and column. | `SMITH` in the `ENAME` column of employee 7369. |

A column's data type determines the kind of value it can hold. For example, `EMPNO` is a `NUMBER`, `ENAME` is a `VARCHAR2` (variable-length character string) and `HIREDATE` is a `DATE` (date and time to the second).

A missing, unknown or inapplicable value may be represented by `NULL`. It is not the same as numeric zero. We will examine NULL values in detail later.

### 3. Primary and foreign keys

A **primary key** consists of one or more columns whose combined values uniquely identify a row. Primary-key columns cannot contain NULLs. In `EMP`, the primary key is `EMPNO`.

A **foreign key** consists of one or more columns that reference a primary or unique key. In `EMP`, the foreign key `DEPTNO` references `DEPT.DEPTNO`. A non-null department number must correspond to an existing department.

The `DEPT` table contains the following rows:

| DEPTNO | DNAME | LOC |
| ---: | --- | --- |
| 10 | ACCOUNTING | NEW YORK |
| 20 | RESEARCH | DALLAS |
| 30 | SALES | CHICAGO |
| 40 | OPERATIONS | BOSTON |

```text
DEPT                              EMP
+-------------------+             +-------------------+
| DEPTNO (PK)       | 1       many| EMPNO (PK)        |
| DNAME             |<------------| DEPTNO (FK)       |
| LOC               |             | ENAME             |
+-------------------+             | ...               |
                                  +-------------------+
```

One department can have many employees, or none at all. For example, SMITH belongs to RESEARCH because his `DEPTNO` is 20. Department 40 has no employees in the initial dataset. The training schema also permits an employee's department number to be NULL.

A few important properties of relational tables:

- Column names within a table must be distinct.
- Oracle permits tables without a primary key; duplicate rows can exist unless constraints prevent them. Good design identifies an appropriate key wherever possible.
- Rows have no guaranteed retrieval order. Use `ORDER BY` when the order of a query result matters.
- Each column should represent a defined attribute. For ordinary relational designs, avoid storing lists of unrelated values in one text field. Modern Oracle also supports structured types such as JSON; these will be introduced later.

### 4. Relational operations

SQL enables us to select and combine data. The following operations are fundamental to relational databases. You do not need to memorise their syntax yet.

| Operation | What it does | Example in our training database |
| --- | --- | --- |
| Restriction | Selects rows that meet a condition. | Employees in department 10. |
| Projection | Selects specified columns. | Employee names and salaries. |
| Cartesian product | Produces every possible pairing of rows from two tables. | 14 employees × 4 departments = 56 pairs. |
| Join | Combines rows based on a relationship or condition. | Employee names together with department names. |
| Union | Returns distinct rows appearing in either result. | Jobs found in department 10 or 30. |
| Intersection | Returns distinct rows common to both results. | Department numbers that occur in both `EMP` and `DEPT`. |
| Difference | Returns distinct rows in the first result but not the second. | Departments with no employees. |

In SQL, projection can return duplicate values unless `DISTINCT` is specified. Set operators also have variants that preserve duplicates. We will explore these distinctions in later modules.

### 5. What is SQL?

SQL (Structured Query Language) is the standard language for working with relational databases. Oracle implements SQL and provides additional features specific to Oracle Database.

SQL is primarily declarative: you describe the result or change you want, and Oracle determines how to perform the operation. You do not normally write a loop to read every employee record or specify the physical location of the data.

| Purpose | Examples of SQL statements |
| --- | --- |
| Retrieve data (queries) | `SELECT` |
| Manipulate data (DML) | `INSERT`, `UPDATE`, `DELETE`, `MERGE` |
| Define database objects (DDL) | `CREATE`, `ALTER`, `DROP` |
| Control transactions | `COMMIT`, `ROLLBACK`, `SAVEPOINT` |
| Control access | `GRANT`, `REVOKE` |

Oracle's documentation includes `SELECT` within DML and classifies `GRANT` and `REVOKE` as DDL. For teaching purposes, we discuss queries, data changes and access control separately.

PL/SQL is Oracle's procedural extension to SQL, providing features such as variables, loops, procedures and exception handling. It is covered in the separate PL/SQL course.

### 6. What is SQL*Plus?

SQL*Plus is Oracle's command-line client. It connects to an Oracle database, submits SQL statements for execution, displays the results and provides its own commands for running scripts and formatting reports.

```text
Student --> SQL*Plus --> Oracle Database
        <-- results <-- SQL execution
```

SQL and SQL*Plus are not the same thing. For example, `SELECT` is SQL; `DESCRIBE` is a SQL*Plus command. SQL*Plus commands are interpreted by the client rather than submitted as SQL statements to the database.

Other clients include Oracle SQLcl and SQL Developer. The SQL statements in this course can be used in compatible clients, although some SQL*Plus-specific commands and output formats may differ.

### 7. Your first SQL*Plus session

After installing the training schema, open a terminal (Command Prompt, PowerShell or a suitable shell on your platform). Connect using the details in the repository README. For a default local Oracle AI Database Free installation, enter:

```text
sqlplus scott_training@//localhost:1521/FREEPDB1
```

Enter your own password when prompted. For a remote or cloud database, use the connection information supplied by your administrator or cloud service. Do not put passwords into commands or shared scripts.

When the `SQL>` prompt appears, enter these SQL*Plus commands (without the prompt itself):

```sql
SHOW USER
SHOW CON_NAME
DESCRIBE emp
```

`SHOW USER` should identify `SCOTT_TRAINING` (or your designated training account). `SHOW CON_NAME` identifies the container; for the default local installation this should be `FREEPDB1`. `DESCRIBE` lists the columns, data types and nullability of a table.

Now enter your first SQL statement:

```sql
SELECT deptno, dname, loc
FROM dept
ORDER BY deptno;
```

The expected result is the four department rows shown in Section 3, ordered by department number. `SELECT` specifies which columns to display, `FROM` identifies the table, and `ORDER BY` specifies the order of the results. SQL*Plus executes the statement when you enter the terminating semicolon. The examples in this module only read data.

To end the session, enter:

```sql
EXIT ROLLBACK
```

This closes SQL*Plus without committing any pending changes. Ordinary `EXIT` can commit pending changes by default, so use explicit transaction control when you begin modifying data in later modules.

### 8. Practical exercises

1. Connect to your training database and confirm the username and container.
2. Use `DESCRIBE emp` to identify all eight employee columns. Which column stores the employee's salary? Which stores their manager's employee number?
3. Using the tables in Sections 2 and 3, identify ALLEN's department name and location. Can more than one employee have the same `DEPTNO`?
4. Execute the department query from Section 7. Change the query to display only `DEPTNO` and `DNAME`, still ordered by department number.
5. Which relational operation would you use to find departments that have no employees? Which operation would you use to display employees with their department names?
6. Explain the difference between SQL and SQL*Plus. Is `DESCRIBE` a SQL statement? Close your session and reconnect.

Check your answers in [Module 1 solutions](solutions.md) after attempting the exercises.

### Summary

Oracle Database manages the data, SQL describes the operations to perform, and SQL*Plus provides an interface through which to issue statements and view results. Tables contain rows and columns; primary and foreign keys help ensure integrity and represent relationships. In the next module we will begin writing SQL queries systematically.

### Further reading

- [Oracle AI Database 26ai Concepts – SQL](https://docs.oracle.com/en/database/oracle/oracle-database/26/cncpt/sql.html)
- [SQL*Plus – Introduction](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqpug/SQL-Plus-quick-start.html)
- [SQL*Plus – Basics](https://docs.oracle.com/en/database/oracle/oracle-database/26/sqpug/SQL-Plus-basics.html)
