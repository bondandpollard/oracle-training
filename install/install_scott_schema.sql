/*
 * Bond & Pollard Ltd | Oracle SQL / PL/SQL / APEX training
 * Derived from install_scott_schema.sql (c) Bond & Pollard Ltd 2022,
 * revision 17 April 2026. Portable training installer, development draft.
 * Run in an EMPTY dedicated training schema as its owner, not as a DBA.
 * SQL*Plus or SQLcl, Oracle AI Database 26ai; core DDL also targets 19c.
 * No CREATE USER, DROP USER, CONNECT, container switch or hard-coded password.
 * DDL commits implicitly; if installation fails, use a fresh empty schema.
 * Retains original tables, columns, constraints, sequences, triggers and data.
 */
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET ECHO OFF
SET TERMOUT ON
SET DEFINE OFF
SET AUTOCOMMIT OFF
SET SQLBLANKLINES ON
SHOW USER
SHOW CON_NAME
DECLARE
  l_count NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV','SESSION_USER') IN ('SYS','SYSTEM','ADMIN')
     OR SYS_CONTEXT('USERENV','ISDBA') = 'TRUE'
     OR SYS_CONTEXT('USERENV','SESSION_USER') <> SYS_CONTEXT('USERENV','CURRENT_SCHEMA')
     OR SYS_CONTEXT('USERENV','CON_NAME') IN ('CDB$ROOT','PDB$SEED') THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect directly as the training schema owner in the target PDB.');
  END IF;
  SELECT COUNT(*) INTO l_count FROM user_objects;
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20002,'Training schema is not empty. Installation stopped.');
  END IF;
END;
/
PROMPT Creating training objects...
CREATE SEQUENCE custid_seq MINVALUE 1 MAXVALUE 9999999999999999999999999999 INCREMENT BY 1 START WITH 109 NOCACHE NOORDER NOCYCLE;
CREATE SEQUENCE ordid_seq MINVALUE 1 MAXVALUE 9999999999999999999999999999 INCREMENT BY 1 START WITH 622 NOCACHE NOORDER NOCYCLE;
CREATE SEQUENCE prodid_seq MINVALUE 1 MAXVALUE 9999999999999999999999999999 INCREMENT BY 1 START WITH 200381 NOCACHE NOORDER NOCYCLE;

CREATE TABLE bonus (ename VARCHAR2(10 BYTE), job VARCHAR2(9 BYTE), sal NUMBER, comm NUMBER);
CREATE TABLE customer (
  custid NUMBER(6,0), name VARCHAR2(45 BYTE), address VARCHAR2(40 BYTE),
  city VARCHAR2(30 BYTE), state VARCHAR2(2 BYTE), zip VARCHAR2(9 BYTE), area NUMBER(3,0),
  phone VARCHAR2(9 BYTE), repid NUMBER(4,0), creditlimit NUMBER(9,2), comments LONG
);
CREATE UNIQUE INDEX customer_pk ON customer(custid);
ALTER TABLE customer ADD CONSTRAINT customer_custid_chk CHECK (custid > 0) ENABLE;
ALTER TABLE customer MODIFY (custid NOT NULL ENABLE);
ALTER TABLE customer ADD CONSTRAINT customer_pk PRIMARY KEY (custid) ENABLE;
ALTER TABLE customer MODIFY (repid NOT NULL ENABLE);
CREATE TRIGGER insert_customer BEFORE INSERT ON customer FOR EACH ROW
BEGIN
  IF :NEW.custid IS NULL THEN
    SELECT custid_seq.NEXTVAL INTO :NEW.custid FROM dual;
  END IF;
END;
/
SHOW ERRORS TRIGGER insert_customer

CREATE TABLE dept (deptno NUMBER(2,0), dname VARCHAR2(14 BYTE), loc VARCHAR2(13 BYTE));
CREATE UNIQUE INDEX dept_pk ON dept(deptno);
ALTER TABLE dept ADD CONSTRAINT dept_pk PRIMARY KEY (deptno) ENABLE;
CREATE TABLE dummy (dummy NUMBER);
CREATE TABLE emp (
  empno NUMBER(4,0), ename VARCHAR2(10 BYTE), job VARCHAR2(9 BYTE), mgr NUMBER(4,0),
  hiredate DATE, sal NUMBER(7,2), comm NUMBER(7,2), deptno NUMBER(2,0)
);
CREATE UNIQUE INDEX emp_pk ON emp(empno);
ALTER TABLE emp ADD CONSTRAINT emp_pk PRIMARY KEY (empno) ENABLE;
ALTER TABLE emp ADD CONSTRAINT emp_mgr_fk FOREIGN KEY (mgr) REFERENCES emp(empno) ENABLE;
ALTER TABLE emp ADD CONSTRAINT emp_deptno_fk FOREIGN KEY (deptno) REFERENCES dept(deptno) ENABLE;

