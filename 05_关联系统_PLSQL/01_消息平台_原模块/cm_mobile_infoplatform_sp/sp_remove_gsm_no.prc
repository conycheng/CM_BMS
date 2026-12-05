-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_remove_gsm_no
is
cursor c_gsm_no  is
   select gsm_no,service_type,port_id,service_id,create_time,fee_status from m_fee_user
   where settle_month = to_char(sysdate,'yyyy-mm') and not(status='R');
c_gsm_no_det    c_gsm_no%ROWTYPE;
ls_gsm_no       varchar2(15);
ls_service_type   varchar2(21);
ls_port_id        varchar2(21);
ls_service_id     varchar2(21);
ls_fee_status     varchar2(10);
ls_create_time    date;
ls_temp        varchar2(150);
ls_temp_no     number;
ls_response_code varchar2(10);
begin
   set transaction use rollback segment r_large;
  open c_gsm_no;
  dbms_output.put_line('begin');
  loop
  fetch c_gsm_no into c_gsm_no_det;
    exit when c_gsm_no%NOTFOUND;
    begin
      ls_gsm_no := ltrim(rtrim(c_gsm_no_det.gsm_no));
      ls_service_type :=c_gsm_no_det.service_type;
      ls_port_id      :=c_gsm_no_det.port_id;
      ls_service_id   :=c_gsm_no_det.service_id;
      ls_create_time  :=c_gsm_no_det.create_time;
      ls_fee_status   :=c_gsm_no_det.fee_status;
      select gsm_no into ls_gsm_no from m_abandoned_gsm_no where gsm_no = ls_gsm_no;
      -- ¸ÃºÅÂë´æÔÚ
      sp_cancel_service(ls_gsm_no,'0',ls_port_id,'no use','no use',ls_temp,ls_temp,ls_temp,ls_temp,ls_temp,ls_temp_no,ls_temp_no,ls_temp_no,ls_response_code);
      update m_fee_user set status='R',fee_status='10'+fee_status
      where settle_month=to_char(sysdate,'yyyy-mm') and gsm_no = ls_gsm_no and not(status='R');
      exception when NO_DATA_FOUND then
       begin
      ls_temp_no := 1;
       end;
    end;
  end loop;
  close c_gsm_no;

  delete from m_abandoned_gsm_no;

  commit;
  return;
exception when others then
 rollback;
 return;
end sp_remove_gsm_no;
/
