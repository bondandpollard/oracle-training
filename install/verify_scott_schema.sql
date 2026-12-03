-- Bond & Pollard Ltd | Verify a freshly installed training schema.
-- Read-only checks; no sequence values are consumed. Run before doing exercises.
-- On error, exits the SQL*Plus / SQLcl session and rolls back pending DML.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON
SET PAGESIZE 50
SET LINESIZE 120
PROMPT Verifying baseline dataset and objects...
DECLARE
  l_count NUMBER;
  PROCEDURE check_value(p_label VARCHAR2, p_actual NUMBER, p_expected NUMBER) IS
  BEGIN
    IF p_actual IS NULL OR p_actual <> p_expected THEN
      RAISE_APPLICATION_ERROR(-20010,p_label || ': expected ' || p_expected || ', got ' || NVL(TO_CHAR(p_actual),'NULL'));
    END IF;
    DBMS_OUTPUT.PUT_LINE('PASS: ' || p_label || ' = ' || p_actual);
  END;
BEGIN
  SELECT COUNT(*) INTO l_count FROM bonus;    check_value('BONUS rows',l_count,0);
  SELECT COUNT(*) INTO l_count FROM customer; check_value('CUSTOMER rows',l_count,9);
  SELECT COUNT(*) INTO l_count FROM dept;     check_value('DEPT rows',l_count,4);
  SELECT COUNT(*) INTO l_count FROM dummy;    check_value('DUMMY rows',l_count,0);
  SELECT COUNT(*) INTO l_count FROM emp;      check_value('EMP rows',l_count,14);
  SELECT COUNT(*) INTO l_count FROM item;     check_value('ITEM rows',l_count,64);
  SELECT COUNT(*) INTO l_count FROM ord;      check_value('ORD rows',l_count,21);
  SELECT COUNT(*) INTO l_count FROM price;    check_value('PRICE rows',l_count,17);
  SELECT COUNT(*) INTO l_count FROM product;  check_value('PRODUCT rows',l_count,10);
  SELECT COUNT(*) INTO l_count FROM salgrade; check_value('SALGRADE rows',l_count,5);
  SELECT SUM(sal) INTO l_count FROM emp;      check_value('EMP monthly payroll',l_count,29025);
  SELECT COUNT(*) INTO l_count FROM ord WHERE shipdate < orderdate;
  check_value('Shipment date exceptions',l_count,2);
  SELECT COUNT(*) INTO l_count FROM price WHERE enddate < startdate;
  check_value('Price date exceptions',l_count,1);
  SELECT COUNT(*) INTO l_count FROM user_views WHERE view_name='SALES';
  check_value('SALES view',l_count,1);
  SELECT COUNT(*) INTO l_count FROM user_sequences
  WHERE (sequence_name='CUSTID_SEQ' AND last_number=109)
     OR (sequence_name='ORDID_SEQ' AND last_number=622)
     OR (sequence_name='PRODID_SEQ' AND last_number=200381);
  check_value('Sequences at initial values',l_count,3);
  SELECT COUNT(*) INTO l_count FROM user_triggers
  WHERE trigger_name IN ('INSERT_CUSTOMER','INSERT_ORD','INSERT_PRODUCT') AND status='ENABLED';
  check_value('Enabled training triggers',l_count,3);
  SELECT COUNT(*) INTO l_count FROM user_objects WHERE status <> 'VALID';
  check_value('Invalid objects',l_count,0);
  SELECT COUNT(*) INTO l_count FROM user_constraints
  WHERE constraint_name IN ('CUSTOMER_PK','DEPT_PK','EMP_PK','PRODUCT_PK','ORD_PK','ITEM_PK','PRICE_PK',
    'CUSTOMER_CUSTID_CHK','EMP_MGR_FK','EMP_DEPTNO_FK','ORD_CUSTID_FK','ITEM_ORDID_FK','ITEM_PRODID_FK','PRICE_PRODID_FK')
    AND status='ENABLED' AND validated='VALIDATED';
  check_value('Named training constraints',l_count,14);
  SELECT COUNT(*) INTO l_count FROM user_indexes
  WHERE index_name IN ('CUSTOMER_PK','DEPT_PK','EMP_PK','PRODUCT_PK','ORD_PK','ITEM_PK','PRICE_PK')
    AND status='VALID' AND uniqueness='UNIQUE';
  check_value('Primary-key indexes',l_count,7);
END;
/
-- Confirm that the view can actually be queried.
SELECT COUNT(*) AS sales_view_rows FROM sales;
PROMPT Baseline checks passed.
WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
