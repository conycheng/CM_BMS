-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************
   * kevin create 02-8-19
   ********************************** */
create or replace procedure sp_sms_scan
is 
  ls_gsmno varchar2(11);
  ln_code number;
  ln_error number;
  
  ls_resptxt varchar2(100);
  ls_code varchar2(2);
  ls_text varchar2(600);
  ls_sysid varchar2(11);
  cursor c_cust is
    select gsm_no from sms_cust where com_id='SZYD1' and gsm_no>'13502857119' and rownum<10001 order by gsm_no;
    
begin
  open c_cust;
  loop
    fetch c_cust into ls_gsmno;
    exit when c_cust%NOTFOUND;
    if length(ls_gsmno)=11 and substrb(ls_gsmno,1,2)='13' then
    ls_sysid :=substrb(ls_gsmno,2,10);
    begin
       post_tran('C','R',ls_sysid,'BMS',' ',' ',ls_text,ls_code);
       IF ls_code !='00' THEN
          insert into sms_test values(ls_gsmno,'F');
          commit;
          sp_sms_post_data(ls_gsmno,'W',ln_code,ls_resptxt);
          if ln_code=0 then
             Update sms_test set flag='C' where gsm_no=ls_gsmno;
             commit;
          end if;
       END IF;
   exception WHEN OTHERS THEN
       ln_error :=1;
   end;
   update sms_temp set gsm_no=ls_gsmno;
   commit;
   end if;
  end loop;
end;
/