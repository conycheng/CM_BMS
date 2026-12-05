-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    查询台费应缴金额
*    SP_PAGING_SUB_FEE_QUERY_AMOUNT
*    Created by: Robert  98.09.06
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_paging_sub_fee_query_amount (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);

ls_temp		VARCHAR2(40);
ls_t1		VARCHAR2(20);
ls_t2		VARCHAR2(20);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);
ls_currency	VARCHAR2(1);
ls_sysdate	VARCHAR2(14);

ln_pageno	NUMBER;
ln_temp		NUMBER;
ln_amount	NUMBER;
ln_subno	NUMBER;
ln_t1		NUMBER;
ln_t2		NUMBER;
ln_t3		NUMBER;
ln_t4		NUMBER;
ln_t5		NUMBER;
ln_t6		NUMBER;
ln_respcode	NUMBER;

BEGIN

/*取客户资料及交费参数;*/
	ls_type := SUBSTRB(ai_instring,1,2);
	IF ls_type <> '88'	THEN
		--系统错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;

	ls_temp := f_get_stn_id(SUBSTRB(ai_instring, 37, 20));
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

	ln_subno := TO_NUMBER(RTRIM(SUBSTRB(ai_instring, 9, 5)));

	IF ln_subno < 12 AND ls_stnid = 'D'	THEN
		ai_outstring := SUBSTRB(ai_instring,1,150)||'29'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;

	ls_temp := SUBSTRB(ai_instring, 73, 2);
	IF ls_temp = '21'	THEN
		ls_currency := 'H';
	ELSE
		ls_currency := 'R';
	END IF;

	SP_PAGING_GET_SUB_FEE(ls_custid,ls_currency,ln_subno,ln_t1,ln_t2,ln_t3,ln_amount,
		ln_t4,ln_t5,ln_t6,ls_temp,ls_t1,ls_t2,ln_respcode);
	IF ln_respcode = 0	THEN
		SELECT TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') into ls_sysdate
		  FROM DUAL;
		SELECT LTRIM(TO_CHAR(ln_amount,'09999999999.99')) into ls_temp FROM DUAL;
		ls_temp := SUBSTRB(ls_temp,1,11) || SUBSTRB(ls_temp,13,2);
		ai_outstring := SUBSTRB(ai_instring,1,59)||ls_temp||SUBSTRB(ai_instring,73,50)||
			ls_sysdate||SUBSTRB(ai_instring,137,14)||'99'||SUBSTRB(ai_instring,153,157);
	ELSE
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
	END IF;
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,154);
END;
/
@rpc_subf;
show errors;
