-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************************************************/
/*    SP_BAZAAR_OPEN_RPC_CHECK                			      	    */				 				
/*    Created by:  Cony Chen 2000.01.19       				    */
/*    传呼机百货化系统客户注册RPC调用查看百货化开台客户密码和台费有效期程序 */	 
/****************************************************************************/
CREATE OR REPLACE PROCEDURE sp_bazaar_open_rpc_chk(  
	ai_instring	IN 	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
)IS
ls_temp		VARCHAR2(40);
ls_stnid	VARCHAR2(4);
ls_debug	VARCHAR2(100);
ln_pageno	NUMBER;
ls_password	VARCHAR2(8);
ai_feemonths	NUMBER(4);		--客户交纳台费月数  
ai_submonth	NUMBER(4);		--送客户台费月数
ld_due_date	DATE;
ls_due_date	VARCHAR2(10);
ln_temp		NUMBER;

BEGIN
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring,5));
  	IF ls_temp = '0' THEN
		--用户号总台错误；
		ls_debug := 'station No. error';
		
		insert into debug values(sysdate,ls_debug);
		commit;

		ai_outstring := 'R1';

		RETURN;
	ELSE
		SELECT INSTR(ls_temp,'.') into ln_temp FROM DUAL;
		
		if sqlcode <> 0 then
			ai_outstring := 'R1';
			ls_debug := '客户台号传呼号计算错误!';
			rollback;
			return;
		end if;
		
		ls_stnid := SUBSTRB(ls_temp,1,ln_temp - 1);

		ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_temp + 1, LENGTH(ls_temp) - ln_temp ));
	END IF;
	
	SELECT PASSWORD INTO ls_password FROM BAZAAR_OPEN_TEMP 
	WHERE STN_ID_1 = ls_stnid AND PAGE_NO_1 = ln_pageno AND STATUS = 'A';
	
	if	sqlcode = 100 then
		ai_outstring := 'R1';
		ls_debug := '客户台号传呼号计算错误或无该台号传呼号!';
		rollback;
		return;
        end if;		
	
	select rpad (ls_password,6,' ')  INTO ls_password from dual;
	
	SELECT	nvl(fee_month,0),nvl(sub_month,0) INTO ai_feemonths,ai_submonth FROM bazaar_open_temp  
	WHERE  stn_id_1 = ls_stnid AND PAGE_NO_1 = ln_pageno and status = 'A';
          
 	/*计算客户的台费有效期*/  
 	/*计算公式为系统日期加客户台费月数再加上送客户台费月数*/  
 	select to_char(add_months(sysdate,(ai_feemonths + ai_submonth)),'YYYYMMDD') INTO LS_DUE_DATE  from dual;
	
	ai_outstring := 'R0' || ls_password || ls_due_date ;
	ls_debug := '查看百货化开台客户密码和台费有效期成功!';
		
EXCEPTION
	WHEN OTHERS THEN
		ls_debug :=ls_debug || SQLERRM;
		INSERT INTO DEBUG VALUES(sysdate,ls_debug);
		COMMIT;
		ai_outstring := 'R1';
END;
/