CREATE TABLE product (prodid NUMBER(6,0), descrip VARCHAR2(30 BYTE));
CREATE UNIQUE INDEX product_pk ON product(prodid);
ALTER TABLE product MODIFY (prodid NOT NULL ENABLE);
ALTER TABLE product ADD CONSTRAINT product_pk PRIMARY KEY (prodid) ENABLE;
CREATE TRIGGER insert_product BEFORE INSERT ON product FOR EACH ROW
BEGIN
  IF :NEW.prodid IS NULL THEN
    SELECT prodid_seq.NEXTVAL INTO :NEW.prodid FROM dual;
  END IF;
END;
/
SHOW ERRORS TRIGGER insert_product

CREATE TABLE ord (
  ordid NUMBER(4,0), orderdate DATE, commplan VARCHAR2(1 BYTE),
  custid NUMBER(6,0), shipdate DATE, total NUMBER(8,2)
);
COMMENT ON COLUMN ord.ordid IS 'Primary key uniquely identifies each sales order';
COMMENT ON TABLE ord IS 'Sales Order table. Associated details in the ITEM table';
CREATE UNIQUE INDEX ord_pk ON ord(ordid);
ALTER TABLE ord MODIFY (ordid NOT NULL ENABLE);
ALTER TABLE ord MODIFY (custid NOT NULL ENABLE);
ALTER TABLE ord ADD CONSTRAINT ord_pk PRIMARY KEY (ordid) ENABLE;
ALTER TABLE ord ADD CONSTRAINT ord_custid_fk FOREIGN KEY (custid) REFERENCES customer(custid) ENABLE;
CREATE TRIGGER insert_ord BEFORE INSERT ON ord FOR EACH ROW
BEGIN
  IF :NEW.ordid IS NULL THEN
    SELECT ordid_seq.NEXTVAL INTO :NEW.ordid FROM dual;
  END IF;
END;
/
SHOW ERRORS TRIGGER insert_ord

CREATE TABLE item (
  ordid NUMBER(4,0), itemid NUMBER(4,0), prodid NUMBER(6,0),
  actualprice NUMBER(8,2), qty NUMBER(8,0), itemtot NUMBER(8,2)
);
CREATE UNIQUE INDEX item_pk ON item(ordid,itemid);
ALTER TABLE item MODIFY (itemid NOT NULL ENABLE);
ALTER TABLE item MODIFY (ordid NOT NULL ENABLE);
ALTER TABLE item ADD CONSTRAINT item_pk PRIMARY KEY (ordid,itemid) ENABLE;
ALTER TABLE item ADD CONSTRAINT item_ordid_fk FOREIGN KEY (ordid) REFERENCES ord(ordid) ENABLE;
ALTER TABLE item ADD CONSTRAINT item_prodid_fk FOREIGN KEY (prodid) REFERENCES product(prodid) ENABLE;
CREATE TABLE price (prodid NUMBER(6,0), stdprice NUMBER(8,2), minprice NUMBER(8,2), startdate DATE, enddate DATE);
CREATE UNIQUE INDEX price_pk ON price(prodid,startdate);
ALTER TABLE price MODIFY (startdate NOT NULL ENABLE);
ALTER TABLE price MODIFY (prodid NOT NULL ENABLE);
ALTER TABLE price ADD CONSTRAINT price_pk PRIMARY KEY (prodid,startdate) ENABLE;
ALTER TABLE price ADD CONSTRAINT price_prodid_fk FOREIGN KEY (prodid) REFERENCES product(prodid) ENABLE;
CREATE TABLE salgrade (grade NUMBER, losal NUMBER, hisal NUMBER);

