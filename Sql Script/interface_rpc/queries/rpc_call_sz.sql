-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
SET SERVEROUTPUT ON
DECLARE 
   v_var1 varchar2 (40) :='Init GZDBS Value';
v_link varchar2 (10) := 'sz_link';
cursor1 integer;
retu_val integer;
BEGIN
    dbms_output.put(v_var1);
    dbms_output.new_line;
    cursor1 := dbms_sql.open_cursor;
    dbms_sql.parse (cursor1, 'sz_pro@'|| v_link || '(' || v_var1 || ')', dbms_sql.v7); 
/*  dbms_sql.parse (cursor1, 'dbms_output.put_line(''why ?'')', dbms_sql.v7); */
    retu_val := dbms_sql.execute(cursor1);
    dbms_sql.close_cursor(cursor1);    
    dbms_output.put(v_var1);
    dbms_output.new_line;
END;
/
 
