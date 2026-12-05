-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--该过程用于产生客户交费信息
--name sp_dms_receipt_fee
--create by kevin 98.8.17
--modify by kevin 98.9.3

CREATE OR REPLACE PROCEDURE sp_dms_receipt_fee
( v_cust_id    IN VARCHAR2,
  v_fee_num    IN NUMBER,
  v_tran_site  IN VARCHAR2,
  v_opr        IN VARCHAR2,
  v_flag       IN VARCHAR2,
  v_debit_id   OUT VARCHAR2,
  v_receipt_id OUT VARCHAR2,
  v_item_flag  OUT VARCHAR2,
  v_err_code   OUT NUMBER,
  v_err_desc   OUT VARCHAR2
)IS
   ls_err_desc   VARCHAR2(100);
   ls_debit_id   VARCHAR2(10);
   ls_fee_type   VARCHAR2(2);
   ld_unit_fee   NUMBER(10,2);
   ld_all_fee    NUMBER(10,2);
   ls_receipt_id    VARCHAR2(10);
   ls_user_type  VARCHAR2(1);

BEGIN
   If v_flag='P' Then     --有参数传过来,表明dms_debit_note里有数据
         Select dms_debit_id,amount  Into ls_debit_id,ld_all_fee From dms_debit_note
           where cust_id=v_cust_id and settle_flag='N'
           and tran_date>=(select max(tran_date) from dms_debit_note
                where cust_id=v_cust_id and settle_flag='N');

         Select dms_receipt_id_seq.NEXTVAL into ls_receipt_id From dual;
         INSERT INTO dms_tmp_receipt (dms_receipt_id,cust_id,pay_type,amount,flag,
             tran_site,tran_date,opr)
         VALUES(ls_receipt_id,v_cust_id,'C',ld_all_fee,'C',v_tran_site,sysdate,v_opr);
         INSERT INTO dms_tmp_debit_note_det (select * from dms_debit_note_det 
            where dms_debit_id=ls_debit_id);
         INSERT INTO dms_tmp_debit_receipt VALUES(ls_receipt_id,ls_debit_id);

     v_item_flag :='P';   --该参数供F8存盘时用
  Else            --没有参数传过来，就是交月服务费 98.9.13
    v_item_flag :='N';
    Select service_type Into ls_user_type From dms_cust where cust_id=v_cust_id;
    select price into ld_unit_fee from dms_month_price where fee_type='02' and 
           service_type=ls_user_type;
    Select dms_receipt_id_seq.NEXTVAL into ls_receipt_id From dual;
    ld_all_fee :=ld_unit_fee*v_fee_num;
    INSERT INTO dms_tmp_receipt (dms_receipt_id,cust_id,pay_type,amount,flag,
             tran_site,tran_date,opr)
      VALUES(ls_receipt_id,v_cust_id,'C',ld_all_fee,'C',v_tran_site,sysdate,v_opr);
    Select dms_debit_id_seq.NextVal Into ls_debit_id from dual;
    Insert into dms_tmp_debit_note_det(dms_debit_id,fee_type,unit,unit_fee,qty,fee)
       Values(ls_debit_id,'02','月',ld_unit_fee,v_fee_num,ld_all_fee);
   
    INSERT INTO dms_tmp_debit_receipt VALUES(ls_receipt_id,ls_debit_id);

  End if;
  COMMIT;
  v_debit_id :=ls_debit_id;
  v_receipt_id :=ls_receipt_id;
  v_err_code :=0;
  v_err_desc :='success';

EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  v_err_code :=SQLCODE;
  v_err_desc :=ls_err_desc||SQLERRM;
END;
/