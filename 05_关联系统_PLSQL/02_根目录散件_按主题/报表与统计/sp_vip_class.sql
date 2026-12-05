-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_vip_class
  (v_date_b  IN VARCHAR2,
   v_date_e  IN VARCHAR2,
   v_fee_1   IN VARCHAR2,
   v_fee_2   IN VARCHAR2,
   v_no_b    IN VARCHAR2,
   v_no_e    IN VARCHAR2 )
IS 
   v_cust_id    varchar2(15);
   v_avg_fee    varchar2(10);
   v_gsm_no     varchar2(10);
   ls_date_b    VARCHAR2(10);
   ls_date_e    VARCHAR2(10);
   ls_fee_1     VARCHAR2(12);
   ls_fee_2     VARCHAR2(12);
   ls_no_b      VARCHAR2(10);
   ls_no_e      VARCHAR2(10); 
   l_date       VARCHAR2(22);
   v_status     VARCHAR2(1);

   CURSOR C_CUST_ID IS
     SELECT CUST_ID,TO_CHAR(AVG(AMOUNT),'99999.99') FROM DEBIT_NOTE WHERE DEBIT_TYPE='D'
     AND DEBIT_DATE>=TO_DATE(ls_date_b,'YYYY.MM.DD')
     AND DEBIT_DATE<=TO_DATE(ls_date_e,'YYYY.MM.DD')
     GROUP BY CUST_ID  HAVING SUM(AMOUNT)/COUNT(CUST_ID)>=TO_NUMBER(ls_fee_1)
     AND SUM(AMOUNT)/COUNT(CUST_ID)<=TO_NUMBER(ls_fee_2);
BEGIN
   If v_date_b='NULL' Then
      ls_date_b :=TO_CHAR(TRUNC(SYSDATE,'YEAR'),'YYYY.MM.DD');
   Else
      ls_date_b :=v_date_b;
   End if;
   If v_date_e='NULL' Then
      ls_date_e :=TO_CHAR(TRUNC(SYSDATE,'MONTH'),'YYYY.MM.DD');
   Else
      ls_date_e :=v_date_e;
   End if;
   If v_fee_1='NULL' Then
      ls_fee_1 :='3000';
   Else
      ls_fee_1 :=v_fee_1;
   End if;
   If v_fee_2='NULL' Then
      ls_fee_2 :='10000';
   Else
      ls_fee_2 :=v_fee_2;
   End if;
   If v_no_b='NULL' Then
      ls_no_b :='1360000000';
   Else 
      ls_no_b :=v_no_b;
   End if;
   If v_no_e='NULL' Then
      ls_no_e :='1399999999';
   Else
      ls_no_e :=v_no_e;
   End if;

   l_date :=SUBSTR(ls_date_b,1,7)||'-'||SUBSTR(ls_date_e,1,7);
 
   OPEN C_CUST_ID;
   LOOP
   FETCH C_CUST_ID INTO v_cust_id,v_avg_fee;
   EXIT WHEN C_CUST_ID%NOTFOUND;
     SELECT gsm_no,status INTO v_gsm_no,v_status FROM GSM_CUST WHERE cust_id=v_cust_id;
     if v_status='A' then
        INSERT INTO GSM_VIP_TEMP1  (gsm_no,amount,l_date)
        VALUES(v_gsm_no,v_avg_fee,l_date);     
     end if;
   END LOOP;
   CLOSE C_CUST_ID;
   COMMIT;
EXCEPTION  
   WHEN OTHERS THEN
      ROLLBACK;
END;
/