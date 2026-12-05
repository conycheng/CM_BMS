-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
SET SERVEROUTPUT ON
accept v_var1 prompt 'Enter System Name: '
DECLARE 
   v_var1 varchar2 (40) :='Init GZDBS Value';
BEGIN
    dbms_output.put(v_var1);
    dbms_output.new_line;
    sz_pro @ &v_var1 (v_var1);
    dbms_output.put(v_var1);
    dbms_output.new_line;
END;
/
 
