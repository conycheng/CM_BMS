-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE trunc_table
(p_tab    IN  VARCHAR2) IS

v_cursorid  INTEGER;
p_stmt varchar2(60);
p_rows number(30);

BEGIN
   p_stmt := 'truncate table '||p_tab;
   v_cursorid := DBMS_SQL.OPEN_CURSOR;
   DBMS_SQL.PARSE(v_cursorid,p_stmt,DBMS_SQL.NATIVE);
   p_rows := DBMS_SQL.EXECUTE(v_cursorid);
   DBMS_SQL.CLOSE_CURSOR(v_cursorid);
EXCEPTION
   WHEN OTHERS THEN
      DBMS_SQL.CLOSE_CURSOR(v_cursorid);
END trunc_table;
/
