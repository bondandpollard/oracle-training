-- Oracle SQL for Beginners - Module 1: Getting Started
-- Run from SQL*Plus, connected to the dedicated training schema.
-- Read-only examples; no data or schema changes.

SHOW USER
SHOW CON_NAME
DESCRIBE emp

SELECT deptno, dname, loc
FROM dept
ORDER BY deptno;

SELECT deptno, dname
FROM dept
ORDER BY deptno;
