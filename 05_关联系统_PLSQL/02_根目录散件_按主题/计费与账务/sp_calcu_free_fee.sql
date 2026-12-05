-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *****************************************************
 * 该SP实现求出每个客户倒入话费入MONTH_DEBIT_NOTE后算出
 * 每个客户的话费优惠额，插入到month_debit_note_det中，
 * 并修改month_debit_note中的AMOUNT值，它做完后调用
 * sp_gsm_settle_service_fee以完成话费倒入debit_note & debit_note_det中
 * create by kevin   98.12.17
 * modify kevin 98.12.29  cursor c_cust for calcu all
 * ****************************************************** */

CREATE OR REPLACE PROCEDURE sp_calculate_free_amount
  (v_code             OUT     NUMBER,
   v_desc             OUT     VARCHAR2 )
IS 
   ls_gsm_no          gsm_cust.gsm_no%TYPE;
   ls_desc            VARCHAR2(100);
   ls_debit_id        month_debit_note.debit_id%TYPE;
   ls_flag            VARCHAR2(1);
   ls_cust_id         gsm_cust.cust_id%TYPE;
   ln_base_fee        NUMBER;
   ln_free_fee        NUMBER;
   ln_mob_fee         NUMBER;
   ln_amount          NUMBER;
   ln_act_fee         NUMBER;
   ln_temp            NUMBER;
   ln_code            NUMBER;
   ls_err_desc        VARCHAR2(100);
   li_flag            NUMBER :=0;  --0 default run
      
   CURSOR C_CUST IS 
     SELECT debit_id,cust_id,NVL(amount,0) FROM MONTH_DEBIT_NOTE;

BEGIN
   ls_desc :='open c_cust cursor fail ';   
   Open c_cust;
   Loop
      ls_desc :='fetch c_cust fail';
      Fetch c_cust Into ls_debit_id,ls_cust_id,ln_amount;
      EXIT WHEN C_CUST%NOTFOUND;

      ls_desc :='Select gsm_no Into ls_gsm_no From gsm_cust fail!';
      Select gsm_no Into ls_gsm_no From gsm_cust Where cust_id=ls_cust_id;
      Begin
        Select Nvl(base_fee,0),Nvl(free_fee,0),flag Into ln_base_fee,ln_free_fee,ls_flag
        From gsm_base_fee  Where cust_id=ls_cust_id;
      Exception WHEN NO_DATA_FOUND THEN
        v_code :=0;
        v_desc :=ls_gsm_no||'客户在gsm_base_fee中没记录';
        li_flag :=1;
      End;

      If ls_flag='N' Then
         v_code :=0;
         v_desc :=ls_gsm_no||'客户不参加打1送1计划';
         li_flag :=1;
      End if;

      IF li_flag=0 THEN

      ls_desc :='Select Nvl(sum(fee),0) Into ln_mob_fee From month_debit_note_det fail!';
      Select Nvl(sum(fee),0) Into ln_mob_fee From month_debit_note_det 
      where debit_id=ls_debit_id and fee_type IN ('84','87');

      If ln_mob_fee<=ln_base_fee then
         ln_act_fee :=ln_amount;
         ln_temp :=0;
      Elsif (ln_mob_fee > ln_base_fee) AND (ln_mob_fee <= ln_base_fee+ln_free_fee) Then
         ln_act_fee :=(ln_amount - ln_mob_fee) + ln_base_fee;
         ln_temp :=ln_mob_fee - ln_base_fee;  
      Elsif (ln_mob_fee > ln_base_fee + ln_free_fee) Then
         ln_act_fee :=ln_amount - ln_free_fee; 
         ln_temp :=ln_free_fee;
      End if;
   
      ls_desc :='insert into month_debit_note_det fee_type=99 fail';
      INSERT INTO month_debit_note_det(debit_id,fee_type,unit_fee,unit,qty,fee)
      VALUES(ls_debit_id,'99',ln_temp,'次',1,-ln_temp);
  
      ls_desc :='UPDATE month_debit_note SET amount=ln_act_fee fail';
      UPDATE month_debit_note SET amount=ln_act_fee WHERE debit_id=ls_debit_id;

      ls_desc :='INSERT INTO gsm_free_fee fail';
      INSERT INTO gsm_free_fee(cust_id,gsm_no,receipt_date,base_fee,in_fee,act_fee,
                               free_fee,tran_date,opr,flag)
      VALUES(ls_cust_id,ls_gsm_no,trunc(add_months(sysdate,-1),'MONTH'),ln_base_fee,
             ln_amount,ln_act_fee,ln_temp,sysdate,'1ZL','I');
      ln_temp :=0;
      ln_act_fee :=0;
    END IF;
    li_flag :=0;
 
   End loop;
   CLOSE C_CUST;
   COMMIT;     
 
   sp_gsm_settle_service_fee(ln_code,ls_err_desc);
   if ln_code<>0 then
      v_code := -1109;
      v_desc :=ls_err_desc||' 系统结算话费出错';
      Return;
   end if;  
   v_code :=0;
   v_desc :='SUCCESS';
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_code :=SQLCODE;
   v_desc :=ls_desc || SQLERRM;
   INSERT INTO DEBUG VALUES(SYSDATE,ls_desc||ls_cust_id);
   commit;
  
END;
/