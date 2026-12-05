-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    查询台费应缴金额
*    SP_SYL_PAGING_SUBFEE_Q_AMOUNT
*    Created by: Robert  98.09.06
*    Last Updated: By Cony Chen For 深银联缴费	
**********************************************/

CREATE OR REPLACE PROCEDURE sp_syl_paging_subfee_q_amount (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);
ls_date_temp	VARCHAR2(14);
ls_temp		VARCHAR2(40);
ls_t1		VARCHAR2(20);
ls_t2		VARCHAR2(20);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);
ls_currency	VARCHAR2(1);
ls_subno        varchar2(2);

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
	
	select to_char(sysdate,'yyyymmddhh24miss') into ls_date_temp from dual;
		
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring,66,20));

	IF ls_temp = '0'	THEN
		--用户号总台错误；
		ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'00000000.00'||'99';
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
			ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'99';
			RETURN;		
	END;
	
	--kevin+ 2001.7.2
	ls_subno := RTRIM(SUBSTRB(ai_instring, 86, 2));
	if substr(ls_subno,2,1) = 'T' then
	   ls_subno :=substr(ls_subno,1,1);
	end if;

	ln_subno := TO_NUMBER(ls_subno);
	--end kevin   

	SP_PAGING_GET_SUB_FEE(ls_custid,'R',ln_subno,ln_t1,ln_t2,ln_t3,ln_amount,
		ln_t4,ln_t5,ln_t6,ls_temp,ls_t1,ls_t2,ln_respcode);

	IF ln_respcode = 0	THEN
				
		SELECT LTRIM(TO_CHAR(ln_amount,'0999999.99')) into ls_temp FROM DUAL;
		
		ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||ls_temp||'01';
				
	ELSE
		
		ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'99';
		
	END IF;
	
EXCEPTION

   WHEN OTHERS THEN

	ROLLBACK;

	ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'99';
	
END;
/
show errors;
