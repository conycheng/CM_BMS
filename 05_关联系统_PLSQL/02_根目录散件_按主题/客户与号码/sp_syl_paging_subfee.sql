-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*************************************************
*	FOR SOCKET -- SYL	--深圳银行联合会 
*	CALL OTHER SUB_SP
*    SP_SYL_PAGING_SUBFEE
*    Created by: Cony Chen	2000.04.20
*************************************************/

CREATE OR REPLACE PROCEDURE sp_syl_paging_subfee (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);	--交易类型即交易码，01为查询，02为缴费

ls_custid	VARCHAR2(12);	--客户的客户编号

ls_cust_type	VARCHAR2(2);	--客户的类型，即客户是传呼用户还是GSM用户

ls_stnid	VARCHAR2(4);	--客户传呼的总台号

ln_pageno	NUMBER;		--客户的传呼号

ln_temp		NUMBER;

ln_gsm_unuse_amount	NUMBER;

ln_gsm_amount		NUMBER;

ln_gsm_payfee		NUMBER;

ls_date_temp	varchar2(14);

ls_temp		VARCHAR2(60);

ls_gsm_temp	VARCHAR2(60);

ls_receipt	VARCHAR2(10);

ls_outstring	VARCHAR2(400);

ai_respcode	NUMBER;

as_resptext	VARCHAR2(200);

BEGIN

	select to_char(sysdate,'yyyymmddhh24miss') into ls_date_temp from dual;
	
	ls_type := SUBSTRB(ai_instring,15,2);
	
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring,66, 20));
	
	IF ls_temp = '0'	THEN
		
		if	ls_type = '01' then
				
				ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'51';
		else
			
				ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'51';
						
		end if;
				
	
	
	ELSE
	
		SELECT INSTR(ls_temp,'.') into ln_temp FROM DUAL;
		ls_stnid := SUBSTRB(ls_temp,1,ln_temp - 1);
		ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_temp + 1, LENGTH(ls_temp) - ln_temp ));
	
		BEGIN
			SELECT CUST_ID into ls_custid FROM PAG_SER_DET 
			WHERE STN_ID = ls_stnid AND PAGE_NO = ln_pageno;
		
			ls_cust_type := '01';	--为传呼用户交易
			
		EXCEPTION
			WHEN OTHERS THEN
			
			--用户号传呼号错误；
			if	ls_type = '01' then
			
				ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'51';
			
			else	
			
				ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'0000000.00'||'51';
						 
			end if;
			
			RETURN;					
				
		END;
	
	END IF;
		
	
	IF	ls_type = '01'	and ls_cust_type = '01' THEN	--传呼用户的查询
		
		sp_syl_paging_subfee_q_amount(ai_instring, ls_outstring);
		
		ai_outstring := ls_outstring;
	
	
				
	ELSIF	ls_type = '02'	and ls_cust_type = '01' THEN
		
		sp_syl_paging_subfee_update(ai_instring, ls_outstring);
		
		ai_outstring := ls_outstring;
	
	
		
	ELSE		--交易类型错误		
		
		ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'00000000.00'||'100';
		
		RETURN;
		
	END IF;
	
	COMMIT;

EXCEPTION		--系统其他错误	
	
		WHEN OTHERS THEN
	
		ai_outstring := '0092'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'00000000.00'||'101';
	
		ROLLBACK;
	
END;
/
SHOW ERRORS;