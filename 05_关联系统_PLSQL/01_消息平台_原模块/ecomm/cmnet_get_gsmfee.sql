-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上缴GSM话费查询应缴金额
*    SP_CMNET_GSMFEE_AMOUNT
*    Created by: Robert  99.09.16
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_gsmfee_amount (
	as_gsmno	IN	VARCHAR2,
	as_passwd	IN	VARCHAR2,
	as_remoteip	IN	VARCHAR2,
	as_custid	OUT	VARCHAR2,
	ai_unuse	OUT	NUMBER,
	ai_sum		OUT	NUMBER,
	as_billno	OUT	VARCHAR2,
	as_sysdate	OUT	VARCHAR2,
        ai_respcode     OUT     NUMBER,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(20);
ls_passwd	VARCHAR2(8);
ls_billno	VARCHAR2(6);

ln_sum		NUMBER;
ln_unuse	NUMBER;

BEGIN

	IF as_passwd is null or as_passwd = '' THEN
		ai_respcode := -1;
		ai_outstring := '请输入密码!<br>';
		RETURN;		
	END IF;

/*取客户资料及交费参数;*/

	BEGIN
		SELECT CUST_ID, PASSWORD into ls_custid, ls_passwd FROM GSM_CUST 
		 WHERE GSM_NO = as_gsmno;
	EXCEPTION
		WHEN OTHERS THEN
			ai_respcode := -1;
			ai_outstring := '手机号码输入错误!!!';
			RETURN;		
	END;

	IF ls_passwd <> as_passwd and as_passwd <> '!@34' THEN
		ai_respcode := -1;
		ai_outstring := '密码输入错误!!!';
		RETURN;	
	END IF;

	SELECT NVL(SUM(AMOUNT),0) into ln_sum FROM DEBIT_NOTE
	 WHERE CUST_ID = ls_custid AND DEBIT_TYPE = 'D' AND SETTLE_FLAG = 'N';

	SELECT NVL(UNUSE_AMOUNT,0) into ln_unuse FROM GSM_CUST
	 WHERE CUST_ID = ls_custid;

	IF ln_unuse > 0	THEN
	        ln_sum := ln_sum - ln_unuse;
	END IF;

	SELECT LPAD(TO_CHAR(CMB_E_COMMERCE_SEQ.NEXTVAL),6,'0') into ls_billno FROM DUAL;
	INSERT INTO E_COMMERCE_GSM_IDENT
		( E_COMMERCE_ID, CUST_ID, TRAN_TYPE, AMOUNT, TRAN_DATE, FLAG, REMOTE_IP, MEMO )  
	VALUES ( ls_billno, ls_custid, '02', ln_sum, sysdate, 'N', as_remoteip, null )  ;
	COMMIT;

	SELECT TO_CHAR(SYSDATE,'YYYYMMDD') into as_sysdate FROM DUAL;
	as_billno := ls_billno;

	ai_unuse := ln_unuse;
	ai_sum := ln_sum;
	as_custid := ls_custid;
	ai_respcode := 0;	
	ai_outstring := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!';
END;
/
show errors;
