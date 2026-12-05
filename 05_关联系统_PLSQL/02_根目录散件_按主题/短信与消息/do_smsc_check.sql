-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on
accept trantype prompt 'Enter tran_type:';
accept comid prompt 'Enter com_id:';
accept gsmno prompt 'Enter gsmno:';
accept pgno prompt 'Enter pgno;';
accept ogsmno prompt 'Enter old_gsm:';
accept opgno prompt 'Enter old_pgno:';
accept name prompt 'Enter name:';
accept flag prompt 'Enter flag:';
accept sdate prompt 'Enter stop_date:';
accept tran_date prompt 'Enter tran_date:';
variable dresult varchar2(10);
exec sp_smsc_send_check(&trantype,&comid,&gsmno,&pgno,&ogsmno, &opgno,&name,&flag,&sdate,&tran_date,:dresult);
print dresult;
