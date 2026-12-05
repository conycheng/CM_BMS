-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--退保证金
--create by kevin 98.10.14
--last modify by kevin 98.11.04
--98.11.30 by kevin

CREATE OR REPLACE PROCEDURE sp_return_guarant
( v_gsm_no        IN  VARCHAR2,
  v_r_fee         IN  NUMBER,   --应返回的(包括利息)
  v_c_fee         IN  NUMBER,   --应交的
--  v_flag          IN  VARCHAR2,
  v_opr           IN  VARCHAR2,
  v_site          IN  VARCHAR2,
  v_err_code      OUT NUMBER,
  v_err_desc      OUT VARCHAR2
)IS
   ls_cust_id    VARCHAR2(15);
   ls_err_desc   VARCHAR2(100);
   ld_rate       NUMBER(6,2);
   ld_guarant    NUMBER(6,2);
   ls_debit_id   VARCHAR2(8);
   ls_receipt_no varchar2(8);
   ls_tran_id    varchar2(10);
   --ld_fee        NUMBER(10,2);
 
BEGIN
   If v_site<>'M12' Then
      v_err_code :=1;
      v_err_desc :='该功能只能在金威7楼前台办理';
      Return;
   End if;
   select gsm_debit_id_seq.nextval into ls_debit_id from dual;
   select gsm_receipt_no_seq.nextval into ls_receipt_no from dual;
   select gsm_tran_id_seq.nextval into ls_tran_id from dual;

   SELECT NVL(guarant_amount,0),cust_id INTO ld_guarant ,ls_cust_id
   FROM gsm_cust WHERE GSM_NO=v_gsm_no;

   IF ld_guarant=0 THEN
      ld_guarant :=3000;
   END IF;
 --  ld_fee=v_r_fee - v_c_fee   --应该返还的-应该交的
   ld_rate :=(v_r_fee + v_c_fee) - ld_guarant;     --利息  modify 98.11.30

  -- If v_flag='N' or ld_fee <0 Then   --不转为结算话费
      ls_err_desc :='UPDATE gsm_cust SET guarant_amount=v_c_fee fail!';
      UPDATE gsm_cust SET guarant_amount=v_c_fee WHERE GSM_NO=v_gsm_no;

      ls_err_desc :='INSERT INTO DEBIT——NOTE FOR 退保证金 FAIL!';
      INSERT INTO debit_note(debit_id,cust_id,debit_type,settle_flag,
           settle_date,amount,opr,tran_site,tran_date,memo)
      VALUES(ls_debit_id,ls_cust_id,'I','Y',sysdate,-v_r_fee,
             v_opr,v_site,sysdate,'退保证金和利息再交保证金');

      ls_err_desc :='INSERT INTO DEBIT_NOTE_DET FOR 退保证金本金 FAIL!';
      INSERT INTO debit_note_det(debit_id,fee_type,fee,memo)
      VALUES(ls_debit_id,'29',-ld_guarant,'保证金本金');

      ls_err_desc :='INSERT INTO DEBIT_NOTE_DET FOR 退保证金利息 FAIL!';
      INSERT INTO debit_note_det(debit_id,fee_type,fee,memo)
      VALUES(ls_debit_id,'28',-ld_rate,'保证金利息');

      ls_err_desc :='INSERT INTO DEBIT_NOTE_DET FOR 交保证金 FAIL!';
      INSERT INTO debit_note_det(debit_id,fee_type,fee,memo)
      VALUES(ls_debit_id,'29',v_c_fee,'交保证金');

      ls_err_desc :='INSERT INTO RECEIPT_REL FAIL!';
      INSERT INTO debit_receipt_rel(debit_id,receipt_no)
      VALUES(ls_debit_id,ls_receipt_no);
      
      ls_err_desc :='INSERT INTO RECEIPT FOR 退保证金 FAIL!';
      INSERT INTO receipt(receipt_no,cust_id,pay_type,amount,flag,
          tran_date,tran_site,opr,memo)
      VALUES(ls_receipt_no,ls_cust_id,'C',-v_r_fee,'C',
          sysdate,v_site,v_opr,'退保证金和利息再交保证金');

      ls_err_desc :='INSERT INTO RECEIPT_DET FOR 退保证金本金 FAIL!';
      INSERT INTO receipt_det(receipt_no,fee_type,fee,memo)
      VALUES(ls_receipt_no,'29',-ld_guarant,'退保证金本金');

      ls_err_desc :='INSERT INTO RECEIPT_DET FOR 退保证金利息 FAIL!';
      INSERT INTO receipt_det(receipt_no,fee_type,fee,memo)
      VALUES(ls_receipt_no,'28',-ld_rate,'退保证金利息');

      ls_err_desc :='INSERT INTO RECEIPT_DET FOR 交保证金 FAIL!';
      INSERT INTO receipt_det(receipt_no,fee_type,fee,memo)
      VALUES(ls_receipt_no,'29',v_c_fee,'交保证金');
      
      ls_err_desc :='INSERT INTO GSM_TRAN FOR 交保证金 FAIL!';
      INSERT INTO gsm_tran(gsm_tran_id,cust_id,tran_type,tran_date,
             descript,opr,tran_site,flag,debit_id)
      VALUES(ls_tran_id,ls_cust_id,'44',sysdate,'退保证金和交保证金',
             v_opr,v_site,'Y',ls_debit_id);
      INSERT INTO gsm_tran_value(gsm_tran_id,table_name,field_name,
              old_value,new_value)
      VALUES(ls_tran_id,'GSM_CUST','GUARANT_AMOUNT',to_char(ld_guarant),
             to_char(v_c_fee));
 
   --End if;
   COMMIT;
   v_err_code :=0;
   v_err_desc :='OK';
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_err_code :=1;
   v_err_desc :=ls_err_desc ||SQLERRM;
END;
/
SHOW ERROR