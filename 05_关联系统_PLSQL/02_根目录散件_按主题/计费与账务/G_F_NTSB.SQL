-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_NUMBER_CONVERT_STRINGB
*    Created by: Robert  98.03.26
*    Last Updated:
**********************************************/

CREATE OR REPLACE FUNCTION f_number_convert_stringb(
	ai_number	IN	NUMBER )
 RETURN VARCHAR2 is

ls_return	VARCHAR2(20);
ls_temp		VARCHAR2(20);

begin
	
	SELECT LTRIM(TO_CHAR(ai_number,'099999D99')) into ls_temp from dual;
	ls_return := SUBSTRB(ls_temp, 1, 6) || SUBSTRB(ls_temp, 8, 2);
	RETURN ls_return;	
	
EXCEPTION
   WHEN OTHERS THEN
	return 'error';
end;
/
show error;