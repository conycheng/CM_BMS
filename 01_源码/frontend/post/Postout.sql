-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*  *******************************************************************
rem *  Build table postout for post data time-out data 
rem *******************************************************************/
DROP TABLE postout
/
 
CREATE TABLE POSTOUT (
 SYSID      VARCHAR2(1) NOT NULL,
 RESPCODE   VARCHAR2(2),
 READFLAG   VARCHAR2(1),
 ACTCODE    VARCHAR2(1),
 POSTTIME   DATE,
 OPERATOR   VARCHAR2(8),
 PAGERID    VARCHAR2(10),
 CONTENT    VARCHAR2(600))
/
commit;
