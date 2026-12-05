-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* This procedure is used for shanghai to send info to mobile paging
 * smsc_cust ----> bat_post_save
 * create by kevin 2001.09.07
 ********************************** */
create or replace procedure sp_smsc_sendinfo
is 
begin
    insert into bat_post_save(stn_id,page_no)
    (select stn_id,page_no from smsc_cust where status='A');
    commit;
execption when others then
   rollback;
end;
/