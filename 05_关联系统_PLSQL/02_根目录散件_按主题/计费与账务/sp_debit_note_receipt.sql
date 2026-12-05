-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--该过程算每日收到的话费，每日欠费停机，强制停机，要求停机数
--结果存于debit_note_report
CREATE OR REPLACE PROCEDURE sp_debit_note_receipt 
( v_b_date     VARCHAR2,
  v_e_date     VARCHAR2 )
IS
  v_fee3     NUMBER(12,2);
  v_i         NUMBER(1);
  v_num1      NUMBER(6);
  v_num2      NUMBER(6);
  v_num3      NUMBER(6);
  v_desc      VARCHAR2(100);
BEGIN

  begin
     v_desc :='今日已收话费算错!';
     Select sum(amount) Into v_fee3 From receipt r,receipt_det d 
     Where r.receipt_no=d.receipt_no and r.flag='C' and 
        inv_no is not null and TRAN_DATE>=to_date(v_b_date,'yyyy.mm.dd')
        and tran_date<=to_date(v_e_date,'yyyy.mm.dd');
     EXCEPTION WHEN NO_DATA_FOUND THEN         --今日已收话费
        v_i :=1;
  end;
  begin
     v_desc :='今日已报停客户算错!';
     Select count(gsm_no) Into v_num1 From gsm_cust 
     Where status='L';
     EXCEPTION WHEN NO_DATA_FOUND THEN         --今日已报停客户
        v_i :=1;
  end;
  begin
     v_desc :='今日已欠费停客户算错!';
     Select count(gsm_no) Into v_num2 From gsm_cust 
     Where status='S';
     EXCEPTION WHEN NO_DATA_FOUND THEN         --今日已欠费停客户
        v_i :=1;
  end;
  begin
     v_desc :='今日已强制停客户算错!';
     Select count(gsm_no) Into v_num3 From gsm_cust 
     Where status='F';
     EXCEPTION WHEN NO_DATA_FOUND THEN         --今日已强制停客户
        v_i :=1;
  end;
  v_desc :='Insert into debit_note_report fail';
  Insert into debit_note_report Values(v_b_date,0,0,v_fee3,0,v_num1,v_num2,v_num3);
  Insert into debug values(sysdate,'debit_note_receipt successful');
  COMMIT;
EXCEPTION WHEN OTHERS THEN
     ROLLBACK;
    Insert into debug values(sysdate,'debit_note_receipt fail'||v_desc);
    commit;
END;
/
