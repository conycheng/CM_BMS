-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure test(resp out varchar2 )
is 
begin
	dbms_lock.sleep(2);
end;
/

