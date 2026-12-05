-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--this procedure is used for get back old value when the tran is cancellation
--name sp_dms_tran_back
--create by kevin 98.8.12
--last modify by kevin 98.8.12

CREATE OR REPLACE PROCEDURE sp_dms_tran_back
( v_tran_id     IN  VARCHAR2,
  v_tran_type   IN  VARCHAR2,
  v_err_code    OUT NUMBER,
  v_err_desc    OUT VARCHAR2
)IS
  ls_err_desc    VARCHAR2(100);
  ls_field_name  VARCHAR2(30);
  ls_old_value   VARCHAR2(40);
  ls_pass        VARCHAR2(10);
  ls_status      VARCHAR2(1);
  ls_debit_type  VARCHAR2(1);
  ls_tel_no      VARCHAR2(30);
  ls_address     VARCHAR2(60);
  ls_bank        VARCHAR2(4);
  ls_bank_add    VARCHAR2(30);
  ls_bank_acc    VARCHAR2(30);
  ls_bank_name   VARCHAR2(30);
  ls_receipt_id  VARCHAR2(10);
  ls_cust_id     VARCHAR2(12);
  ls_debit_id    VARCHAR2(10);
  ls_memo        VARCHAR2(60);
  ls_inv         VARCHAR2(12);

  CURSOR C_TRAN_VALUE IS
     Select field_name,old_value From dms_tran_value WHere dms_tran_id=v_tran_id;
BEGIN
  ls_err_desc :='select cust_id dms_debit_id from dms_tran fail';
  Select cust_id,dms_debit_id into ls_cust_id,ls_debit_id From dms_tran Where dms_tran_id=v_tran_id;
  begin
    if length(ls_debit_id)=10 then
       ls_err_desc :='select dms_receipt_id into ls_receipt_id from dms_debit_receipt_rel fail';
       select dms_receipt_id into ls_receipt_id from dms_debit_receipt_rel where dms_debit_id=ls_debit_id;
    end if;
  exception when NO_DATA_FOUND then
    ls_receipt_id :='0';
  end;
  If v_tran_type='01' Then         --开户
     ls_err_desc :='update ... v_tran_type=01 fail';
     Update dms_cust Set status='D' Where cust_id=ls_cust_id;
     Update dms_tran Set flag='V' Where dms_tran_id=v_tran_id;
     Update dms_debit_note Set settle_flag='V' where dms_debit_id=ls_debit_id;
     if length(ls_receipt_id)=10 Then
        Update dms_receipt Set flag='V' where dms_receipt_id=ls_receipt_id;
     end if;
  Elsif v_tran_type='11' Then      --修改其他资料
     OPEN C_TRAN_VALUE;
     LOOP
        FETCH C_TRAN_VALUE INTO ls_field_name,ls_old_value;
        EXIT WHEN C_TRAN_VALUE%NOTFOUND;
        if ls_field_name='debit_type' then
           ls_debit_type :=ls_old_value;
        elsif ls_field_name='tel_no' then
           ls_tel_no :=ls_old_value;
        elsif ls_field_name='address' then
           ls_address :=ls_old_value;
        elsif ls_field_name='bank' then
           ls_bank :=ls_old_value;
        elsif ls_field_name='bank_add' then
           ls_bank_add :=ls_old_value;
        elsif ls_field_name='bank_account' then
           ls_bank_acc :=ls_old_value;
        elsif ls_field_name='bank_name' then
           ls_bank_name :=ls_old_value;
        elsif ls_field_name='memo' then
           ls_memo :=ls_old_value;
        end if;
     END LOOP;
     CLOSE C_TRAN_VALUE;
     ls_err_desc :='update ... v_tran_type=11 fail';
     Update dms_cust SET debit_type=ls_debit_type,tel_no=ls_tel_no,address=ls_address,
            bank=ls_bank,bank_add=ls_bank_add,bank_account=ls_bank_acc,
            bank_name=ls_bank_name,memo=ls_memo
     WHERE cust_id=ls_cust_id;
     Update dms_tran SET flag='V' WHERE dms_tran_id=v_tran_id;
  Elsif v_tran_type='12' Then      --修改密码
     OPEN C_TRAN_VALUE;
     LOOP
        FETCH C_TRAN_VALUE INTO ls_field_name,ls_old_value;
        EXIT WHEN C_TRAN_VALUE%NOTFOUND;
        if ls_field_name='password' then
           ls_pass :=ls_old_value;
        elsif ls_field_name='memo' then
           ls_memo :=ls_old_value;
        end if;
     END LOOP;
     CLOSE C_TRAN_VALUE;
     ls_err_desc :='update ... v_tran_type=12 fail';
     Update dms_cust SET password=ls_pass,memo=ls_memo WHERE cust_id=ls_cust_id;
     Update dms_tran SET flag='V' WHERE dms_tran_id=v_tran_id;
  Elsif v_tran_type='14' or v_tran_type='15' Then  --修改状态
     OPEN C_TRAN_VALUE;
     LOOP
        FETCH C_TRAN_VALUE INTO ls_field_name,ls_old_value;
        EXIT WHEN C_TRAN_VALUE%NOTFOUND;
        if ls_field_name='status' then
           ls_status :=ls_old_value;
        elsif ls_field_name='memo' then
           ls_memo :=ls_old_value;
        end if;
     END LOOP;
     CLOSE C_TRAN_VALUE;
     ls_err_desc :='update ... v_tran_type=13 fail';
     Update dms_cust SET status=ls_status,memo=ls_memo WHERE cust_id=ls_cust_id;
     Update dms_tran SET flag='V' WHERE dms_tran_id=v_tran_id;
  Elsif v_tran_type='21' Then   --收费
   begin 
     select dms_receipt_id into ls_receipt_id from dms_tran where dms_tran_id=v_tran_id;
     select dms_debit_id into ls_debit_id from dms_debit_receipt_rel where dms_receipt_id=ls_receipt_id;
     SELECT inv_no Into ls_inv FROM dms_receipt_det WHERE dms_receipt_id=ls_receipt_id
     GROUP BY inv_no;
   exception when NO_DATA_FOUND then
     ls_inv :='';
   end;
     Update dms_receipt SET flag='V' Where dms_receipt_id=ls_receipt_id;
     Update dms_receipt_det SET inv_no=null,memo=ls_inv,inv_date=null,inv_opr=null
          where dms_receipt_id=ls_receipt_id;
     Update dms_debit_note SET settle_flag='N' Where dms_debit_id=ls_debit_id;
     Update dms_tran SET flag='V' WHERE dms_tran_id=v_tran_id;
    
  End if;
  COMMIT;
  v_err_code :=0;
  v_err_desc :='success';
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  v_err_code :=SQLCODE;
  v_err_desc :=ls_err_desc || SQLERRM;
END;
/
