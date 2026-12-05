-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_cancel_fee_user
(
 in_gsm_no            in varchar2,
 in_service_type      in varchar2,
 in_service_id        in varchar2,
 in_port_id           in varchar2,
 out_res_code         out varchar2
)
is
  ls_settle_month    varchar2(10);
  ls_status          varchar2(5);
begin
  ls_settle_month  := to_char(sysdate,'yyyy-mm');
     dbms_output.put_line('gsmno is '||in_gsm_no);
     dbms_output.put_line('service_type is '||in_service_type);
     dbms_output.put_line('service_id is '||in_service_id);
     dbms_output.put_line('port_id is '||in_port_id);
      select status  into ls_status from m_fee_user
         where settle_month = ls_settle_month and gsm_no = in_gsm_no
         and service_type = in_service_type; -- and service_id = in_service_id and port_id = in_port_id;  --modified by xu yongzhi@2003-10-08
      if ls_status ='A' then
        begin
         update m_fee_user set status ='S',cancel_time=sysdate,last_modified=sysdate
         where settle_month = ls_settle_month and gsm_no = in_gsm_no
         and service_type = in_service_type; -- and service_id = in_service_id and port_id = in_port_id;    -- modified by xuyongzhi@2003-10-08
          out_res_code :='0';
         exception when others then
            out_res_code :='-1';
         return;
       end;
      else
         out_res_code :='-2';
      end if;
 commit;

 return;

 exception  when others then
  out_res_code :='-1';
 return;

end sp_cancel_fee_user ;
/
