-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_IDD
*    Created by: Robert  97.11.12
*    Last Updated:
*    I -- 国际， D -- 国内
**********************************************/



CREATE OR REPLACE FUNCTION f_get_idd(
	as_gsmno	IN	VARCHAR2 )
 RETURN VARCHAR2 is

ls_temp		VARCHAR2(1);
ls_idd		VARCHAR2(100);

begin

	SELECT IDD into ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_idd := 'I';
	ELSE
		ls_idd := 'D';
	END IF;
	return ls_idd;
	
EXCEPTION
   WHEN OTHERS THEN
	return 'error';
end;
/
show error;