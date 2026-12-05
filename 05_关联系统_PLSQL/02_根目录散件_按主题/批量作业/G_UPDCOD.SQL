-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_gsm_UPDATE_AUTOPAY_CODE (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_gsmno	VARCHAR2(10);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

v_resp		NUMBER;
v_rtext		VARCHAR2(500);

	CURSOR c_cust_code IS
		SELECT GSM_NO FROM GSM_CUST
		 WHERE AUTOPAY_BANK is not null AND
			LOCATION_TYPE <> 'H'
		 ORDER BY GSM_NO;	

BEGIN

	ls_debug := 'Open c_cust_code error!!!';
	OPEN c_cust_code;
	LOOP
		FETCH c_cust_code into ls_gsmno;
		EXIT WHEN c_cust_code%NOTFOUND;

		ls_debug := ls_gsmno;
		as_resptext := f_get_account_company_personal(ls_gsmno);
	END LOOP;
	CLOSE c_cust_code;
	ai_respcode := 0;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
show errors;