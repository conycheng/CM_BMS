-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************/
/*    SP_BAZAAR_OPEN_RPC                      */				 				
/*    Created by:  Cony Chen 2000.01.19       */
/*    传呼机百货化系统客户注册RPC调用开台程序 */	 
/**********************************************/
CREATE OR REPLACE PROCEDURE sp_bazaar_open_rpc(  
	ai_instring	IN 	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
)	IS
ls_temp		VARCHAR2(60);
ls_stnid	VARCHAR2(8);
ln_pageno	NUMBER;
ls_password	VARCHAR2(8);
ls_due_date	varchar2(12);
ln_temp		NUMBER;
v_resp		VARCHAR2(10);
v_rtxt		VARCHAR2(100);

BEGIN
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring,5,15));
	
	IF ls_temp = '0' THEN
		--用户号总台错误；
		ai_outstring := SUBSTRB(ai_instring,1,4)||'01'||SUBSTRB(ai_instring,5,15);
		RETURN;
	ELSE
		SELECT INSTR(ls_temp,'.') into ln_temp FROM DUAL;
		ls_stnid := SUBSTRB(ls_temp,1,ln_temp - 1);
		ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_temp + 1, LENGTH(ls_temp) - ln_temp ));
	END IF;
	
	SELECT PASSWORD  INTO ls_password FROM BAZAAR_OPEN_TEMP
	WHERE STN_ID_1 = ls_stnid AND PAGE_NO_1 = ln_pageno AND STATUS = 'A'; 
	
	if sqlcode <> 0 then 
		ai_outstring := 'R1';
		return;
	end if;	

	sp_bazaar_open(ls_stnid,ln_pageno,ls_password,ls_password,ls_due_date,v_resp,v_rtxt);	

	if v_resp != '0' then
		ai_outstring := 'R1';
	elsif v_resp = '0' then
		ai_outstring := 'R0';
	end if;

EXCEPTION  
	WHEN others THEN  
  	ai_outstring := 'R1';  
  	RETURN;  
END;
/