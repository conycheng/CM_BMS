-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--this procedure is use for dms open cust
--create by kevin 98.8.10
--last modify by kevin 98.9.12

CREATE OR REPLACE PROCEDURE sp_dms_open
( v_cust_id    IN   VARCHAR2,
  v_debit_id   IN   VARCHAR2,
  v_err_code   OUT  NUMBER,
  v_err_desc   OUT  VARCHAR2 )
IS
  ls_err_desc    VARCHAR2(100);
  ld_amount      NUMBER(10,2);
  ls_opr         VARCHAR2(3);
  ls_tran_site   VARCHAR2(4);
  ls_tran_id     VARCHAR2(10);
  ls_zh1         VARCHAR2(16);
  ls_zh2         VARCHAR2(16);
  ls_zh3         VARCHAR2(16);
  ln_num         NUMBER;   --add 98.9.12

BEGIN
  ls_err_desc :='Select sum(fee) from dms_tmp_debit_note_det fail!';
  Select NVL(Sum(fee),0) Into ld_amount From dms_tmp_debit_note_det
  Where dms_debit_id=v_debit_id;

  ls_err_desc :='Select opr,tran_site Into ls_opr,ls_tran_site From dms_tmp_cust fail!';
  Select opr,tran_site,sub_month Into ls_opr,ls_tran_site,ln_num From dms_tmp_cust
  Where cust_id=v_cust_id;

  ls_err_desc :='insert into dms_debit_note fail!';
  INSERT INTO dms_debit_note (dms_debit_id,cust_id,debit_type,debit_date,settle_flag,amount,
                              opr,tran_site,tran_date)
   VALUES(v_debit_id,v_cust_id,'D',sysdate,'N',ld_amount,ls_opr,ls_tran_site,sysdate);

  ls_err_desc :='insert into dms_debit_note_det fail!';
  INSERT INTO dms_debit_note_det
    (select * from dms_tmp_debit_note_det where dms_debit_id=v_debit_id);

  Select account1,account2,account3 Into ls_zh1,ls_zh2,ls_zh3 From dms_tmp_cust
  Where cust_id=v_cust_id;

  INSERT INTO dms_tmp_account values(v_cust_id,ls_zh1,ls_zh2,ls_zh3);

  ls_err_desc :='insert into dms_cust fail!';
  INSERT INTO dms_cust(cust_id,user_name,user_ename,user_account,password,status,
                       cust_type,service_type,debit_type,cert_no,cert_add,tel_no,fax_no,
                       career,unit_class,contact,address,zipcode,bank,bank_add,
                       bank_account,bank_name,dial_type,net_machine,buy_modem,
                       buy_software,online_help,modern_type,modern_site,
                       hight_speed,is_flag,tran_site,opr,open_date,
                       join_date)
   (Select cust_id,user_name,user_ename,account1,password,status,
                       cust_type,service_type,debit_type,cert_no,cert_add,tel_no,fax_no,
                       career,unit_class,contact,address,zipcode,bank,bank_add,
                       bank_account,bank_name,dial_type,net_machine,buy_modem,
                       buy_software,online_help,modern_type,modern_site,
                       hight_speed,is_flag,tran_site,opr,open_date,
                       join_date 
         From dms_tmp_cust Where cust_id=v_cust_id);

  UPDATE dms_cust SET due_date=ADD_MONTHS(sysdate,ln_num) WHERE cust_id=v_cust_id;
  Select dms_tran_id_seq.NEXTVAL Into ls_tran_id From dual;
  ls_err_desc :='insert into dms_tran fail!';
  INSERT INTO dms_tran(dms_tran_id,cust_id,tran_type,flag,descript,tran_site,
                       opr,tran_date,dms_debit_id)
         VALUES(ls_tran_id,v_cust_id,'01','C','开户',ls_tran_site,ls_opr,
                sysdate,v_debit_id);
  COMMIT;
  v_err_code :=0;
  v_err_desc :='成功!';
EXCEPTION
  WHEN OTHERS THEN
  ROLLBACK;
  v_err_code :=SQLCODE;
  v_err_desc :=ls_err_desc || SQLERRM;  
END;
/