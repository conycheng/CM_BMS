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
  (v_gsm_no_1       IN  VARCHAR2,
   v_gsm_no_2       IN  VARCHAR2)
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
    SELECT cust_id,gsm_no,location_type FROM GSM_CUST WHERE gsm_no>=v_gsm_no_1
      AND gsm_no<=v_gsm_no_2
    ORDER BY gsm_no;

  CURSOR C_DEBIT IS
    SELECT NVL(SUM(fee),0) FROM debit_note d,debit_note_det t
    WHERE d.debit_id = t.debit_id AND d.cust_id=ls_cust_id
          AND d.debit_type='D' AND fee>0 AND 
          TO_CHAR(debit_date,'YYYY')='1998' 
          AND fee_type IN ('84','87')
    GROUP BY d.debit_date
    ORDER BY SUM(FEE);
BEGIN
  ls_desc :='Select TO_NUMBER(parm_val) INTO ln_rate FROM SYS_PARM  fail';
  Select TO_NUMBER(parm_val) INTO ln_rate FROM SYS_PARM WHERE parm_seg='GSM_SYSTEM'
       AND parm_name='GSM_RATE';            --得到比值如1.2

  ls_desc :='Select TO_NUMBER(parm_val) INTO ln_fee_rate FROM SYS_PARM  fail';
  Select TO_NUMBER(parm_val) INTO ln_fee_rate FROM SYS_PARM WHERE parm_seg='GSM_SYSTEM'
       AND parm_name='GSM_FEE_RATE';            --得到费率如0.5

  OPEN C_CUST;
  LOOP
     FETCH C_CUST INTO ls_cust_id,ls_gsm_no,ls_location_type;
     EXIT WHEN C_CUST%NOTFOUND;

     If (SubStr(ls_gsm_no,1,6)<>'138259') AND ls_location_type<>'H' Then  --万宝和香港客户除外

     ls_desc :='Select 客户98年交费总月数  fail';
     Select Nvl(Count(debit_id),0) INTO ln_coun From debit_note Where cust_id=ls_cust_id
         AND  debit_type='D' AND amount>0 AND TO_CHAR(debit_date,'YYYY')='1998';
     --得到该客户98年交费总月数
     Open c_debit;
     loop
        ls_desc :='fetch c_debit cursor fail';
        Fetch c_debit Into ln_temp;
        Exit when c_debit%NOTFOUND;
        If i<=2 Then          --去出最低和次低
           i :=i+1;
        Elsif i>2 and i<ln_coun  Then   --最高出外
           i :=i+1;
           ln_num :=ln_num + 1;
           ln_sum :=ln_sum + ln_temp;
        End if;
     end loop;
     Close c_debit;
     
     If ln_num>0 Then                 --最少有四个月交费记录
        ln_ave_fee :=ln_sum/ln_num;   --均值
        ln_base_fee :=ln_rate * ln_ave_fee;  --基值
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
        ln_free_fee  :=ln_fee_rate * ln_base_fee;  --免费费用

        ls_desc :='insert into gsm_base_fee fail gsm_no='||ls_gsm_no;
        INSERT INTO gsm_base_fee (gsm_no,base_fee,free_time,free_fee,tran_date,flag,cust_id)
        VALUES (ls_gsm_no,ln_base_fee,ln_free_time,ln_free_fee,SYSDATE,'Y',ls_cust_id);
     End if;
     i :=1;
     ln_num :=0;
     ln_sum :=0;
     ln_ave_fee :=0;
     ln_base_fee :=0;
     ln_free_time :=0;
     ln_free_fee :=0;
     ln_temp :=0;
     ln_base_temp :=0;

     End if;        --end hk customer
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