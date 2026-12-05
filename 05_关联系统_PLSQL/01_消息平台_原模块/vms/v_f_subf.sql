-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_SUB_FEE_LEFT
*    Created by: Robert  98.07.07
*    Last Updated:
**********************************************/

CREATE OR REPLACE FUNCTION f_get_sub_fee_left (
	as_custid	IN	VARCHAR2 )
 RETURN NUMBER is

ls_debug	VARCHAR2(80);
ls_temp		VARCHAR2(1);
ls_ser_plan	VARCHAR2(20);
ls_pagclass	VARCHAR2(1);

ln_duedate	NUMBER;
ln_amount	NUMBER;
ln_subprice	NUMBER;
ln_roamprice	NUMBER;

begin

	ls_debug := 'Select months_between error!!!';
	SELECT ROUND(MONTHS_BETWEEN(DUE_DATE, SYSDATE), 2)
	  INTO ln_duedate
	  FROM GEN_SER WHERE CUST_ID = as_custid;

	ls_debug := 'Select service_plan, pager_class error!!!';
	SELECT S.SERVICE_PLAN, M.PAGER_CLASS
	  INTO ls_ser_plan, ls_pagclass
	  FROM PAG_SER S, PAGER P, PAGER_MODEL M
	 WHERE S.SERIAL_NO = P.SERIAL_NO AND
		P.MODEL_CODE = M.MODEL_CODE AND
		S.CUST_ID = as_custid;
		
	ls_debug := 'Select sub_price error!!!';
	SELECT CURR_SUB_PRICE into ln_subprice
	  FROM COM_PRICE
	 WHERE SERVICE_PLAN = ls_ser_plan AND
		PAGER_CLASS = ls_pagclass AND
		CURRENCY = 'R';

	ln_roamprice := f_get_roam_price(ls_pagclass, '', '');

	ln_amount := CEIL(ln_duedate*ln_subprice/(ln_roamprice+ln_subprice/30));

	return ln_amount;
	
EXCEPTION
   WHEN OTHERS THEN
	return -1;
end;
/
show error;