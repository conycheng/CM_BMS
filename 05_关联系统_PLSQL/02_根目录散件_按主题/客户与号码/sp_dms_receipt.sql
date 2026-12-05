-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--该过程为SLT交费存盘处理
--name sp_dms_receipt
--create by kevin 98.8.17
--modify by kevin 98.8.17

CREATE OR REPLACE PROCEDURE sp_dms_receipt
( v_debit_id     IN  VARCHAR2,
  v_receipt_id   IN  VARCHAR2,
  v_flag         IN  VARCHAR2,
  v_num          IN  NUMBER,
  v_err_code     OUT NUMBER,
  v_err_desc     OUT VARCHAR2
)IS
  ls_err_desc   VARCHAR2(100);
  ls_cust_id    VARCHAR2(12);
  ld_fee        NUMBER(12,2);
  ld_unit_fee   NUMBER(12,2);
  ls_fee_type   VARCHAR2(2);
  ls_unit       VARCHAR2(10);
  li_qty        NUMBER(3);
  ld_all_fee    NUMBER(12,2);
  ld_disc_fee   NUMBER(12,2);
  ls_tran_site  VARCHAR2(4);
  ls_opr        VARCHAR2(4);
  ls_tran_id    VARCHAR2(10);
  ld_due_date   DATE;

  CURSOR C_DET IS
    SELECT fee_type,unit_fee,unit,qty,fee,disc_fee FROM dms_tmp_debit_note_det
      WHERE dms_debit_id=v_debit_id;
BEGIN
    
    Select cust_id,amount,tran_site,opr Into ls_cust_id,ld_all_fee,ls_tran_site,ls_opr 
      from dms_tmp_receipt
       where dms_receipt_id=v_receipt_id;
    SELECT dms_tran_id_seq.NEXTVAL into ls_tran_id FROM DUAL;
    begin
      Select due_date Into ld_due_date From dms_cust Where cust_id=ls_cust_id;
        select ADD_MONTHS(ld_due_date,v_num) Into ld_due_date from dual;
    exception when OTHERS then
      select ADD_MONTHS(SYSDATE,v_num) Into ld_due_date from dual;
    end;

    INSERT INTO dms_receipt (select * from dms_tmp_receipt where dms_receipt_id=v_receipt_id);
    Open c_det;
    LOOP
      FETCH C_DET INTO ls_fee_type,ld_unit_fee,ls_unit,li_qty,ld_fee,ld_disc_fee;
      EXIT WHEN C_DET%NOTFOUND;
      INSERT INTO dms_receipt_det(dms_receipt_id,fee_type,unit_fee,unit,qty,fee,disc_fee)
        VALUES(v_receipt_id,ls_fee_type,ld_unit_fee,ls_unit,li_qty,ld_fee,ld_disc_fee);
    END LOOP;
    CLOSE C_DET;
    if v_flag='P'  then  --debit_note已经有数据
       Update dms_debit_note SET settle_flag='Y',settle_date=sysdate WHERE 
          dms_debit_id=v_debit_id;

    elsif v_flag='N' then       --新交服务费
       INSERT INTO dms_debit_note(dms_debit_id,cust_id,debit_type,debit_date,settle_flag,settle_date,
               amount,opr,tran_site,tran_date)
       VALUES(v_debit_id,ls_cust_id,'D',sysdate,'Y',sysdate,ld_all_fee,ls_opr,ls_tran_site,sysdate);
       INSERT INTO dms_debit_note_det (select * from dms_tmp_debit_note_det where dms_debit_id=v_debit_id);
       Update dms_cust Set due_date=ld_due_date Where cust_id=ls_cust_id;
    end if;
    INSERT INTO dms_tran(dms_tran_id,cust_id,tran_type,flag,descript,tran_site,opr,
           tran_date,dms_debit_id,dms_receipt_id)
    VALUES(ls_tran_id,ls_cust_id,'21','C','收费',ls_tran_site,ls_opr,
             sysdate,v_debit_id,v_receipt_id);
    INSERT INTO dms_debit_receipt_rel values(v_debit_id,v_receipt_id);
    COMMIT;
    v_err_code :=0;
    v_err_desc :='success';
EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    v_err_code :=SQLCODE;
    v_err_desc :=ls_err_desc || SQLERRM;
END;
/