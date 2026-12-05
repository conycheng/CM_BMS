-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_STATUS
*    Created by: Robert  97.11.12
*    Last Updated:
*    1 -- 正常; T,5 -- 停机; 8,7,I -- 欠费停机;
*    0 -- 空号; 9 -- 漫游中; @ -- 读不到数据
**********************************************/

CREATE OR REPLACE FUNCTION f_get_status(
	as_gsmno	IN	VARCHAR2 )
 RETURN VARCHAR2 is

ls_temp		VARCHAR2(1);
ls_status	VARCHAR2(100);

begin

	SELECT STATUS into ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'A'	THEN
		ls_status := '1';
	ELSIF ls_temp = 'L'	THEN
		ls_status := '7';
	ELSE
		ls_status := '5';
	END IF;
	return ls_status;
	
EXCEPTION
   WHEN OTHERS THEN
	return 'error';
end;
/
show error;