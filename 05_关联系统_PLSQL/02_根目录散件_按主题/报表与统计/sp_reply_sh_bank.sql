-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    商行缴费
*    输入参数: as_stn(台号+传呼号/手机号),ai_subno(交费月数),as_currency(币种),
*              as_confirm(查询/交费),as_type(P柯机/M手机),as_source(请求来源)
*    输出参数: ai_fee(应交款),ad_due_date(到期日),ai_respcode,as_resptext
*    Created by Windy 2000/02/29
**********************************************/
CREATE OR REPLACE PROCEDURE sp_reply_sh_bank(
    as_stn		IN	VARCHAR2,
    ai_subno		IN	NUMBER,
    as_currency		IN	VARCHAR2,
    as_confirm		IN	VARCHAR2,
    as_type		IN	VARCHAR2,
    as_source		IN	VARCHAR2,
    ai_fee		OUT	NUMBER,
    as_due_date		OUT	VARCHAR2,
    ai_respcode		OUT	NUMBER,
    as_resptext		OUT	VARCHAR2
) IS
ls_temp		varchar2(40);
ls_stnid	varchar2(4);
ln_pageno	number(7);
ln_position	number(2);

ls_custid	varchar2(15);
ln_subprice	NUMBER(7,2);
ln_disc		NUMBER(7,2);
ln_freemonth	NUMBER(3);
ln_amount	NUMBER(7,2);
ln_licfee	NUMBER(7,2);
ln_balancefee	NUMBER(7,2);
ln_oldbalance	NUMBER(7,2);
ls_startdate	VARCHAR2(10);
ls_status	VARCHAR2(1);
ls_serviceplan	VARCHAR2(5);
v_resp		NUMBER;
ln_promotion	NUMBER(3);	-- 促销送月数
ls_duedate	VARCHAR2(10);

ls_debug 	VARCHAR2(200);

ls_old_duedate	VARCHAR2(10);
ls_modelcode	VARCHAR2(20);
ls_bmscode	VARCHAR2(2);
ls_payid	VARCHAR2(12);
ls_tranid	VARCHAR2(12);
ln_all_amount	NUMBER(7,2);
ls_pagerclass	VARCHAR2(1);

ln_count	NUMBER(2);
ln_left		NUMBER(7,2);
ls_receipt	VARCHAR2(10);

CURSOR c_stnid_pageno IS
  SELECT STN_ID, PAGE_NO FROM PAG_SER_DET WHERE CUST_ID = ls_custid;
BEGIN
 If as_type='P' Then
  ls_temp := f_get_stn_id(as_stn);
  IF ls_temp = '0'	THEN
    --用户号总台错误；
    ai_respcode := -2001;
    as_resptext := '用户号总台错误'||ls_temp;
    RETURN;
  ELSE
    SELECT INSTR(ls_temp,'.') into ln_position FROM DUAL;
    ls_stnid := SUBSTRB(ls_temp,1,ln_position - 1);
    ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_position + 1, LENGTH(ls_temp) - ln_position ));
  END IF;
  
  ls_debug := 'Select cust_id...';
  SELECT cust_id INTO ls_custid FROM PAG_SER_DET 
    WHERE stn_id=ls_stnid AND page_no=ln_pageno;
  
  SP_PAGING_GET_SUB_FEE(ls_custid,as_currency,ai_subno,ln_subprice,ln_disc,
		ln_freemonth,ln_amount,ln_licfee,ln_balancefee,ln_oldbalance,
		ls_startdate,ls_status,ls_serviceplan,v_resp);
		
  IF v_resp = 0	THEN
    -- 促销招行缴台费客户，送台费n/6 or n/12 个月 
    IF ls_stnid = 'D'	THEN
	ln_promotion := floor(ai_subno/12);
    ELSE
	ln_promotion := floor(ai_subno/6);
    END IF;
    ln_freemonth := NVL(ln_freemonth,0) + ln_promotion;
    SELECT to_char(add_months(to_date(ls_startdate,'YYYY.MM.DD'),ai_subno + ln_freemonth),'yyyy.mm.dd')
      INTO ls_duedate FROM DUAL;
    IF ai_subno=0 THEN
      ai_fee := 0;
      as_due_date := ls_startdate;
      ai_respcode := 0;
      as_resptext := 'OK';
      RETURN;
    END IF;
    ls_debug := 'Check confirm...';
    IF as_confirm='W' Then
      -- Update Due_date,Lic_date,Balance,status
	ls_debug := 'Select old_due_date error!!!';
	SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_old_duedate
	  FROM GEN_SER WHERE CUST_ID = ls_custid;

	ls_debug := 'Update due_date error!!!'|| ls_custid || '*' || ls_startdate;
	UPDATE GEN_SER
	 SET DUE_DATE = to_date(ls_duedate,'yyyy.mm.dd')
	 WHERE CUST_ID = ls_custid;
