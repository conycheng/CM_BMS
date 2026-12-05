-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_calcu_test
is 
  cursor c_debit is 
   select cust_id from gsm_free_fee where free_fee>0;
  ls_cust_id   varchar2(10);
  ls_settle_flag varchar2(1);
  i number :=0;
  ls_desc  varchar2(100);
begin
   open c_debit;
   LOOP
      fetch c_debit into ls_cust_id;
      exit when c_debit%NOTFOUND;
      ls_desc :='insert into month_debit_note_det fail'||ls_cust_id;
       select settle_flag into ls_settle_flag from debit_note 
          where cust_id=ls_cust_id and to_char(debit_date,'yyyy.mm.dd')='1998.12.01';
       if ls_settle_flag='N' then
           insert into debug values(sysdate,ls_cust_id);
           i :=i+1;
       end if;
   END LOOP; 
   close c_debit;
   commit;
  INSERT INTO DEBUG VALUES(SYSDATE,'SUCCESS'||TO_CHAR(I));
  COMMIT;

exception when OTHERS THEN
  ROLLBACK;
  ls_desc :=SQLERRM;
  INSERT INTO DEBUG VALUES(SYSDATE,ls_desc);
  COMMIT;
end;
/