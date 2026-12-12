-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or Replace Procedure sp_auto_shortmessage_post_plus(i_min_gsmno in varchar2,i_max_gsmno in varchar2)
     is

cursor c1(min_gsmno varchar2,max_gsmno varchar2) is
       select gsm_no from sms_cust where sms_cust.gsm_no>=min_gsmno and sms_cust.gsm_no<=max_gsmno and sms_cust.mobile_type='E' and sms_cust.memo is null;

c_gsm_no        varchar2(10);
v_text          VARCHAR2(100);
v_code          number;
c_count         number :=0;
ls_desc         varchar2(100);

begin

   open c1(i_min_gsmno,i_max_gsmno);
   loop
     ls_desc :='fetch c1 fail';
     fetch c1 into c_gsm_no;
     exit when c1%NOTFOUND;
          sp_sms_post_data(c_gsm_no,'W',v_code,v_text);
          if v_code=0 then
          update sms_cust set memo='send again ok' where gsm_no=c_gsm_no;
          c_count:=c_count+1;
          end if;
   end loop;
   close c1;
   insert into debug values(sysdate,'call_shortnews modify success'||to_char(c_count));
   commit;
exception when OTHERS THEN
  ls_desc :=ls_desc ||SQLERRM;
  insert into debug values(sysdate,'shortnews modify fali'||ls_desc);
  commit;
end;
/
