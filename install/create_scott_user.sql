-- Bond & Pollard Ltd | Oracle training | Local database account setup
-- Run as an authorised DBA in the intended PDB, NOT CDB$ROOT.
-- On a shared or managed cloud service, ask your administrator instead.
-- This script never drops or replaces an account.
-- Edit TRAINING_USER below to SCOTT for a fresh permanent training account.
-- The default is a separate account for acceptance testing.
-- Edit USERS and the quota if your database uses another tablespace.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET VERIFY OFF
SET DEFINE ON
SET ECHO OFF
DEFINE training_user = SCOTT_TRAINING
SHOW CON_NAME
DECLARE
  l_count NUMBER;
BEGIN
  IF SYS_CONTEXT('USERENV','CON_NAME') IN ('CDB$ROOT','PDB$SEED') THEN
    RAISE_APPLICATION_ERROR(-20001,'Connect to the training PDB first.');
  END IF;
  SELECT COUNT(*) INTO l_count FROM dba_users WHERE username = UPPER('&training_user');
  IF l_count > 0 THEN
    RAISE_APPLICATION_ERROR(-20002,'Training account already exists. Use an empty training account.');
  END IF;
END;
/
-- Choose a strong unique password containing no double quotes or ampersands.
ACCEPT scott_password CHAR PROMPT 'New training account password: ' HIDE
CREATE USER &training_user IDENTIFIED BY "&scott_password"
  DEFAULT TABLESPACE users QUOTA 50M ON users;
UNDEFINE scott_password
GRANT CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE SEQUENCE,
      CREATE TRIGGER, CREATE SYNONYM TO &training_user;
PROMPT Account created. Reconnect as &training_user before installing training objects.
UNDEFINE training_user
WHENEVER SQLERROR CONTINUE NONE
WHENEVER OSERROR CONTINUE NONE
SET VERIFY ON
