-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_POST_SMS_CUST_ADD
*    Created by: Robert  99.05.27
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE post_sms_cust_add (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_gsmno	VARCHAR2(15);
ls_debug	VARCHAR2(500);

ln_count	NUMBER;
ai_resp		NUMBER;
ai_text		VARCHAR2(500);

	CURSOR c_cust_update IS
		SELECT GSM_NO FROM SMS_CUST WHERE OPEN_DATE > TRUNC(SYSDATE - 1);
BEGIN

	ln_count := 0;

	ls_debug := 'Open cursor error!!!';
	OPEN c_cust_update;
	LOOP
		ls_debug := 'Fetch c_cust_update error!!!';
		FETCH c_cust_update into ls_gsmno;
		EXIT WHEN c_cust_update%NOTFOUND;

		ln_count := ln_count + 1;
		sp_sms_post_data(ls_gsmno, 'W', ai_resp, ai_text);

	END LOOP;
	CLOSE c_cust_update;

	ai_respcode := ln_count;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
