-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--该过程求每年一月到目前月的应收话费，实收话费，还欠话费的细节，每天更新一次，存
--于debit_det_temp
--last modify by kevin 1998.04.27

CREATE OR REPLACE PROCEDURE sp_debit_det
IS
  v_fee1      NUMBER(12,2);
  v_i         NUMBER(1);
  v_num1      NUMBER(2);
  v_b_date    DATE;
  v_e_date    DATE;
  i           NUMBER(2);
  ls_err_msg  VARCHAR2(100);
  v_p_date    DATE;
  v_fee_type  VARCHAR2(2);
  v_descript  VARCHAR2(40);

  CURSOR C_YS IS
     SELECT SUM(FEE),FEE_TYPE FROM DEBIT_NOTE D,DEBIT_NOTE_DET T
     WHERE D.DEBIT_ID=T.DEBIT_ID AND DEBIT_TYPE='D' AND 
           DEBIT_DATE=v_p_date
     GROUP BY FEE_TYPE;     --应收话费细目
  CURSOR C_SH IS
     SELECT SUM(FEE),FEE_TYPE FROM RECEIPT R,RECEIPT_DET D
     WHERE R.RECEIPT_NO=D.RECEIPT_NO AND FLAG='C' 
           AND (INV_NO is not null) AND RECEIPT_DATE=v_p_date 
     GROUP BY FEE_TYPE;     --实收话费细目
  CURSOR C_WS IS
     SELECT SUM(FEE),FEE_TYPE FROM DEBIT_NOTE D,DEBIT_NOTE_DET T
     WHERE D.DEBIT_ID=T.DEBIT_ID AND DEBIT_TYPE='D' AND 
           SETTLE_FLAG='N' AND DEBIT_DATE=v_p_date   
     GROUP BY FEE_TYPE;     --未收话费细目

BEGIN 
  ls_err_msg :='delete from debit_det_temp fail ';
  delete from debit_det_temp;
  commit;
  ls_err_msg :='select from dual1 fail ';
  Select trunc(sysdate,'YEAR') Into v_b_date 
  From Dual;      
  ls_err_msg :='select from dual2 fail ';
  Select trunc(sysdate,'MONTH') Into v_e_date 
  From Dual;      
  ls_err_msg :='select from dual3 fail ';
  Select MONTHS_BETWEEN(v_e_date,v_b_date) Into v_num1 From Dual;  
  v_p_date :=v_b_date;
  FOR i IN 1..v_num1 LOOP
    OPEN C_YS;
    LOOP
       FETCH C_YS INTO v_fee1,v_fee_type;
       EXIT WHEN C_YS%NOTFOUND;
       ls_err_msg :='select descript from fee_type fail';
       select descript into v_descript from gsm_fee_price where fee_type=v_fee_type;
       ls_err_msg :='insert into debit_det_temp of 应收金额 fali';
       INSERT INTO DEBIT_DET_TEMP VALUES(TO_CHAR(v_p_date,'YYYY.MM'),v_descript,v_fee1,'Y');
    END LOOP;
    CLOSE C_YS;
    OPEN C_SH;
    LOOP
       FETCH C_SH INTO v_fee1,v_fee_type;
       EXIT WHEN C_SH%NOTFOUND;
       ls_err_msg :='select descript from fee_type fail';
       select descript into v_descript from gsm_fee_price where fee_type=v_fee_type;
       ls_err_msg :='insert into debit_det_temp of 实收金额 fali';
       INSERT INTO DEBIT_DET_TEMP VALUES(TO_CHAR(v_p_date,'YYYY.MM'),v_descript,v_fee1,'S');
    END LOOP;
    CLOSE C_SH; 
    OPEN C_WS;
    LOOP
       FETCH C_WS INTO v_fee1,v_fee_type;
       EXIT WHEN C_WS%NOTFOUND;
       ls_err_msg :='select descript from fee_type fail';
       select descript into v_descript from gsm_fee_price where fee_type=v_fee_type;
       ls_err_msg :='insert into debit_det_temp of 未收金额 fali';
       INSERT INTO DEBIT_DET_TEMP VALUES(TO_CHAR(v_p_date,'YYYY.MM'),v_descript,v_fee1,'W');
    END LOOP;
    CLOSE C_WS;
    v_b_date :=v_p_date;
    Select TRUNC(ADD_MONTHS(v_b_date,1),'MONTH') into v_p_date From Dual;
END LOOP;
INSERT INTO DEBUG VALUES(SYSDATE,'SP_DEBIT_DET SUCCESSFUL');
COMMIT;
EXCEPTION WHEN OTHERS THEN
     ROLLBACK;
    ls_err_msg :=ls_err_msg ||SQLERRM;
    Insert into debug values(sysdate,'debit_det_temp fail '||ls_err_msg);
    commit;
END;
/
