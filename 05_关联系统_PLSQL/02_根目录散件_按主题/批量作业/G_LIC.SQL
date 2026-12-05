-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_YEAR_LIC
*    Created by:	Robert 98.04.29
*    Last Updated:	
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_year_lic(
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_debit_id	VARCHAR2(8);

ls_cust_id	VARCHAR2(10);

ln_temp		NUMBER;
ln_sum		NUMBER;
ln_count	NUMBER;

	CURSOR c_cust_id IS
	SELECT CUST_ID FROM GSM_CUST WHERE OPEN_DATE < trunc(sysdate,'YEAR')
	 ORDER BY CUST_ID;

BEGIN
	
	ln_count := 0;
	OPEN c_cust_id;
	LOOP
		ln_sum := 0;
		FETCH c_cust_id into ls_cust_id;
		EXIT WHEN c_cust_id%NOTFOUND;
	END LOOP;
	CLOSE c_cust_id;

	COMMIT;
	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/