CREATE VIEW sales (repid,custid,custname,prodid,prodname,amount) AS
  SELECT c.repid, o.custid, c.name, p.prodid, p.descrip, SUM(i.itemtot)
  FROM ord o JOIN item i ON i.ordid = o.ordid
  JOIN customer c ON c.custid = o.custid
  JOIN product p ON p.prodid = i.prodid
  GROUP BY c.repid,o.custid,c.name,p.prodid,p.descrip;

DECLARE
  l_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_count FROM user_objects WHERE status <> 'VALID';
  IF l_count <> 0 THEN
    RAISE_APPLICATION_ERROR(-20003,'Invalid training objects. Inspect USER_ERRORS.');
  END IF;
END;
/
PROMPT Loading training data...

-- DEPT
INSERT INTO dept (deptno,dname,loc) VALUES (10, 'ACCOUNTING', 'NEW YORK');
INSERT INTO dept (deptno,dname,loc) VALUES (20, 'RESEARCH', 'DALLAS');
INSERT INTO dept (deptno,dname,loc) VALUES (30, 'SALES', 'CHICAGO');
INSERT INTO dept (deptno,dname,loc) VALUES (40, 'OPERATIONS', 'BOSTON');

-- EMP
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7839, 'KING', 'PRESIDENT', NULL, DATE '1981-11-17', 5000, NULL, 10);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7698, 'BLAKE', 'MANAGER', 7839, DATE '1981-05-01', 2850, NULL, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7782, 'CLARK', 'MANAGER', 7839, DATE '1981-06-09', 2450, NULL, 10);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7566, 'JONES', 'MANAGER', 7839, DATE '1981-04-02', 2975, NULL, 20);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7654, 'MARTIN', 'SALESMAN', 7698, DATE '1981-09-28', 1250, 1400, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7499, 'ALLEN', 'SALESMAN', 7698, DATE '1981-02-20', 1600, 300, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7844, 'TURNER', 'SALESMAN', 7698, DATE '1981-09-08', 1500, 0, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7900, 'JAMES', 'CLERK', 7698, DATE '1981-12-03', 950, NULL, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7521, 'WARD', 'SALESMAN', 7698, DATE '1981-02-22', 1250, 500, 30);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7902, 'FORD', 'ANALYST', 7566, DATE '1981-12-03', 3000, NULL, 20);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7369, 'SMITH', 'CLERK', 7902, DATE '1980-12-17', 800, NULL, 20);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7788, 'SCOTT', 'ANALYST', 7566, DATE '1982-12-09', 3000, NULL, 20);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7876, 'ADAMS', 'CLERK', 7788, DATE '1983-01-12', 1100, NULL, 20);
INSERT INTO emp (empno,ename,job,mgr,hiredate,sal,comm,deptno) VALUES (7934, 'MILLER', 'CLERK', 7782, DATE '1982-01-23', 1300, NULL, 10);

-- SALGRADE
INSERT INTO salgrade (grade,losal,hisal) VALUES (1, 700, 1200);
INSERT INTO salgrade (grade,losal,hisal) VALUES (2, 1201, 1400);
INSERT INTO salgrade (grade,losal,hisal) VALUES (3, 1401, 2000);
INSERT INTO salgrade (grade,losal,hisal) VALUES (4, 2001, 3000);
INSERT INTO salgrade (grade,losal,hisal) VALUES (5, 3001, 9999);

