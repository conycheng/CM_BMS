-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *****************************************************
 * 该SP实现求出每个客户倒入话费入MONTH_DEBIT_NOTE后算出
 * 每个客户的话费优惠额，插入到month_debit_note_det中，
 * 并修改month_debit_note中的AMOUNT值，它做完后调用
 * sp_gsm_settle_service_fee以完成话费倒入debit_note & debit_note_det中
 * create by kevin   98.12.17
 * modify kevin 98.12.29  cursor c_cust for calcu all
 * modify kevin 99.1.20  due to cust_type='A' or 'I' etc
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
   ls_cust_type       VARCHAR2(1);
   ls_type_flag       VARCHAR2(1);
   ln_base_fee        NUMBER;
   ln_free_fee        NUMBER;
   ln_mob_fee         NUMBER;
   ln_amount          NUMBER;
   ln_act_fee         NUMBER;
   ln_temp            NUMBER;
   ln_code            NUMBER;
   ls_err_desc        VARCHAR2(100);
   li_flag            NUMBER :=0;  --0 default run
   ld_opendate        DATE;
   ld_sysdate         DATE;
      
   CURSOR C_CUST IS 
     SELECT debit_id,cust_id,NVL(amount,0) FROM MONTH_DEBIT_NOTE;

BEGIN
   ls_desc :='open c_cust cursor fail ';   
   Open c_cust;
   Loop
      ls_desc :='fetch c_cust fail';
      Fetch c_cust Into ls_debit_id,ls_cust_id,ln_amount;
      EXIT WHEN C_CUST%NOTFOUND;

      ls_desc :='Select gsm_no,cust_type Into ls_gsm_no From gsm_cust fail!';
      Select gsm_no,cust_type Into ls_gsm_no,ls_cust_type From gsm_cust Where cust_id=ls_cust_id;
      --add kevin 99.1.20
      if ls_cust_type='I' or ls_cust_type='N' then  --old normal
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
         ls_type_flag :='I';
      else     --包月制
         --modify by kevin 99.3.3包月制客户第一个月按普通用户算
         SELECT open_date INTO ld_opendate FROM gsm_cust where cust_id=ls_cust_id;
         SELECT (ADD_MONTHS(TRUNC(SYSDATE,'MON'),-2) + 20) INTO ld_sysdate FROM DUAL;
         IF ld_opendate<=ld_sysdate THEN  --按包月制算
            ls_desc :='select amount from gsm_cust_type cust_type='||ls_cust_type||'fail';
            begin
               Select NVL(amount,0) Into ln_base_fee From gsm_cust_type Where cust_type=ls_cust_type;
            exception when NO_DATA_FOUND then
               ln_base_fee :=288;
            end;
            if ln_base_fee>0 then
               ln_free_fee :=ln_base_fee/2 ;
               ls_type_flag :='D';
               li_flag :=0;
            else
               li_flag :=1;
            end if ;
         ELSE         --按普通用户算
            li_flag :=1;
         END IF;
      end if;

      IF li_flag=0 THEN     --列入优惠计划

      ls_desc :='Select Nvl(sum(fee),0) Into ln_mob_fee From month_debit_note_det fail!';
      Select Nvl(sum(fee),0) Into ln_mob_fee From month_debit_note_det 
      where debit_id=ls_debit_id and fee_type IN ('84','87');

      If ln_mob_fee<=ln_base_fee then
         if ls_type_flag='I' then
            ln_act_fee :=ln_amount;
            ln_temp :=0;
         elsif ls_type_flag='D' then
            ln_act_fee :=ln_amount - ln_mob_fee + ln_base_fee;
            ln_temp :=ln_base_fee - ln_mob_fee;
         end if;
      Elsif (ln_mob_fee > ln_base_fee) AND (ln_mob_fee <= ln_base_fee+ln_free_fee) Then
         if ls_type_flag='I' then
            ln_act_fee :=(ln_amount - ln_mob_fee) + ln_base_fee;
            ln_temp :=ln_mob_fee - ln_base_fee;  
         elsif ls_type_flag='D' then
            ln_act_fee :=ln_amount - ln_mob_fee + ln_base_fee;
            ln_temp :=ln_base_fee - ln_mob_fee;
         end if;
      Elsif (ln_mob_fee > ln_base_fee + ln_free_fee) Then
         if ls_type_flag='I' then
            ln_act_fee :=ln_amount - ln_free_fee; 
            ln_temp :=ln_free_fee;
         elsif ls_type_flag='D' then
            ln_act_fee :=ln_amount - ln_free_fee; 
            ln_temp := -ln_free_fee;
         end if;
      End if;
   
      if ls_type_flag='I' then
         ls_desc :='insert into month_debit_note_det fee_type=99 fail';
         INSERT INTO month_debit_note_det(debit_id,fee_type,unit_fee,unit,qty,fee)
         VALUES(ls_debit_id,'99',ln_temp,'次',1,-ln_temp);
      elsif ls_type_flag='D' then
         ls_desc :='insert into month_debit_note_det fee_type=97 fail';
         INSERT INTO month_debit_note_det(debit_id,fee_type,unit_fee,unit,qty,fee)
         VALUES(ls_debit_id,'97',ln_temp,'次',1,ln_temp);
      end if;

      ls_desc :='INSERT INTO gsm_free_fee fail';
      INSERT INTO gsm_free_fee(cust_id,gsm_no,receipt_date,base_fee,in_fee,act_fee,
                               free_fee,tran_date,opr,flag)
      VALUES(ls_cust_id,ls_gsm_no,trunc(add_months(sysdate,-1),'MONTH'),ln_base_fee,
             ln_amount,ln_act_fee,ln_temp,sysdate,'BMS',ls_type_flag);

      ls_desc :='UPDATE month_debit_note SET amount=ln_act_fee fail';
      UPDATE month_debit_note SET amount=ln_act_fee WHERE debit_id=ls_debit_id;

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
  
END;
/