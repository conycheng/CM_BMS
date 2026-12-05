-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or Replace Procedure sp_auto_shortmessage_post(i_min_gsmno in varchar2,i_max_gsmno in varchar2)
     is

cursor c1(min_gsmno varchar2,max_gsmno varchar2) is	
       select gsm_no,NVL(call_forward,''),NVL(call_shortnews,''),gsm_0203.cust_id from gsm_0203,gsm_cust where gsm_0203.cust_id=gsm_cust.cust_id and gsm_cust.gsm_no>=min_gsmno and gsm_cust.gsm_no<=max_gsmno and gsm_0203.flag='Y';

c_gsm_no        varchar2(10);
c_cust_id       varchar2(15);
c_call_forward  varchar2(1);
c_call_shortnews varchar2(1);
v_text		VARCHAR2(100);
v_code		number;
c_count         number :=0;
ls_gsm_no       varchar2(10);
ls_desc         varchar2(100);

begin
      
   open c1(i_min_gsmno,i_max_gsmno);
   loop
     ls_desc :='fetch c1 fail';
     fetch c1 into c_gsm_no,c_call_forward,c_call_shortnews,c_cust_id;
     exit when c1%NOTFOUND;

     if c_call_forward<>'Y' then
        ls_desc :='update gsm_cust set call_forward=c fail'||c_gsm_no;
        update gsm_cust set call_forward='C' where cust_id=c_cust_id;
        ls_desc :='update gsm_cust set call_shortnews=c fail'||c_gsm_no;
        update gsm_cust set call_shortnews='C' where cust_id=c_cust_id;
     elsif c_call_forward='Y' and c_call_shortnews<>'C' then
        ls_desc :='update gsm_cust set call_shortnews=c fail2'||c_gsm_no;
        update gsm_cust set call_shortnews='C' where cust_id=c_cust_id;
     end if;
  
     sp_gsm_post(c_gsm_no,'M','BMS',v_code,v_text);
     IF v_code = 0	THEN
       begin
          ls_desc :='select count(*) from sms_cust fail';
          select gsm_no into ls_gsm_no from sms_cust where gsm_no=c_gsm_no;
       exception WHEN NO_DATA_FOUND THEN
           ls_desc :='insert into sms_cust fail'||c_gsm_no;
          insert into sms_cust(gsm_no,status,passwd,mobile_type,call_word,repl_word,open_date) 
          values(c_gsm_no,'A','0000','E','请问贵姓找机主?',
         '您好,请问有什么能帮您?',sysdate);
          sp_sms_post_data(c_gsm_no,'W',v_code,v_text);
          if v_code=0 then
             c_count :=c_count + 1;
          end if;
       end;
       ls_desc :='update gsm_0203 set flag=a  fail';
       update gsm_0203 set flag='A' where cust_id=c_cust_id;
       commit;
    ELSE
       rollback;
    END IF;

   end loop;
   close c1;
   insert into debug values(sysdate,'call_shortnews modify success'||to_char(c_count));
   commit;
exception when OTHERS THEN
  ROLLBACK;
  ls_desc :=ls_desc ||SQLERRM;
  insert into debug values(sysdate,'shortnews modify fali'||ls_desc);
  commit;
end;
/