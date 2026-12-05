-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_bat_send_sms
is 
  ls_gsmno varchar2(12);
  ln_code number;
  ln_error number;
  ls_text varchar2(100);
  cursor c_cust is
    select gsm_no from sms_send;
    
begin
  open c_cust;
  loop
    fetch c_cust into ls_gsmno;
    exit when c_cust%NOTFOUND;
    begin
       insert into sms_cust values
       (ls_gsmno,null,'A','8888','C','ÄãºÃ','ÄãºÃ',sysdate,'kevin+','SZYD1');
       commit;
       IF SQLCODE=0 THEN
          sp_sms_post_data_silence(ls_gsmno,'W',ln_code,ls_text);
          if ln_code=0 then
             delete from sms_send where gsm_no=ls_gsmno;
             commit;
          end if;
       END IF;
   exception WHEN OTHERS THEN
       insert into sms1370 values(ls_gsmno);
       commit;
   end;
  end loop;
end;
/