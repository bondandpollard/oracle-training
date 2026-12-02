# Oracle Training

Free, practical training courses in Oracle SQL and PL/SQL, developed by Bond & Pollard Ltd using the extended Scott/Tiger sample schema.

The aim is to provide a structured learning pathway from writing your first SQL query to developing maintainable Oracle database applications. The courses combine technical explanations, worked examples, practical exercises and solutions using a consistent training dataset.

## Project status

**Under development — not yet ready for general use.**

The initial SQL workbook has been prepared. The training schema, supporting scripts and course examples are subject to technical verification before the first public release. A companion PL/SQL course is planned.

## Training courses

### Oracle SQL for Beginners

A practical workbook comprising 13 modules, 66 worked examples and 66 practical labs with solutions. Topics include:

- Getting started with Oracle Database and the training schema
- Selecting, filtering and sorting data
- Expressions, functions, NULL values and dates
- Aggregate functions and grouping
- Table joins, subqueries and set operators
- Common table expressions and analytic functions
- Customer and sales reporting
- Data manipulation and transaction control
- Database objects, constraints and indexes
- SQLcl and SQL*Plus
- Data auditing and practical reporting exercises
- Selected SQL features introduced in Oracle AI Database 26ai

### Oracle PL/SQL

Planned companion course covering PL/SQL programming fundamentals and the development of reusable database program units, including procedures, functions and packages.

## Training environment

The courses are intended for a dedicated, non-production Oracle database environment. Oracle AI Database 26ai Free is the primary target for local installation. The SQL workbook also covers SQL applicable to Oracle Database 19c, with release-specific features identified separately.

The training dataset is based on the Bond & Pollard version of the Scott/Tiger schema, including employee, department, customer, sales order, product and price data.

Installation instructions and supporting SQL scripts will be supplied with the course release. Do not run training installation or data modification scripts against a production database or a schema containing work that you need to retain.

## Learning pathway

1. Install Oracle Database and configure a dedicated training environment.
2. Install the Scott/Tiger training schema.
3. Complete the Oracle SQL training course.
4. Complete the Oracle PL/SQL training course (planned).
5. Progress to APPSDEMO, a more comprehensive demonstration of modular Oracle application development.

## Related projects and resources

- [Oracle APPSDEMO](https://github.com/bondandpollard/oracle-appsdemo) — practical Oracle database application development using reusable PL/SQL packages, data import and export, searching and statistical analysis.
- [Bond & Pollard Ltd](https://www.bondpollard.co.uk/) — Oracle development resources, technical articles and documentation.

## Contributions

Suggestions, corrections and reproducible reports of errors are welcome. When reporting a technical issue, please include the workbook module and exercise number, Oracle Database version, relevant SQL or PL/SQL code and any error messages or unexpected results.

## Licence

See the repository licence for the applicable terms of use and redistribution.

---

Developed by Bond & Pollard Ltd, an independent UK software development and Oracle consultancy established in 2008.

This is an independent educational project and is not an official Oracle training course or certification programme.