/*	ls_debug := 'Select new_due_date error!!!';
	SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_new_duedate
	  FROM GEN_SER WHERE CUST_ID = ls_custid;*/

	IF ln_oldbalance > 0	THEN
 	  ls_debug := 'Update rmb_balance error!!!';
	  UPDATE PAG_SER SET RMB_BALANCE = RMB_BALANCE - ln_oldbalance
	    WHERE CUST_ID = ls_custid;
	END IF;
/*
        --kevin+ 
        IF ln_newblance>0 then
	  ls_debug := 'Update rmb_balance error!!!';
	  UPDATE PAG_SER SET RMB_BALANCE = RMB_BALANCE + ln_newbalance
	    WHERE CUST_ID = ls_custid;
        END IF;
*/
	IF ln_licfee > 0	THEN
	  ls_debug := 'Update lic_date error!!!';
	  UPDATE PAG_SER SET LIC_DATE = ADD_MONTHS(LIC_DATE, 12) 
	    WHERE CUST_ID = ls_custid;
	END IF;
	IF ls_status = 'L' THEN
	  ls_debug := 'Update pag_ser_det status error!!!';
	  UPDATE PAG_SER_DET SET STATUS = 'A' WHERE CUST_ID = ls_custid;
	  ls_debug := 'Update gen_ser status error!!!';
	  UPDATE GEN_SER SET STATUS = 'A' WHERE CUST_ID = ls_custid;	
	END IF;

        -- Insert Pay,pay_det,Ser_Tran,Ser_tran_value
	ls_debug := 'Select model_code error!!!';
	SELECT MODEL_CODE into ls_modelcode
	  FROM PAG_SER S, PAGER P
	 WHERE S.SERIAL_NO = P.SERIAL_NO AND CUST_ID = ls_custid;

	ls_debug := 'Select bms_code error!!!';
	SELECT PARM_VAL into ls_bmscode FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
	
	ls_debug := 'Select pay_id error!!!';
	SELECT TO_CHAR(PAY_TRAN_ID_SEQ.NEXTVAL) into ls_payid FROM DUAL;
	ls_payid := ls_bmscode || ls_payid;
	ls_debug := 'Select tran_id error!!!';
	SELECT TO_CHAR(SER_TRAN_ID_SEQ.NEXTVAL) into ls_tranid FROM DUAL;
	ls_tranid := ls_bmscode || ls_tranid;
	ls_debug := 'Insert pay error!!!';
	INSERT INTO PAY  
	 (PAY_TRAN_ID,CUST_ID,FLAG,TRAN_DATE,TRAN_SITE,OPR,CURRENCY,PAY_TYPE1,AMOUNT1)
	VALUES
	(ls_payid,ls_custid,'L',sysdate,as_source,'BMS',as_currency,'T',ln_amount);
	ls_debug := 'Insert pay_det_12 error!!!';
        --kevin+2000.01.16
                
        if ln_disc<1 then
           ln_all_amount :=ln_subprice*ai_subno*ln_disc;
           ln_disc :=ln_subprice*ai_subno*(1 - ln_disc);
        elsif ln_disc>1 then
           ln_all_amount:=ln_subprice*ai_subno - ln_disc;
        elsif ln_disc=1 then
           ln_all_amount :=ln_subprice*ai_subno;
           ln_disc :=0;
        end if;
        --end
	INSERT INTO PAY_DET  
	 (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,FREE_UNIT_QTY,
	 	  MODEL_CODE, SERVICE_PLAN , START_DATE, END_DATE, INV_NO)  
        VALUES
	 (ls_payid,'12',ln_subprice*ai_subno,ln_disc,ln_all_amount,ln_freemonth,
	 ls_modelcode,ls_serviceplan,TO_DATE(ls_startdate,'YYYY.MM.DD'),
	 to_date(ls_duedate,'YYYY.MM.DD'),null);
	IF ln_licfee > 0	THEN
	  ls_debug := 'Insert pay_det_14 error!!!';
	  INSERT INTO PAY_DET  
	   (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
	  VALUES ( ls_payid,'14',ln_licfee,0,ln_licfee,null);
	END IF;
	IF ln_balancefee > 0 THEN
	  ls_debug := 'Insert pay_det_35 error!!!';
	  INSERT INTO PAY_DET  
	   (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
	  VALUES
	   (ls_payid,'35',ln_balancefee,0,ln_balancefee,null);
	END IF;
	IF ln_oldbalance > 0	THEN
	  ls_debug := 'Insert pay_det_61 error!!!';
 	  INSERT INTO PAY_DET
	   (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
	  VALUES (ls_payid,'61',-1*ln_oldbalance,0,-1*ln_oldbalance,null);
	END IF;
	ls_debug := 'Insert ser_tran error!!!';
	INSERT INTO SER_TRAN
	  (SER_TRAN_ID,CUST_ID,SER_TYPE,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
		  OPR,TRAN_SITE,FLAG,PAY_TRAN_ID )  
	VALUES
	  (ls_tranid,ls_custid,'P','31',sysdate,'缴台费','BMS',
	   as_source,'Y',ls_payid);
	ls_debug := 'Insert ser_tran_value error!!!';
	INSERT INTO SER_TRAN_VALUE
	 (SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )  
 	VALUES (ls_tranid,'GEN_SER','DUE_DATE',ls_old_duedate,ls_duedate);
	IF ls_status = 'L'	THEN
	  INSERT INTO SER_TRAN_VALUE
	   (SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )  
	  VALUES ( ls_tranid,'PAG_SER_DET','STATUS','L','A');
	END IF;
	COMMIT;
	
	IF ls_status = 'L' THEN
	  OPEN c_stnid_pageno;
	  LOOP
	    FETCH c_stnid_pageno into ls_stnid, ln_pageno;
	    EXIT WHEN c_stnid_pageno%NOTFOUND;
	    sp_post_modify(ls_stnid,ln_pageno,'S','A','NOWAIT',v_resp,ls_debug);
	    IF v_resp <> 0	THEN
	      UPDATE SER_TRAN SET FLAG = 'E' WHERE SER_TRAN_ID = ls_tranid;
	    END IF;
	  END LOOP;
	  CLOSE c_stnid_pageno;
	END IF;
	COMMIT;

	ls_debug := 'Select pager_class error!!!';
	SELECT PAGER_CLASS into ls_pagerclass FROM PAG_SER S, PAGER P, PAGER_MODEL M
	 WHERE CUST_ID = ls_custid AND S.SERIAL_NO = P.SERIAL_NO AND
	       M.MODEL_CODE = P.MODEL_CODE;
/*	IF ls_pagerclass = 'D'	THEN
	   sp_post_page(ls_stnid,ln_pageno,'3388 '||ls_duedate,
	                'N','N','B','BMS',v_resp,ls_debug);
	ELSE
	   sp_post_page(ls_stnid,ln_pageno,'台费到期日'||ls_duedate,
	                'N','N','B','BMS',v_resp,ls_debug);
	END IF;
*/
      ai_respcode := 0;
      as_resptext := 'OK';
    ELSE
      ai_fee := ln_amount;
      as_due_date := ls_duedate;
      ai_respcode := 0;
      as_resptext := 'OK';
    END IF;
  Else
    ai_respcode := -1;
    as_resptext := 'Error when call sp_paging_get_sub_fee.';
  END IF;
 ElsIf as_type='M' Then
   SELECT cust_id,NVL(unuse_amount,0) INTO ls_custid,ln_left FROM gsm_cust
    WHERE gsm_no = as_stn ;
      
   SELECT sum(nvl(amount,0)) INTO ln_amount FROM debit_note
     WHERE cust_id = ls_custid and settle_flag = 'N';
   IF as_confirm='W' Then
     If ln_amount <=0 Then 
        Return;
     END IF;
     
     select gsm_receipt_no_seq.nextval into ls_receipt from dual;
     INSERT INTO tmp_receipt (receipt_no,cust_id,pay_type,amount,flag,tran_site,opr)
     VALUES (ls_receipt,ls_custid,'C',ln_amount - ln_left,'C',as_source,'BMS');
     sp_gsm_receipt (ls_custid,ai_respcode,as_resptext);
     Rollback;
   Else
     ai_fee := ln_amount;
     ai_respcode := 0;
     as_resptext := 'OK';
   END IF;   
 End If;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    ai_respcode := -1;
    as_resptext := ls_debug || SQLERRM;
  WHEN OTHERS THEN
    ROLLBACK;
    ai_respcode := -1;
    as_resptext := ls_debug || ':' || SQLERRM;
END;
/
SHOW ERRORS;
