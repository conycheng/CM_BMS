-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--modify dms cust information
--name sp_dms_modify
--create by kevin 98.8.11
--modify by kevin 98.9.10 set flag='E' when insert dms_tran

CREATE OR REPLACE PROCEDURE sp_dms_modify
( v_cust_id    IN  VARCHAR2,
  v_debit_id   IN  VARCHAR2,
  v_tran_type  IN  VARCHAR2,
  v_err_code   OUT NUMBER,
  v_err_desc   OUT VARCHAR2
)
IS 
  ls_err_desc   VARCHAR2(100);
  ls_pass       VARCHAR2(10);
  ls_status     VARCHAR2(1);
  ls_debit_type VARCHAR2(1);
  ls_memo       VARCHAR2(70);
  ls_tel_no     VARCHAR2(20);
  ls_address    VARCHAR2(60);
  ls_bank       VARCHAR2(3);
  ls_bank_add   VARCHAR2(30);
  ls_bank_account VARCHAR2(25);
  ls_bank_name  VARCHAR2(30);
  ls_pass_old       VARCHAR2(10);
  ls_status_old     VARCHAR2(1);
  ls_debit_type_old VARCHAR2(1);
  ls_tel_no_old     VARCHAR2(20);
  ls_address_old    VARCHAR2(60);
  ls_bank_old       VARCHAR2(3);
  ls_bank_add_old   VARCHAR2(30);
  ls_bank_account_old VARCHAR2(25);
  ls_bank_name_old  VARCHAR2(30);
  ls_memo_old       VARCHAR2(70);
  ls_tran_id     VARCHAR2(10);
  ls_tran_site   VARCHAR2(4);
  ls_opr         VARCHAR2(3);
  ld_fee         NUMBER(10,2);
  ls_desc        VARCHAR2(20);

BEGIN
  Select descript Into ls_desc From dms_tran_type Where dms_tran_type=v_tran_type;
  SELECT dms_tran_id_seq.NEXTVAL Into ls_tran_id From dual;

  If v_tran_type='11' Then  --modify cust other info
     Select debit_type,tel_no,address,bank,bank_add,bank_account,bank_name,memo
     Into ls_debit_type_old,ls_tel_no_old,ls_address_old,ls_bank_old,
          ls_bank_add_old,ls_bank_account_old,ls_bank_name_old,ls_memo
     From dms_tmp_cust WHERE cust_id=v_cust_id;

     Select debit_type,tel_no,address,bank,bank_add,bank_account,bank_name,tran_site,opr,memo
     Into ls_debit_type,ls_tel_no,ls_address,ls_bank,
          ls_bank_add,ls_bank_account,ls_bank_name,ls_tran_site,ls_opr,ls_memo
     From dms_cust WHERE cust_id=v_cust_id;

     ls_err_desc :='insert into dms_tran  tran_type=11 fail!';     
     INSERT INTO dms_tran values(ls_tran_id,v_cust_id,v_tran_type,'C',
              ls_desc,ls_tran_site,ls_opr,sysdate,v_debit_id,null);

     ls_err_desc :='insert into dms_tran_values  tran_type=11 fail!';     
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','debit_type',ls_debit_type_old,ls_debit_type);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','tel_no',ls_tel_no_old,ls_tel_no);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','address',ls_address_old,ls_address);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','bank',ls_bank_old,ls_bank);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','bank_add',ls_bank_add_old,ls_bank_add);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','bank_account',ls_bank_account_old,ls_bank_account);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','bank_name',ls_bank_name_old,ls_bank_name);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','memo',ls_memo_old,ls_memo);

  Elsif v_tran_type='12' Then   -- modify password
     ls_err_desc :='select old password error';
     Select password,memo Into ls_pass_old,ls_memo_old From dms_tmp_cust
       Where cust_id=v_cust_id;
     ls_err_desc :='select new password error';
     Select password,memo,tran_site,opr Into ls_pass,ls_memo,ls_tran_site,ls_opr
        From dms_cust  Where cust_id=v_cust_id;
     
     ls_err_desc :='insert into dms_tran  tran_type=12 fail!';     
     INSERT INTO dms_tran values(ls_tran_id,v_cust_id,v_tran_type,'C',
              ls_desc,ls_tran_site,ls_opr,sysdate,v_debit_id,null);
commit;
     ls_err_desc :='insert into dms_tran_values  tran_type=12 fail!';     
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','password',ls_pass_old,ls_pass);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','memo',ls_memo_old,ls_memo);

  Elsif v_tran_type='14' or v_tran_type='15' Then  --MODIFY CUST STATUS

     Select status,memo Into ls_status_old,ls_memo_old From dms_tmp_cust
       Where cust_id=v_cust_id;
     Select status,memo,tran_site,opr Into ls_status,ls_memo,ls_tran_site,ls_opr
        From dms_cust  Where cust_id=v_cust_id;
     
     ls_err_desc :='insert into dms_tran  tran_type=14 15 fail!';     
     INSERT INTO dms_tran values(ls_tran_id,v_cust_id,v_tran_type,'C',
              ls_desc,ls_tran_site,ls_opr,sysdate,v_debit_id,null);

     ls_err_desc :='insert into dms_tran_values  tran_type=14 15 fail!';     
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','status',ls_status_old,ls_status);
     INSERT INTO dms_tran_value values (ls_tran_id,'dms_cust','memo',ls_memo_old,ls_memo);
  End if;
  if Length(v_debit_id)=10 Then
     Select fee Into ld_fee From dms_tmp_debit_note_det Where dms_debit_id=v_debit_id;
     
     ls_err_desc :='insert into dms_debit_note fail!';
     Insert into dms_debit_note (dms_debit_id,cust_id,debit_type,debit_date,settle_flag,amount,
                                    opr,tran_site,tran_date)
           Values(v_debit_id,v_cust_id,'D',sysdate,'N',ld_fee,ls_opr,ls_tran_site,sysdate);

     ls_err_desc :='insert into dms_debit_note_det fail!';
     Insert into dms_debit_note_det
             (select * from dms_tmp_debit_note_det where dms_debit_id=v_debit_id);
  end if;
  COMMIT;
  v_err_code :=0;
  v_err_desc :='success';
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  v_err_code :=SQLCODE;
  v_err_desc :=ls_err_desc || SQLERRM;
END;
/