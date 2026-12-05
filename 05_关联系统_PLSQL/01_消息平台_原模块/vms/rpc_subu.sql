-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    缴台费
*    SP_PAGING_SUB_FEE_UPDATE
*    Created by: Robert  98.09.06
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_paging_sub_fee_update (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);

ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);
ls_serviceplan	VARCHAR2(20);
ls_modelcode	VARCHAR2(20);
ls_currency	VARCHAR2(1);
ls_sysdate	VARCHAR2(14);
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
ln_payfee	NUMBER;
ln_amount	NUMBER;
ln_subno	NUMBER;
ln_licfee	NUMBER;
ln_disc		NUMBER;
ln_subprice	NUMBER;
ln_freemonth	NUMBER;
ln_balancefee	NUMBER;
ln_oldbalance	NUMBER;

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

	CURSOR c_stnid_pageno IS
		SELECT STN_ID, PAGE_NO FROM PAG_SER_DET WHERE CUST_ID = ls_custid;

BEGIN
	ls_type := SUBSTRB(ai_instring,1,2);
	IF ls_type <> '12'	THEN
		--系统错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;
/*	ai_outstring :=  SUBSTRB(ai_instring,1,150)||'99'||SUBSTRB(ai_instring,153,157);
	return;
*/
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring, 40, 20));
	IF ls_temp = '0'	THEN
		--用户号总台错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
		RETURN;
	ELSE
		SELECT INSTR(ls_temp,'.') into ln_temp FROM DUAL;
		ls_stnid := SUBSTRB(ls_temp,1,ln_temp - 1);
		ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_temp + 1, LENGTH(ls_temp) - ln_temp ));
	END IF;

	BEGIN
		SELECT CUST_ID into ls_custid FROM PAG_SER_DET 
		 WHERE STN_ID = ls_stnid AND PAGE_NO = ln_pageno;
	EXCEPTION
		WHEN OTHERS THEN
			--用户号传呼号错误；
			ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
			RETURN;		
	END;

	ls_temp := SUBSTRB(ai_instring, 73, 2);
	IF ls_temp = '21'	THEN
		ls_currency := 'H';
	ELSE
		ls_currency := 'R';
	END IF;

	ln_subno := TO_NUMBER(SUBSTRB(ai_instring, 9, 5));
	IF ln_subno < 12 AND ls_stnid = 'D'	THEN
		ai_outstring := SUBSTRB(ai_instring,1,150)||'29'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;
	ls_temp := SUBSTRB(ai_instring, 60, 11)||'.'||SUBSTRB(ai_instring,71,2);
	ln_payfee := TO_NUMBER(ls_temp,'99999999999.99');

	SP_PAGING_GET_SUB_FEE(ls_custid,ls_currency,ln_subno,ln_subprice,ln_disc,
		ln_freemonth,ln_amount,ln_licfee,ln_balancefee,ln_oldbalance,
		ls_startdate,ls_status,ls_serviceplan,v_resp);
	IF v_resp = 0	THEN
		IF ln_amount <> ln_payfee	THEN
			--金额不符;
			ai_outstring := SUBSTRB(ai_instring,1,150)||'24'||SUBSTRB(ai_instring,153,157);
			RETURN;
		END IF;

/* 促销招行缴台费客户，送台费n/6 or n/12 个月 */
		IF ls_stnid = 'D'	THEN
			ln_temp := floor(ln_subno/12);
		ELSE
			ln_temp := floor(ln_subno/6);
		END IF;
		ln_freemonth := NVL(ln_freemonth,0) + ln_temp;
/* END */

/*Update Due_date,Lic_date,Balance,status*/
		ls_debug := 'Select old_due_date error!!!';
		SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_old_duedate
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
		( ls_payid, ls_custid, 'L', sysdate, 'CMB',
		  '999', ls_currency, 'T', ln_amount);
		ls_debug := 'Insert pay_det_12 error!!!';
               --kevin+2000.01.16
                
                if ln_disc<1 then
                   ln_all_amount :=ln_subprice*ln_subno*ln_disc;
                   ln_disc :=ln_subprice*ln_subno*(1 - ln_disc);
                elsif ln_disc>1 then
                   ln_all_amount:=ln_subprice*ln_subno - ln_disc;
                elsif ln_disc=1 then
                   ln_all_amount :=ln_subprice*ln_subno;
                   ln_disc :=0;
                end if;
                --end
		INSERT INTO PAY_DET  
		( PAY_TRAN_ID, FEE_TYPE, ORIG_AMOUNT, PAY_DISC, AMOUNT, FREE_UNIT_QTY,   
	 	  MODEL_CODE, SERVICE_PLAN , START_DATE, END_DATE, INV_NO)  
		VALUES
		( ls_payid,'12',ln_subprice*ln_subno,ln_disc,
		  ln_all_amount,ln_freemonth,ls_modelcode,
		  ls_serviceplan,TO_DATE(ls_startdate,'YYYY.MM.DD'),
		  ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'),(ln_subno+ln_freemonth)),
		  null);
		IF ln_licfee > 0	THEN
			ls_debug := 'Insert pay_det_14 error!!!';
			INSERT INTO PAY_DET  
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
			VALUES ( ls_payid,'14',ln_licfee,0,ln_licfee,null);
		END IF;
		IF ln_balancefee > 0 THEN
			ls_debug := 'Insert pay_det_35 error!!!';
			INSERT INTO PAY_DET  
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
			VALUES
			( ls_payid,'35',ln_balancefee,0,ln_balancefee,null);
		END IF;
		IF ln_oldbalance > 0	THEN
			ls_debug := 'Insert pay_det_61 error!!!';
 			INSERT INTO PAY_DET
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)  
			 VALUES ( ls_payid,'61',-1*ln_oldbalance,
			0,-1*ln_oldbalance,null);
		END IF;
		ls_debug := 'Insert ser_tran error!!!';
		INSERT INTO SER_TRAN
		( SER_TRAN_ID,CUST_ID,SER_TYPE,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
		  OPR,TRAN_SITE,FLAG,PAY_TRAN_ID )  
		VALUES
		( ls_tranid,ls_custid,'P','31',sysdate,'招行电话缴台费','BMS',
		   'CMB','Y',ls_payid);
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
		SELECT PAGER_CLASS into ls_pagerclass FROM PAG_SER S, PAGER P, PAGER_MODEL M
		 WHERE CUST_ID = ls_custid AND S.SERIAL_NO = P.SERIAL_NO AND
		       M.MODEL_CODE = P.MODEL_CODE;
		IF ls_pagerclass = 'D'	THEN
			sp_post_page(ls_stnid,ln_pageno,'3388'||ls_duedate,'N','N','B','BMS',v_resp,v_rtxt);
		ELSE
			sp_post_page(ls_stnid,ln_pageno,'台费到期日'||ls_duedate,'N','N','B','BMS',v_resp,v_rtxt);
		END IF;

		ai_outstring := SUBSTRB(ai_instring,1,150)||'99'||SUBSTRB(ai_instring,153,157);
	ELSE
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
	END IF;
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	INSERT INTO DEBUG VALUES (SYSDATE, ls_debug);
	COMMIT;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
END;
/
@rpc_subf;
show errors;
