-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上缴台费
*    SP_CMNET_UPDATE_SUBFEE
*    Created by: Robert  99.09.28
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_update_subfee (
	as_billno	IN	VARCHAR2,
	as_amount	IN	VARCHAR2,
	as_sysdate	IN	VARCHAR2,
	as_transite	IN	VARCHAR2,
	ai_respcode	OUT	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);
ls_serviceplan	VARCHAR2(20);
ls_modelcode	VARCHAR2(20);
ls_startdate	VARCHAR2(10);
ls_old_duedate	VARCHAR2(10);
ls_new_duedate	VARCHAR2(10);
ls_status	VARCHAR2(1);
ls_payid	VARCHAR2(12);
ls_tranid	VARCHAR2(12);
ls_bmscode	VARCHAR2(2);
ls_pagerclass	VARCHAR2(1);
ls_duedate	VARCHAR2(20);
ls_debug	VARCHAR2(100);

ln_pageno	NUMBER;
ln_temp		NUMBER;
ln_amount	NUMBER;
ln_subno	NUMBER;
ln_licfee	NUMBER;
ln_disc		NUMBER;
ln_subfee	NUMBER;
ln_freemonth	NUMBER;
ln_balancefee	NUMBER;
ln_oldbalance	NUMBER;

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

	CURSOR c_net_subfee IS
		SELECT CUST_ID, AMOUNT, SUB_MONTH, FREE_MONTH, SERVICE_PLAN, 
			TO_CHAR(START_DATE,'YYYY.MM.DD'), LIC_AMOUNT, BALANCEFEE, OLD_BAALNCE, NVL(SUB_DISC,0)
		FROM E_COMMERCE_PAGER_IDENT 
		WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '31' ) AND ( FLAG = 'N' ) AND 
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );

        CURSOR c_stnid_pageno IS
                SELECT STN_ID, PAGE_NO FROM PAG_SER_DET WHERE CUST_ID = ls_custid;

BEGIN

	ls_debug := 'PARM error!!!';
	OPEN c_net_subfee;
	FETCH c_net_subfee into ls_custid, ln_amount, ln_subno, ln_freemonth, ls_serviceplan, 
				ls_startdate, ln_licfee, ln_balancefee, ln_oldbalance, ln_disc;
	IF c_net_subfee%NOTFOUND THEN
		ai_respcode := -1;	
		ai_outstring := '非法输入参数1!!!';
		RETURN;
	END IF;
	CLOSE c_net_subfee;

	UPDATE E_COMMERCE_PAGER_IDENT SET FLAG = 'Y'
	WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '31' ) AND ( FLAG = 'N' ) AND
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );
	COMMIT;

	IF ln_amount <> TO_NUMBER(as_amount)	THEN
		ai_respcode := -1;	
		ai_outstring := '非法输入参数2!!!';
		RETURN;
	END IF;
	
/*Update Due_date,Lic_date,Balance,status*/
	ls_debug := 'Select old_due_date error!!!';
	SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD'), STATUS INTO ls_old_duedate, ls_status
	  FROM GEN_SER WHERE CUST_ID = ls_custid;

	ls_debug := 'Update due_date error!!!'|| ls_custid || '*' || ls_startdate;
	UPDATE GEN_SER
	 SET DUE_DATE = ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'),ln_subno + ln_freemonth)
	 WHERE CUST_ID = ls_custid;

	ls_debug := 'Select new_due_date error!!!';
	SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_new_duedate
	  FROM GEN_SER WHERE CUST_ID = ls_custid;

	IF ln_oldbalance > 0	THEN
		ls_debug := 'Update rmb_balance error!!!';
		UPDATE PAG_SER SET RMB_BALANCE = RMB_BALANCE - ln_oldbalance
		 WHERE CUST_ID = ls_custid;
	END IF;
	IF ln_licfee > 0	THEN
		ls_debug := 'Update lic_date error!!!';
		UPDATE PAG_SER SET LIC_DATE = ADD_MONTHS(LIC_DATE, 12) WHERE CUST_ID = ls_custid;
	END IF;
	IF ls_status = 'L' THEN
		ls_debug := 'Update pag_ser_det status error!!!';
		UPDATE PAG_SER_DET SET STATUS = 'A' WHERE CUST_ID = ls_custid;
		ls_debug := 'Update gen_ser status error!!!';
		UPDATE GEN_SER SET STATUS = 'A' WHERE CUST_ID = ls_custid;	
	 END IF;

