-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

CREATE OR REPLACE PROCEDURE sp_m_debit
IS
  v_debit_id  varchar2(8);
  v_fee       NUMBER(10,2);
  v_as_code   NUMBER(1);

  CURSOR C_DEBIT IS
     SELECT DEBIT_ID FROM MDEBIT;
  
BEGIN
 OPEN C_DEBIT;
 begin
  LOOP
     FETCH C_DEBIT INTO v_debit_id;
     EXIT WHEN C_DEBIT%NOTFOUND;
       Select sum(fee) Into v_fee From month_debit_note_det 
       Where debit_id=v_debit_id;
       update month_debit_note set amount=v_fee
       where debit_id=v_debit_id;
  END LOOP;
  exception when NO_DATA_FOUND then
      v_as_code :=1;
 end;
 
  CLOSE c_debit;
     -- v_as_code :=1;
      insert into debug values(sysdate,'update month_debit_note success ' );
  
  COMMIT;
  EXCEPTION
      WHEN OTHERS THEN
      ROLLBACK;
  --    v_as_code := -1;
      insert into debug values(sysdate,'update month_debit_note fail ' );
      commit;
END;
/ 