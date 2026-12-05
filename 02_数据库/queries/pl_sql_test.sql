-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
declare
 x number(7,2);
begin
 select sal into x from emp where empno = 7844;
 if x < 3000 then update emp set sal = 3000
		       where empno = 7844;
 end if;
end;
/
