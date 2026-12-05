-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_cust_test
is
  ls_cust_id      gsm_cust.cust_id%TYPE;
  ls_gsm_no       gsm_cust.gsm_no%TYPE;
  ls_desc         varchar2(100);  
  li_num          number:=0;
   i   number;
  CURSOR C_GSM_NO IS
   SELECT gsm_no FROM GSM_BASE_FEE ORDER BY GSM_NO;
BEGIN
   Open c_gsm_no;
   Loop
      fetch c_gsm_no into ls_gsm_no;
      exit when c_gsm_no%NOTFOUND;
    begin
      select cust_id into ls_cust_id from gsm_cust where gsm_no=ls_gsm_no;
 
      update gsm_base_fee set cust_id=ls_cust_id where gsm_no=ls_gsm_no;
      li_num :=li_num + 1;
    exception when NO_DATA_FOUND THEN
      i :=0;
    end ;
   END LOOP;
   CLOSE C_GSM_NO; 
   insert into debug values(sysdate,to_char(li_num));
   COMMIT;
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   ls_desc :=SQLERRM;
   insert into debug values(sysdate,ls_desc||ls_gsm_no);
   commit;
END;
/