-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table emp
(empno number(4) not null,
ename varchar2(10),
job varchar2(10),
mgr number(4),
hiredate date,
sal number(7,2),
comm number(7,2),
deptno number(2) not null)
/
