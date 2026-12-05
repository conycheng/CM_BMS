-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上购机
*    SP_CMNET_SALES_PAGER
*    Created by: Robert  99.09.27
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_sales_pager (
	as_stnid	IN	VARCHAR2,
	as_pageno	IN	VARCHAR2,
	as_netplan	IN	VARCHAR2,
	as_pagmodel	IN	VARCHAR2,
	as_amount	IN	VARCHAR2,
	as_months	IN	VARCHAR2,
	as_name		IN	VARCHAR2,
	as_certno	IN	VARCHAR2,
	as_telno	IN	VARCHAR2,
	as_addr		IN	VARCHAR2,
	as_memo		IN	VARCHAR2,
	as_remoteip	IN	VARCHAR2,
	as_billno	OUT	VARCHAR2,	--流水号
	as_sysdate	OUT	VARCHAR2,	--日期
        ai_respcode     OUT     NUMBER,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_billno	VARCHAR2(6);
ls_status	VARCHAR2(3);
ls_stnid	VARCHAR2(40);

ls_addr		VARCHAR2(80);
ls_memo		VARCHAR2(40);
ls_telno	VARCHAR2(40);
ls_certno	VARCHAR2(30);
ls_name		VARCHAR2(80);

ln_temp		NUMBER;

	CURSOR c_stnid IS
		SELECT STN_ID FROM STN WHERE TEL_NO = as_stnid;

BEGIN

	ls_addr := SUBSTRB(as_addr, 0, 80);
	ls_memo := SUBSTRB(as_memo, 0, 40);
	ls_telno := SUBSTRB(as_telno, 0, 40);
	ls_certno := SUBSTRB(as_certno, 0, 30);
	ls_name := SUBSTRB(as_name, 0, 80);

	IF LENGTHB(as_name) < 4	THEN
		ai_respcode := -1;	
		ai_outstring := '请填入正确姓名!!!';
		RETURN;
	END IF;

	IF LENGTHB(as_certno) < 15	THEN
		ai_respcode := -1;	
		ai_outstring := '请填入正确身份证号!!!';
		RETURN;
	END IF;

	IF LENGTHB(as_addr) < 12	THEN
		ai_respcode := -1;	
		ai_outstring := '请填入正确地址!!!';
		RETURN;
	END IF;

	IF LENGTHB(as_telno) < 5	THEN
		ai_respcode := -1;	
		ai_outstring := '请填入正确联系电话!!!';
		RETURN;
	END IF;

	OPEN c_stnid;
	FETCH c_stnid into ls_stnid;
	CLOSE c_stnid;

	BEGIN
		SELECT STATUS into ls_status
		 FROM PAGE_NUM WHERE STN_ID = ls_stnid and
		 PAGE_NO = as_pageno AND TRAN_SITE = 'NET';
		IF ls_status = 'N' THEN
			ai_respcode := -9;	
			ai_outstring := '号码已锁定，5分钟后解锁!!!';
			RETURN;
		ELSIF ls_status <> 'A'	THEN
			ai_respcode := -1;	
			ai_outstring := '该号码不能使用!!!';
			RETURN;	
		END IF;
	EXCEPTION
	   WHEN OTHERS THEN
		ai_respcode := -2;	
		ai_outstring := '对不起，号码错误!!!';
		RETURN;
	END;

	UPDATE PAGE_NUM SET STATUS = 'N' WHERE STN_ID = ls_stnid and PAGE_NO = as_pageno;

	SELECT LPAD(TO_CHAR(CMB_E_COMMERCE_SEQ.NEXTVAL),6,'0') into ls_billno FROM DUAL;
	INSERT INTO E_COMMERCE_PAGER_IDENT  
		( E_COMMERCE_ID, CUST_ID, TRAN_TYPE, MODEL_CODE, NET_PLAN, STN_ID, PAGE_NO, USER_NAME,
		  CERT_NO, TEL_NO, ADDRESS, AMOUNT, SUB_MONTH, TRAN_DATE, FLAG, REMOTE_IP, MEMO )  
	VALUES ( ls_billno, 'net', '18', as_pagmodel, as_netplan, as_stnid, as_pageno, as_name,
		 as_certno, as_telno, as_addr, TO_NUMBER(as_amount), as_months, sysdate, 'N', as_remoteip, as_memo);
	COMMIT;

	SELECT TO_CHAR(SYSDATE,'YYYYMMDD') into as_sysdate FROM DUAL;
	as_billno := ls_billno;
	ai_respcode := 0;	
	ai_outstring := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!';
END;
/
show errors;