-- CUSTOMER
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('96711', 'CA', 7844, '598-6609', 'JOCKSPORTS', 100, 5000, 'BELMONT', 415, '345 VIEWRIDGE', 'Very friendly people to work with -- sales rep likes to be called Mike.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('94061', 'CA', 7521, '368-1223', 'TKB SPORT SHOP', 101, 10000, 'REDWOOD CITY', 415, '490 BOLI RD.', 'Rep called 5/8 about change in order - contact shipping.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('95133', 'CA', 7654, '644-3341', 'VOLLYRITE', 102, 7000, 'BURLINGAME', 415, '9722 HAMILTON', 'Company doing heavy promotion beginning 10/89. Prepare for large orders during winter.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('97544', 'CA', 7521, '677-9312', 'JUST TENNIS', 103, 3000, 'BURLINGAME', 415, 'HILLVIEW MALL', 'Contact rep about new line of tennis rackets.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('93301', 'CA', 7499, '996-2323', 'EVERY MOUNTAIN', 104, 10000, 'CUPERTINO', 408, '574 SURRY RD.', 'Customer with high market share (23%) due to aggressive advertising.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('91003', 'CA', 7844, '376-9966', 'K + T SPORTS', 105, 5000, 'SANTA CLARA', 408, '3476 EL PASEO', 'Tends to order large amounts of merchandise at once. Accounting is considering raising their credit limit. Usually pays on time.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('94301', 'CA', 7521, '364-9777', 'SHAPE UP', 106, 6000, 'PALO ALTO', 415, '908 SEQUOIA', 'Support intensive. Orders small amounts (< 800) of merchandise at a time.');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('93301', 'CA', 7499, '967-4398', 'WOMENS SPORTS', 107, 10000, 'SUNNYVALE', 408, 'VALCO VILLAGE', 'First sporting goods store geared exclusively towards women. Unusual promotional style and very willing to take chances towards new products!');
INSERT INTO customer (zip,state,repid,phone,name,custid,creditlimit,city,area,address,comments) VALUES ('55649', 'MN', 7844, '566-9123', 'NORTH WOODS HEALTH AND FITNESS SUPPLY CENTER', 108, 8000, 'HIBBING', 612, '98 LONE PINE WAY', NULL);

-- PRODUCT
INSERT INTO product (prodid,descrip) VALUES (100860, 'ACE TENNIS RACKET I');
INSERT INTO product (prodid,descrip) VALUES (100861, 'ACE TENNIS RACKET II');
INSERT INTO product (prodid,descrip) VALUES (100870, 'ACE TENNIS BALLS-3 PACK');
INSERT INTO product (prodid,descrip) VALUES (100871, 'ACE TENNIS BALLS-6 PACK');
INSERT INTO product (prodid,descrip) VALUES (100890, 'ACE TENNIS NET');
INSERT INTO product (prodid,descrip) VALUES (101860, 'SP TENNIS RACKET');
INSERT INTO product (prodid,descrip) VALUES (101863, 'SP JUNIOR RACKET');
INSERT INTO product (prodid,descrip) VALUES (102130, 'RH: "GUIDE TO TENNIS"');
INSERT INTO product (prodid,descrip) VALUES (200376, 'SB ENERGY BAR-6 PACK');
INSERT INTO product (prodid,descrip) VALUES (200380, 'SB VITA SNACK-6 PACK');

-- ORD
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (2.4, DATE '1986-05-30', 601, DATE '1986-05-01', 106, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (56, DATE '1986-06-20', 602, DATE '1986-06-05', 102, 'B');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (224, DATE '1986-06-05', 603, DATE '1986-06-05', 102, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (698, DATE '1986-06-30', 604, DATE '1986-06-15', 106, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (8324, DATE '1986-07-30', 605, DATE '1986-07-14', 106, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (3.4, DATE '1986-07-30', 606, DATE '1986-07-14', 100, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (5.6, DATE '1986-07-18', 607, DATE '1986-07-18', 104, 'C');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (35.2, DATE '1986-07-25', 608, DATE '1986-07-25', 104, 'C');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (97.5, DATE '1986-08-15', 609, DATE '1986-08-01', 100, 'B');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (101.4, DATE '1987-01-08', 610, DATE '1987-01-07', 101, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (45, DATE '1987-01-11', 611, DATE '1987-01-11', 102, 'B');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (5860, DATE '1987-01-20', 612, DATE '1987-01-15', 104, 'C');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (6400, DATE '1987-02-01', 613, DATE '1987-02-01', 108, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (23940, DATE '1987-02-05', 614, DATE '1987-02-01', 102, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (710, DATE '1987-02-06', 615, DATE '1987-02-01', 107, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (764, DATE '1987-02-10', 616, DATE '1987-02-03', 103, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (46370, DATE '1987-03-03', 617, DATE '1987-02-05', 105, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (3510.5, DATE '1987-03-06', 618, DATE '1987-02-15', 102, 'A');
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (1260, DATE '1987-02-04', 619, DATE '1987-02-22', 104, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (4450, DATE '1987-03-12', 620, DATE '1987-03-12', 100, NULL);
INSERT INTO ord (total,shipdate,ordid,orderdate,custid,commplan) VALUES (730, DATE '1987-01-01', 621, DATE '1987-03-15', 100, 'A');

-- ITEM
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 200376, 601, 2.4, 1, 2.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (20, 100870, 602, 56, 1, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (4, 100860, 603, 224, 2, 56);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (3, 100890, 604, 174, 1, 58);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (2, 100861, 604, 84, 2, 42);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 100860, 604, 440, 3, 44);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100861, 605, 4500, 1, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (500, 100870, 605, 1400, 2, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (5, 100890, 605, 290, 3, 58);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 101860, 605, 1200, 4, 24);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 101863, 605, 900, 5, 9);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 102130, 605, 34, 6, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 102130, 606, 3.4, 1, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100871, 607, 5.6, 1, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 101860, 608, 24, 1, 24);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (2, 100871, 608, 11.2, 2, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100861, 609, 35, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (5, 100870, 609, 12.5, 2, 2.5);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100890, 609, 50, 3, 50);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100860, 610, 35, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (3, 100870, 610, 8.4, 2, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100890, 610, 58, 3, 58);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1, 100861, 611, 45, 1, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100860, 612, 3000, 1, 30);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (20, 100861, 612, 810, 2, 40.5);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (150, 101863, 612, 1500, 3, 10);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100871, 612, 550, 4, 5.5);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100871, 613, 560, 1, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (200, 101860, 613, 4800, 2, 24);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (150, 200380, 613, 600, 3, 4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (200, 200376, 613, 440, 4, 2.2);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (444, 100860, 614, 15540, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1000, 100870, 614, 2800, 2, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1000, 100871, 614, 5600, 3, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (4, 100861, 615, 180, 1, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100870, 615, 280, 2, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 100871, 615, 250, 3, 5);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 100861, 616, 450, 1, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 100870, 616, 140, 2, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (2, 100890, 616, 116, 3, 58);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 102130, 616, 34, 4, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 200376, 616, 24, 5, 2.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 100860, 617, 1750, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100861, 617, 4500, 2, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (500, 100870, 617, 1400, 3, 2.8);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (500, 100871, 617, 2800, 4, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (500, 100890, 617, 29000, 5, 58);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 101860, 617, 2400, 6, 24);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (200, 101863, 617, 2500, 7, 12.5);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 102130, 617, 340, 8, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (200, 200376, 617, 480, 9, 2.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (300, 200380, 617, 1200, 10, 4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (23, 100860, 618, 805, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 100861, 618, 2255.5, 2, 45.11);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 100870, 618, 450, 3, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 200380, 619, 400, 1, 4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 200376, 619, 240, 2, 2.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 102130, 619, 340, 3, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (50, 100871, 619, 280, 4, 5.6);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 100860, 620, 350, 1, 35);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (1000, 200376, 620, 2400, 2, 2.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (500, 102130, 620, 1700, 3, 3.4);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (10, 100861, 621, 450, 1, 45);
INSERT INTO item (qty,prodid,ordid,itemtot,itemid,actualprice) VALUES (100, 100870, 621, 280, 2, 2.8);

-- PRICE
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (30, DATE '1985-01-01', 100860, 24, DATE '1985-12-31');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (32, DATE '1986-01-01', 100860, 25.6, DATE '1986-05-31');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (35, DATE '1986-06-01', 100860, 28, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (39, DATE '1985-01-01', 100861, 31.2, DATE '1985-12-31');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (42, DATE '1986-01-01', 100861, 33.6, DATE '1986-05-31');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (45, DATE '1986-06-01', 100861, 36, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (2.4, DATE '1985-01-01', 100870, 1.9, DATE '1985-12-01');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (2.8, DATE '1986-01-01', 100870, 2.4, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (4.8, DATE '1985-01-01', 100871, 3.2, DATE '1985-12-01');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (5.6, DATE '1986-01-01', 100871, 4.8, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (54, DATE '1984-06-01', 100890, 40.5, DATE '1984-05-31');
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (58, DATE '1985-01-01', 100890, 46.4, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (24, DATE '1985-02-15', 101860, 18, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (12.5, DATE '1985-02-15', 101863, 9.4, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (3.4, DATE '1985-08-18', 102130, 2.8, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (2.4, DATE '1986-11-15', 200376, 1.75, NULL);
INSERT INTO price (stdprice,startdate,prodid,minprice,enddate) VALUES (4, DATE '1986-11-15', 200380, 3.2, NULL);

PROMPT Checking the newly loaded schema before commit...
@@verify_scott_schema.sql
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
COMMIT;
PROMPT Training schema installed and committed successfully.
SET DEFINE ON
SET SQLBLANKLINES OFF
WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
