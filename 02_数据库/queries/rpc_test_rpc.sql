-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
SET SERVEROUTPUT ON
accept v_var1 prompt 'Enter Pager ID: '
DECLARE 
  V_VAR2 varchar2(40);
BEGIN
    read_cus(&v_var1,v_var2);
    dbms_output.put(v_var2);
    dbms_output.new_line;
END;
/
 
