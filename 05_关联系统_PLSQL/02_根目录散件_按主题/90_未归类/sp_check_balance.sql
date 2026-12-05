-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_check_balance
IS
  CURSOR c_cust IS
     SELECT cust_id FROM gsm_cust ORDER BY cust_id;
  ls_custid       VARCHAR2(15);
  ln_amount       NUMBER(7,2);
  ls_desc         VARCHAR2(100);
     
BEGIN
  OPEN c_cust;
  LOOP
  FETCH c_cust INTO ls_custid;
  EXIT WHEN c_cust%NOTFOUND;
     begin
        select NVL(SUM(amount),0) Into ln_amount
        from debit_note where cust_id=ls_custid
        and debit_type='D' and settle_flag='N';
     exception WHEN OTHERS THEN
        ln_amount :=0;
     end;  
     ls_desc :='Update gsm_cust Set balance= -ln_amount fail'; 
     Update gsm_cust Set balance= -ln_amount Where cust_id=ls_custid;
     commit;
  END LOOP;
  CLOSE c_cust;
  insert into debug values(sysdate,'success');
  commit;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;  
  insert into debug values(sysdate,'balance fail'||ls_desc||ls_custid);
  commit;
END;
/