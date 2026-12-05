-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure anysql(s1 varchar2) as
   cursor1 integer;
   rtn integer;
begin 
   cursor1 := dbms_sql.open_cursor;
   dbms_sql.parse(cursor1, s1, dbms_sql.v7);
   rtn := dbms_sql.execute(cursor1);
   dbms_sql.close_cursor(cursor1);
end;
/
