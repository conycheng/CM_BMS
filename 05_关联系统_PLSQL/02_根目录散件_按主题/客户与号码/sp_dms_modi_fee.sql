-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
 -- This procedure is generate all fee for dms_tmp_debit_note_det when cust info modify 
 --  name is sp_dms_modi_fee
 --  create by kevin 98.8.11
 --  last modify at 98.8.11 

CREATE OR REPLACE PROCEDURE sp_dms_modi_fee
(  v_tran_type   IN    VARCHAR2,
   v_debit_id    OUT   VARCHAR2,
   v_err_code    OUT   NUMBER,
   v_err_desc    OUT   VARCHAR2 )
IS
   ls_err_desc   VARCHAR2(100);
   ls_debit_id   VARCHAR2(10);
   ld_modi_fee   NUMBER(10,2);

BEGIN
 begin
   ls_err_desc :='查找该该修改费用出错!';
   Select NVL(price,0) Into ld_modi_fee From dms_fee_price
   Where fee_type=v_tran_type;
   if ld_modi_fee >0 then
      ls_err_desc :='select next dms_debit_id fail ';
      Select dms_debit_id_seq.NEXTVAL Into ls_debit_id From DUAL;

      ls_err_desc :='insert into dms_tmp_debit_note_det fee_type=01 fail!';
      INSERT INTO dms_tmp_debit_note_det(dms_debit_id,fee_type,unit_fee,unit,qty,
                                         fee,disc_fee,disc_man,memo)
         VALUES(ls_debit_id,v_tran_type,ld_modi_fee,'次',1,ld_modi_fee,0,null,null);
   
      COMMIT;
      v_err_code :=0;
      v_debit_id :=ls_debit_id;
      v_err_desc :='success';
   end if;
exception when NO_DATA_FOUND then
   v_err_code :=0;
   v_debit_id :='00';
   v_err_desc :='ok';
 end;
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_err_code :=SQLCODE;
   v_err_desc :=ls_err_desc|| SQLERRM;
END;
/