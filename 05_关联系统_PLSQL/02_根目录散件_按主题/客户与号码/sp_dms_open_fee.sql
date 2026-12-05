-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
 -- This procedure is generate all fee for dms_tmp_debit_note_det when cust open 
 --  name is sp_dms_open_fee
 --  create by kevin 98.8.6
 --  last modify at 98.8.6 

CREATE OR REPLACE PROCEDURE sp_dms_open_fee
(  v_cust_id     IN    VARCHAR2,
   v_fee_num     IN    NUMBER,
   v_debit_id    OUT   VARCHAR2,
   v_err_code    OUT   NUMBER,
   v_err_desc    OUT   VARCHAR2 )
IS
   ls_err_desc   VARCHAR2(100);
   ls_debit_id   VARCHAR2(10);
   ls_service_type  VARCHAR2(1);
   ld_open_fee   NUMBER(10,2);
   ld_mon_fee    NUMBER(10,2);

BEGIN
   ls_err_desc :='查找该可户用户类型A，B类出错!';
   Select service_type Into ls_service_type From dms_tmp_cust Where cust_id=v_cust_id;
   ls_err_desc :='select next dms_debit_id fail ';
   Select dms_debit_id_seq.NEXTVAL Into ls_debit_id From DUAL;
 
   /* OPEN FEE */   
   Select price into ld_open_fee From dms_fee_price Where fee_type='01';
   If ld_open_fee>0 Then
      ls_err_desc :='insert into dms_tmp_debit_note_det fee_type=01 fail!';
      INSERT INTO dms_tmp_debit_note_det(dms_debit_id,fee_type,unit_fee,unit,qty,
                                         fee,disc_fee,disc_man,memo)
         VALUES(ls_debit_id,'01',ld_open_fee,'户',1,ld_open_fee,0,null,null);
   End if;
   /* service months fee */
   Select price into ld_mon_fee From dms_month_price where fee_type='02' 
          and service_type=ls_service_type;
   If ld_mon_fee>0 Then
      ls_err_desc :='insert into dms_tmp_debit_note_det fee_type=02 fail!';
      INSERT INTO dms_tmp_debit_note_det(dms_debit_id,fee_type,unit_fee,unit,qty,
                                         fee,disc_fee,disc_man,memo)
         VALUES(ls_debit_id,'02',ld_mon_fee,'月',v_fee_num,v_fee_num*ld_mon_fee,0,null,null);
   End if;
   COMMIT;
   v_err_code :=0;
   v_debit_id :=ls_debit_id;
   v_err_desc :='success';
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_err_code :=SQLCODE;
   v_err_desc :=ls_err_desc|| SQLERRM;
END;
/