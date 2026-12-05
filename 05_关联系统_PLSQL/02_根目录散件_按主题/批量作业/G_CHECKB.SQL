-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_CHECK
*    Created by: Robert  97.12.27
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_check (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_custid	VARCHAR2(15);
ls_status	VARCHAR2(1);
ls_debitid	VARCHAR2(10);
ls_gsmno	VARCHAR2(10);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ld_amount	NUMBER;
ld_temp		NUMBER;

	CURSOR c_cust_check IS
		SELECT CUST_ID, SUM(AMOUNT) FROM DEBIT_NOTE
		 WHERE SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D'
		 GROUP BY CUST_ID;	

BEGIN

	ls_debug := 'Open c_cust_check error!!!';
	OPEN c_cust_check;
	LOOP
		ls_custid := '';
		ls_debug := 'Fetch c_cust_check error!!!';
		FETCH c_cust_check into ls_custid, ld_amount;
		EXIT WHEN c_cust_check%NOTFOUND;
		ls_debug := 'Update gsm_cust error!!!';
		UPDATE GSM_CUST SET BALANCE = (-1*ld_amount) WHERE CUST_ID = ls_custid; 
		commit;

	END LOOP;
	CLOSE c_cust_check;

	COMMIT;
	ai_respcode := 0;
	as_resptext := 'ok';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
show errors;