-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_send_info

IS 
  ls_gsm_no    VARCHAR2(10);
  v_resp       NUMBER;
  v_rtext      VARCHAR2(100);
  i            NUMBER:=0;
  
  CURSOR C_GSM_NO IS
   SELECT gsm_no FROM gsm_cust WHERE autopay_code is not null
       and autopay_bank_account is not null and location_type<>'H'
       and call_shortnews='N' order by gsm_no;

BEGIN
  open c_gsm_no;
  LOOP
  FETCH c_gsm_no Into ls_gsm_no;
  EXIT WHEN c_gsm_no%NOTFOUND;
      update gsm_cust set call_forward='Y' ,call_shortnews='C'
      where gsm_no=ls_gsm_no;
      commit;
      sp_gsm_post(ls_gsm_no, 'M', 'BMS', v_resp, v_rtext); 
      i :=i+1;
      begin
        insert into sms_cust(gsm_no,status,passwd,mobile_type,call_word,repl_word,open_date) 
        values(ls_gsm_no,'A','0000','C','请问贵姓找机主?',
         '您好,请问有什么能帮您?',sysdate);
         commit;
        sp_sms_post_data(ls_gsm_no,'W',v_resp,v_rtext); 
            
      exception WHEN OTHERS THEN
         i: =i;
      end;  
  END LOOP;
  CLOSE C_GSM_NO;
  insert into debug values(sysdate,to_char(i));
  commit;
EXCEPTION WHEN OTHERS THEN
  insert into debug values(sysdate,ls_gsm_no);
  commit;
END;
/
SHOW ERROR
