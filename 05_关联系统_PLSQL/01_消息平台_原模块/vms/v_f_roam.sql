-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_ROAM_PRICE
*    Created by: Robert  98.07.07
*    Last Updated:
**********************************************/

CREATE OR REPLACE FUNCTION f_get_roam_price(
	as_pagclass	IN	VARCHAR2,
	as_srcarea	IN	VARCHAR2,
	as_destarea	IN	VARCHAR2 )
 RETURN NUMBER is

ls_temp		VARCHAR2(1);

ln_amount	NUMBER;

begin

	IF as_pagclass = 'D'	THEN
		ln_amount := 2.5;
	ELSE
		ln_amount := 4;
	END IF;
	
	return ln_amount;
	
EXCEPTION
   WHEN OTHERS THEN
	return -1;
end;
/
show error;