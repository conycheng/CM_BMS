-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_delete_1258
  (ls_desc   out varchar2)
is 
  ls_gsm_no  varchar2(11);
  ls_dgsmno  varchar2(11);
  ln_code    number;
  ln_num     number :=0;
  ls_resptext varchar2(100);
  cursor c_gsm_no is
    select gsm_no from sms_delete where  rownum<5001;
begin
    open c_gsm_no;
    loop
    fetch c_gsm_no into ls_dgsmno;
    EXIT WHEN c_gsm_no%NOTFOUND;
      
         delete from sms_delete where gsm_no=ls_dgsmno;
         sp_sms_post_data(ls_dgsmno,'D',ln_code,ls_resptext);
         commit;
       
  
     end loop;
     close c_gsm_no; 
      ln_code :=0;
EXCEPTION WHEN OTHERS THEN
     rollback;
     ln_code := -1;   
     ls_desc :=SQLERRM;   
end;
/
