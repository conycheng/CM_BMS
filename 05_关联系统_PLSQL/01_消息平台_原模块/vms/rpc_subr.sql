-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    申请银行缴费
*    SP_PAGING_SUB_FEE_REQUISTION
*    Created by: Robert  98.09.06
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_paging_sub_fee_requistion (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);
ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);

ln_pageno	NUMBER;
ln_temp		NUMBER;

BEGIN

/*取客户资料及交费参数;*/
	ls_type := SUBSTRB(ai_instring,1,2);
	IF ls_type <> '55'	THEN		--系统错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;

	ls_temp := f_get_stn_id(SUBSTRB(ai_instring, 40, 20));
	IF ls_temp = '0'	THEN		--用户号总台错误；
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
		WHEN OTHERS THEN			--用户号传呼号错误；
			ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
			RETURN;
	END;

	ai_outstring := SUBSTRB(ai_instring,1,150)||'99'||SUBSTRB(ai_instring,153,157);

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
END;
/
@rpc_subf;
show errors;