-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_check_fee_user
(
 in_sid               in varchar2,
 in_status            in varchar2,
 out_res_code         out varchar2
  )
is
  ls_settle_month    varchar2(10);
  ls_fee_status       varchar2(5);
  ls_service_type    varchar2(30);
  ls_service_id      varchar2(30);
  ls_port_id         varchar2(30);
  ls_gsm_no          varchar2(30);
  ls_sid             varchar2(30);
  ls_in_status       varchar2(30);


begin

   ls_sid  := ltrim(rtrim(in_sid));
   ls_settle_month := to_char(sysdate,'yyyy-mm');
   ls_in_status   :=upper(ltrim(rtrim(in_status)));
   select service_type,port_id,gsm_no
          into ls_service_type,ls_port_id,ls_gsm_no
   from m_mwfee_send_log
   where sid = ls_sid;

   begin
     if ls_in_status ='DELIVRD' then
       update m_fee_user set fee_status ='2',last_modified=sysdate
       where settle_month= ls_settle_month and fee_status ='1'
       and gsm_no = ls_gsm_no and service_type =ls_service_type;
 --      and port_id = ls_port_id ;  --modified by xuyongzhi@2003-10-08
   else
       update m_fee_user set fee_status ='0',last_modified=sysdate,memo=ls_in_status
       where settle_month= ls_settle_month and fee_status ='1'
       and gsm_no = ls_gsm_no and service_type =ls_service_type;
  --     and port_id = ls_port_id ;   -- modified by xu yongzhi@2003-10-08
   end if;
   exception when others then
      out_res_code :='-1';
   return;
  end;
 commit;
 out_res_code :='0';
 return;

exception  when others then
  out_res_code :='-1';
return;

end sp_check_fee_user ;
/
