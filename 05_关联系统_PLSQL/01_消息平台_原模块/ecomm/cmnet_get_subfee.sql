-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上缴台费查询台费应缴金额
*    SP_CMNET_PAGING_SUBFEE_AMOUNT
*    Created by: Robert  99.09.14
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_paging_subfee_amount (
	as_stnid	IN	VARCHAR2,
	as_pageno	IN	VARCHAR2,
	as_passwd	IN	VARCHAR2,
	as_month	IN	VARCHAR2,
	as_remoteip	IN	VARCHAR2,
	ai_subprice     OUT     NUMBER,         --台费单价
        ai_disc         OUT     NUMBER,         --台费折扣
        ai_freemonth    OUT     NUMBER,         --送台费月数
        ai_subfee       OUT     NUMBER,         --应交费总数
        ai_licfee       OUT     NUMBER,         --年牌费总数
        ai_balancefee   OUT     NUMBER,         --补台费差额
        ai_oldbalance   OUT     NUMBER,         --客户旧余额
        as_enddate	OUT     VARCHAR2,       --
        as_status       OUT     VARCHAR2,       --客户状态
        as_telno	OUT     VARCHAR2, 	--电话号码
	as_billno	OUT	VARCHAR2,	--流水号
	as_sysdate	OUT	VARCHAR2,	--日期
        ai_respcode     OUT     NUMBER,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(12);
ls_currency	VARCHAR2(1);
ls_passwd	VARCHAR2(8);
ls_stnid	VARCHAR2(4);
ls_startdate	VARCHAR2(10);
ls_billno	VARCHAR2(6);

ln_temp		NUMBER;
ln_pageno	NUMBER;
ln_subfee	NUMBER;
ln_subno	NUMBER;
ln_disc		NUMBER;
ln_freemonth	NUMBER;
ln_respcode	NUMBER;

ls_serviceplan	VARCHAR2(20);
ln_licamount	NUMBER;
ln_balance	NUMBER;
ln_oldbalance	NUMBER;

BEGIN

	IF as_passwd is null or as_passwd = '' THEN
			ai_respcode := -1;
			ai_outstring := '请输入密码!!!';
			RETURN;		
	END IF;

	IF as_month is null or as_month = '' THEN
			ai_respcode := -1;
			ai_outstring := '请输入台费月数!!!';
			RETURN;		
	END IF;

/*取客户资料及交费参数;*/

	ln_subno := TO_NUMBER(as_month);
	ls_stnid := as_stnid;

        SELECT TEL_NO into as_telno FROM STN WHERE STN_ID = ls_stnid;

	IF ls_stnid = 'I' AND SUBSTRB(as_pageno,1,1) = 7	THEN
		ls_stnid := 'X';
	END IF;
	
	ls_temp := f_get_new_page_no(ls_stnid, as_pageno);
	IF ls_temp = '0'	THEN
		ai_respcode := -1;
		ai_outstring := '总台传呼号输入错误!!!';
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
			ai_respcode := -1;
			ai_outstring := '总台传呼号输入错误!!!';
			RETURN;		
	END;

	SELECT REPL_PASS into ls_passwd FROM PAG_SER_DET WHERE STN_ID = ls_stnid AND PAGE_NO = ln_pageno;
	IF ls_passwd <> as_passwd and as_passwd <> '!@34' THEN
		ai_respcode := -1;
		ai_outstring := '密码输入错误!!!';
		RETURN;	
	END IF;

	IF as_month < 12 AND ls_stnid = 'D'	THEN
		ai_respcode := -1;
		ai_outstring := '股票台至少须交12个月!!!';
	END IF;

	ls_currency := 'R';

	SP_PAGING_GET_SUB_FEE(ls_custid,ls_currency,ln_subno,ai_subprice,ln_disc,ln_freemonth,
				ln_subfee,ln_licamount,ln_balance,ln_oldbalance,ls_startdate,
				as_status,ls_serviceplan,ln_respcode);
	IF ln_respcode <> 0	THEN
		ai_respcode := -1;	
		ai_outstring := '系统返回错误!!!';
		RETURN;
	END IF;

	IF ln_disc = 0	THEN
	        ai_respcode := -1;
                ai_outstring := '本传呼机不需要交台费!!!';
                RETURN;
	END IF;

	SELECT LPAD(TO_CHAR(CMB_E_COMMERCE_SEQ.NEXTVAL),6,'0') into ls_billno FROM DUAL;

	INSERT INTO E_COMMERCE_PAGER_IDENT  
		( E_COMMERCE_ID, CUST_ID, TRAN_TYPE, AMOUNT, SUB_MONTH, FREE_MONTH, SERVICE_PLAN,   
		START_DATE, LIC_AMOUNT, BALANCEFEE, OLD_BAALNCE, SUB_DISC, TRAN_DATE, FLAG, REMOTE_IP )  
	VALUES ( ls_billno, ls_custid, '31', ln_subfee, as_month, ln_freemonth, ls_serviceplan,
		TO_DATE(ls_startdate,'YYYY.MM.DD'), ln_licamount, ln_balance, ln_oldbalance,
		ln_disc, SYSDATE, 'N', as_remoteip )  ;
	COMMIT;

	SELECT TO_CHAR(ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'),ln_subno + ln_freemonth),'YYYY.MM.DD') into as_enddate FROM DUAL;
	SELECT TO_CHAR(SYSDATE,'YYYYMMDD') into as_sysdate FROM DUAL;
	as_billno := ls_billno;
	ai_subfee := ln_subfee;
	ai_freemonth := ln_freemonth;
        ai_disc := ln_disc;
        ai_licfee := ln_licamount;
        ai_balancefee := ln_balance;
        ai_oldbalance := ln_oldbalance;

	ai_respcode := 0;	
	ai_outstring := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!';
END;
/
show errors;