/*Insert Pay,pay_det,Ser_Tran,Ser_tran_value*/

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
    	( PAY_TRAN_ID, CUST_ID, FLAG, TRAN_DATE, TRAN_SITE,
	  OPR, CURRENCY , PAY_TYPE1 , AMOUNT1 )  
	VALUES
	( ls_payid, ls_custid, 'L', sysdate, as_transite,
	  '999', 'R', 'N', ln_amount);
	ln_subfee := ln_amount - ln_licfee - ln_balancefee + ln_oldbalance;
	ls_debug := 'Insert pay_det_12 error!!!';
	INSERT INTO PAY_DET  
	( PAY_TRAN_ID, FEE_TYPE, ORIG_AMOUNT, PAY_DISC, AMOUNT, FREE_UNIT_QTY,   
 	  MODEL_CODE, SERVICE_PLAN , START_DATE, END_DATE, INV_NO)  
	VALUES
	--( ls_payid, '12', ROUND(ln_subfee/ln_disc), ln_disc, 
	  ( ls_payid, '12', ln_subfee+ln_disc, ln_disc,
	  ln_subfee, ln_freemonth, ls_modelcode,
	  ls_serviceplan, TO_DATE(ls_startdate,'YYYY.MM.DD'),
	  ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'), (ln_subno+ln_freemonth)),
	  null);
	IF ln_licfee > 0	THEN
		ls_debug := 'Insert pay_det_14 error!!!';
		INSERT INTO PAY_DET  
		( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
		VALUES ( ls_payid,'14',ln_licfee,1,ln_licfee,null);
	END IF;
	IF ln_balancefee > 0 THEN
		ls_debug := 'Insert pay_det_35 error!!!';
		INSERT INTO PAY_DET  
		( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
		VALUES
		( ls_payid,'35',ln_balancefee,1,ln_balancefee,null);
	END IF;
	IF ln_oldbalance > 0	THEN
		ls_debug := 'Insert pay_det_61 error!!!';
		INSERT INTO PAY_DET
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
		 VALUES ( ls_payid,'61',-1*ln_oldbalance,
			1,-1*ln_oldbalance,null);
	END IF;
	ls_debug := 'Insert ser_tran error!!!';
	INSERT INTO SER_TRAN
		( SER_TRAN_ID,CUST_ID,SER_TYPE,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
		  OPR,TRAN_SITE,FLAG,PAY_TRAN_ID )  
	VALUES
		( ls_tranid,ls_custid,'P','31',sysdate,'网上缴台费','BMS',
		  as_transite ,'Y',ls_payid);

	ls_debug := 'Insert ser_tran_value error!!!';
	INSERT INTO SER_TRAN_VALUE
		( SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )  
 		VALUES ( ls_tranid,'GEN_SER','DUE_DATE',ls_old_duedate,ls_new_duedate);
	IF ls_status = 'L'	THEN
		INSERT INTO SER_TRAN_VALUE
		( SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )  
		VALUES ( ls_tranid,'PAG_SER_DET','STATUS','L','A');
	END IF;
	COMMIT;
	
	IF ls_status = 'L' THEN
		OPEN c_stnid_pageno;
		LOOP
			FETCH c_stnid_pageno into ls_stnid, ln_pageno;
			EXIT WHEN c_stnid_pageno%NOTFOUND;
		        sp_post_modify(ls_stnid,ln_pageno,'S','A','NOWAIT',v_resp,v_rtxt);
			IF v_resp <> 0	THEN
				UPDATE SER_TRAN SET FLAG = 'E' WHERE SER_TRAN_ID = ls_tranid;
			END IF;
		END LOOP;
		CLOSE c_stnid_pageno;
	END IF;
	COMMIT;

	ls_debug := 'Select duedate post error!!!';
	SELECT TO_CHAR(DUE_DATE,'YYYY MM DD') into ls_duedate FROM GEN_SER WHERE CUST_ID = ls_custid;
	ls_debug := 'Select pager_class error!!!';
	OPEN c_stnid_pageno;
	FETCH c_stnid_pageno into ls_stnid, ln_pageno;
	CLOSE c_stnid_pageno;
	SELECT PAGER_CLASS into ls_pagerclass FROM PAG_SER S, PAGER P, PAGER_MODEL M
	 WHERE CUST_ID = ls_custid AND S.SERIAL_NO = P.SERIAL_NO AND
	       M.MODEL_CODE = P.MODEL_CODE;
	IF ls_pagerclass = 'D'	THEN
		sp_post_page(ls_stnid,ln_pageno,'3388'||ls_duedate,'N','N','B','NOWAIT',v_resp,v_rtxt);
	ELSE
		sp_post_page(ls_stnid,ln_pageno,'台费到期日'||ls_duedate,'N','N','B','NOWAIT',v_resp,v_rtxt);
	END IF;

	ai_respcode := 0;	
	ai_outstring := '缴费成功!!!';
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!'||ls_debug;
END;
/
show errors;
