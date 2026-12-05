-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_get_curdate
(os_time    OUT  varchar2)
is
   ls_time   varchar2(20);
begin
   select to_char(sysdate,'mm.dd hh24:mm') into ls_time from dual;
   os_time:=substrb(ls_time,1,2)||'月'||substr(ls_time,4,2)||'日'||substr(ls_time,7,2)||'时'||substr(ls_time,10,2)||'分';
end;
/
