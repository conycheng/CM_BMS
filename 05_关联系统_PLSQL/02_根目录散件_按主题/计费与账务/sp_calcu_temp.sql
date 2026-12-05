-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *******************************************
*  本SP求每个GSM客户的基值，是实现打1送1的基础
*  结果存在gsm_base_fee
*  create by kevin 98.12.16
*  modify :  kevin 98.12.17 add gsm_no  range
*  modify :  kevin 98.12.18  基值=基值+1求整 免费时间=基值 
*            免费费用=费率*基值 
*  ****************************************** */

CREATE OR REPLACE PROCEDURE sp_calculate_base_fee 
  
IS
  ls_cust_id          gsm_cust.cust_id%TYPE;
  ls_gsm_no           gsm_cust.gsm_no%TYPE;
  ls_desc             VARCHAR2(100);
  ls_location_type    VARCHAR2(1);
  ln_base_fee         NUMBER;
  ln_ave_fee          NUMBER;
  ln_rate             NUMBER;
  ln_fee_rate         NUMBER;
  ln_free_time        NUMBER;
  ln_coun             NUMBER;
  ln_num              NUMBER :=0;
  i                   NUMBER :=1;
  ln_sum              NUMBER :=0;
  ln_temp             NUMBER;
  ln_base_temp        NUMBER;
  ln_free_fee         NUMBER;
  ln_code             NUMBER;

 /* CURSOR C_CUST IS
    SELECT cust_id,gsm_no FROM GSM_CUST ORDER BY GSM_NO; */
  CURSOR C_CUST IS
    SELECT cust_id,b.gsm_no,location_type FROM GSM_CUST G,GSM_BASE B
    WHERE g.gsm_no=b.gsm_no and b.l_num=0
    ORDER BY b.gsm_no;

  CURSOR C_DEBIT IS
    SELECT NVL(SUM(fee),0) FROM debit_note d,debit_note_det t
    WHERE d.debit_id = t.debit_id AND d.cust_id=ls_cust_id
          AND d.debit_type='D' AND fee>0 AND 
          TO_CHAR(debit_date,'YYYY')='1998' 
          AND fee_type IN ('84','87')
    GROUP BY d.debit_date
    ORDER BY SUM(FEE);
BEGIN
 
  OPEN C_CUST;
  LOOP
     FETCH C_CUST INTO ls_cust_id,ls_gsm_no,ls_location_type;
     EXIT WHEN C_CUST%NOTFOUND;

     Open c_debit;
     loop
        ls_desc :='fetch c_debit cursor fail';
        Fetch c_debit Into ln_temp;
        Exit when c_debit%NOTFOUND;

        ln_sum :=ln_temp;

     end loop;
     Close c_debit;
     
     
     if ln_sum>0 then
        ln_ave_fee :=ln_sum;
     

     ln_base_fee :=ln_ave_fee;  --基值
     ln_base_temp :=TRUNC(ln_base_fee);   --基值取整
     If ln_base_temp <> ln_base_fee Then
        ln_base_fee :=ln_base_temp + 1 ;  --有小数则加1
     Else
        ln_base_fee :=ln_base_temp;
     End if;
     if ln_base_fee<60 then
        ln_base_fee :=60;
     end if;
     ln_free_time :=ln_base_fee;    --免费时间=基值
     ln_free_fee  :=0.5 * ln_base_fee;  --免费费用

     ls_desc :='insert into gsm_base_fee fail gsm_no='||ls_gsm_no;
     INSERT INTO gsm_base_fee (gsm_no,base_fee,free_time,free_fee,tran_date,flag,print_flag)
     VALUES (ls_gsm_no,ln_base_fee,ln_free_time,ln_free_fee,SYSDATE,'Y','N');
     
     end if;
     i :=1;
     ln_num :=0;
     ln_sum :=0;
     ln_ave_fee :=0;
     ln_base_fee :=0;
     ln_free_time :=0;
     ln_free_fee :=0;
     ln_temp :=0;
     ln_base_temp :=0;

 
  END LOOP;
  CLOSE C_CUST;
  COMMIT;
 
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  ln_code :=SQLCODE;
  ls_desc :=ls_desc || SQLERRM;
  INSERT INTO DEBUG VALUES(SYSDATE,LS_DESC||ls_gsm_no);
  COMMIT;
END;
/   