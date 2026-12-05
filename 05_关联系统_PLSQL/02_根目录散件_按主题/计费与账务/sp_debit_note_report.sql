-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_debit_note_report 
( v_b_date     VARCHAR2,
  v_e_date     VARCHAR2 )
IS
  v_fee1      NUMBER(12,2);
  v_fee2      NUMBER(12,2);
  v_fee3      NUMBER(12,2);
  v_fee4      NUMBER(12,2);
  v_i         NUMBER(1);
BEGIN
  begin
     Select sum(amount) Into v_fee1 From debit_note 
     Where debit_type='D' and tran_date>=trunc(to_date(v_b_date,'yyyy.mm.dd'),'MON')
        and tran_date<=TRUNC(ADD_MONTHS(to_date(v_e_date,'yyyy.mm.dd'),1),'MON');
     EXCEPTION WHEN NO_DATA_FOUND THEN          --本月应收话费
        v_i :=1;
  end;
  begin
     Select sum(amount) Into v_fee2 From debit_note 
     Where debit_type='D' and settle_date>=to_date(v_b_date,'yyyy.mm.dd')
        and settle_date<=to_date(v_e_date,'yyyy.mm.dd') and settle_flag='Y';
     EXCEPTION WHEN NO_DATA_FOUND THEN       --今日已收话费
        v_i :=1;
  end;
  begin
     Select sum(amount) Into v_fee3 From debit_note 
     Where debit_type='I' and TRAN_DATE>=to_date(v_b_date,'yyyy.mm.dd')
        and tran_date<=to_date(v_e_date,'yyyy.mm.dd');
     EXCEPTION WHEN NO_DATA_FOUND THEN         --今日应收前台费用
        v_i :=1;
  end;
  begin
     Select sum(amount) Into v_fee4 From debit_note 
     Where debit_type='I' and TRAN_DATE>=to_date(v_b_date,'yyyy.mm.dd')
        and tran_date<=to_date(v_e_date,'yyyy.mm.dd') and settle_flag='Y';
     EXCEPTION WHEN NO_DATA_FOUND THEN    --今日已收前台费用
        v_i :=1;
  end;
  Insert into debit_note_report Values(v_b_date,v_fee1,v_fee2,v_fee3,v_fee4);
  Insert into debug values(sysdate,'debit_note_report successful');
  COMMIT;
EXCEPTION WHEN OTHERS THEN
     ROLLBACK;
    Insert into debug values(sysdate,'debit_note_report fail');
    commit;
END;
/
