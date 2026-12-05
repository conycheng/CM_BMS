-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_due_sendflag
is 
begin
       update xmiinfor set sendflag='1' where sendflag='0';
       commit;
end;
/