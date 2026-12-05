-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_import_old_data
is
cursor c_action_log is
   select gsm_no,service_type,port_id
   from m_fee_user_temp;

c_log_det    c_action_log%ROWTYPE;
ls_gsm_no         varchar2(21);
ls_service_type   varchar2(21);
ls_service_id     varchar2(21);
ls_port_id        varchar2(21);
ls_tran_date      date;
ls_modify_date    date;
ls_mobile_com     varchar2(4);

ls_response_code  varchar2(21);
  ls_count          number;
begin
 set transaction use rollback segment r_large;
  dbms_output.put_line('open c_action_log');
 open c_action_log;
 select count(*) into ls_count from m_fee_user;
 dbms_output.put_line(ls_count);
ls_count := 0;
 loop
fetch c_action_log into c_log_det;
exit when c_action_log%NOTFOUND;
   ls_gsm_no       :=ltrim(rtrim(c_log_det.gsm_no));
   ls_service_type :=ltrim(rtrim(c_log_det.service_type));
   ls_port_id      :=ltrim(rtrim(c_log_det.port_id));
   delete from m_fee_user where settle_month='2003-10'
      and gsm_no=ls_gsm_no and service_type=ls_service_type
      and port_id = ls_port_id;
    ls_count := ls_count +1;
end loop;
dbms_output.put_line('close c_action_log');
close c_action_log;
dbms_output.put_line('ls_count='||ls_count);
select count(*) into ls_count from m_fee_user ;
dbms_output.put_line(ls_count);
commit;
return;
exception when others then
dbms_output.put_line('something wrong ');

rollback;
commit;
return;

end sp_import_old_data;
/
