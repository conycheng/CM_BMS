-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sz_pro (var1 IN OUT varchar2) IS
  BEGIN
     dbms_lock.sleep(5);
     DBMS_OUTPUT.PUT('Input Variable=');
     DBMS_OUTPUT.PUT(var1);
     DBMS_OUTPUT.NEW_LINE;
     var1 := 'SZDBS Remote Database Return ';
     DBMS_OUTPUT.PUT('Output Variable=');
     DBMS_OUTPUT.PUT(var1);
     DBMS_OUTPUT.NEW_LINE;
  END sz_pro;
/
     
