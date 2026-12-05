-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GET_MAINT_ENSURE
*    Created by: Robert  98.01.09
*    Last Updated: kevin 98.8.26
*    加一个return var ,广州要求适用对象为自购机起4年，
*    有效期为2年
*    98.8.28 中文机当数字机用，交数字机台费，交中文机维修保险
**********************************************/
CREATE OR REPLACE PROCEDURE sp_get_maint_ensure(
	as_opentype	IN	VARCHAR2,
	as_modelcode	IN	VARCHAR2,
	an_amount	OUT	NUMBER,
	an_month	OUT	NUMBER,
        an_year         OUT     NUMBER,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

BEGIN

--	IF as_opentype = 'W'	THEN
--		an_amount := 120;
--		an_month := 24;
--	ELSIF as_opentype = 'P'	THEN
		ls_debug := 'Select pag_class error!!!';
		SELECT PAGER_CLASS into ls_temp FROM PAGER_MODEL
		 WHERE MODEL_CODE = as_modelcode;
		IF ls_temp = 'D'	THEN
                   if (as_modelcode='PGMOC8D') OR (as_modelcode='PGMOC13D') OR (as_modelcode='PGPAC2D') then
			an_amount := 100;
			an_month := 24;  
                   elsif (as_modelcode='PGMOD15') OR (as_modelcode='PGNEC1D') OR(as_modelcode='PGMOC9D') THEN
			an_amount := 100;
			an_month := 24;  
                   elsif (as_modelcode='PGMOC5D') OR (as_modelcode='PGMOC2D') OR (as_modelcode='PGPAC1D') OR (as_modelcode='PGMOC14') THEN
			an_amount := 100;
			an_month := 24;  
                   else
			an_amount := 50;
			an_month := 24;  
                        an_year  := 48;
                   end if;
		ELSE
			an_amount := 100;
			an_month := 24;
                        an_year  :=48;
		END IF;
--	ELSE
--		an_amount := 0;
--		an_month := 0;
--	END IF;
	
	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
show errors;