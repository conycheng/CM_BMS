-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_ROAM
*    Created by: Robert  97.11.12
*    Last Updated:
*    0 -- 关漫游，1 -- 开漫游
**********************************************/

CREATE OR REPLACE FUNCTION f_get_roam(
	as_gsmno	IN	VARCHAR2 )
 RETURN VARCHAR2 is

ls_temp		VARCHAR2(1);
ls_roam		VARCHAR2(100);

begin

	SELECT ROAMING into ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_roam := '1';
	ELSE
		ls_roam := '0';
	END IF;
	return ls_roam;
	
EXCEPTION
   WHEN OTHERS THEN
	return 'error';
end;
/
show error;