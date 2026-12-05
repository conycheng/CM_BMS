-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
col deptno format 099 heading 'Dept.'
col job format a9 heading 'Job' justify right
col empno format 9999 heading 'Emp|No'
col sal format 99,999.99 heading 'Monthly|Salary'
col comm format 99,990.99 heading 'Y-T-D|Commission' -
null '   No Comm'
col rem format 999,999.99 heading 'Total Rem.'

ttitle 'COMPANY REPORT|Produced by Presonnal Dept'
btitle 'Company Confidential'

computer avg sum of sal comm on deptno report

select deptno,
	job,
	empno,
	sal,
	comm,
	sal*12+nvl(comm,0) rem
from	emp
where	job is not null;
