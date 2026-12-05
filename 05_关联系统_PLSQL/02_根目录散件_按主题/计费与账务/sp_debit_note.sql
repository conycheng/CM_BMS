-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--该过程求每年一月到目前月的应收话费，实收话费，还欠话费，每天更新一次，存
--于debit_temp
--last modify by kevin 1998.04.27
--执行它之前先运行sp_debit_det

CREATE OR REPLACE PROCEDURE sp_debit_note

IS
  v_fee1      NUMBER(12,2);
  v_fee2      NUMBER(12,2);
  v_fee3      NUMBER(12,2);
  v_fee       NUMBER(12,2);
  v_b_date     VARCHAR2(10);
  i           NUMBER(2) :=1;
  CURSOR C_DET IS 
    SELECT REPORT_DATE,SUM(AMOUNT) FROM DEBIT_DET_TEMP GROUP BY REPORT_DATE,FLAG
    ORDER BY REPORT_DATE;      --FLAG SORT IS 'S','W','Y'
BEGIN 
  Delete from debit_temp;
  COMMIT;
  OPEN C_DET;
  LOOP
     FETCH C_DET INTO v_b_date,v_fee;
     EXIT WHEN C_DET%NOTFOUND;
     If i=1 Then
        v_fee1 :=v_fee;        --实收话费
        i :=i + 1;
     Elsif i=2 Then
        v_fee2 :=v_fee;        --未收话费
        i :=i + 1;
     Elsif i=3 Then
        v_fee3 :=v_fee;        --应收话费
        i :=1;
        INSERT INTO DEBIT_TEMP(report_date,y_amount,s_amount,q_amount)
        VALUES(v_b_date,v_fee3,v_fee1,v_fee2);
     End if;
  END LOOP;
Insert into debug values(sysdate,'debit_note successful');
COMMIT;
EXCEPTION WHEN OTHERS THEN
     ROLLBACK;
    Insert into debug values(sysdate,'debit_note fail');
    commit;
END;
/
