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
		SELECT DEBIT_ID FROM MONTH_DEBIT_NOTE_DET
		 WHERE FEE_TYPE = '48';

BEGIN

	ls_debug := 'Open c_cust_check error!!!';
	OPEN c_cust_check;
	LOOP
		ls_custid := '';
		ls_debug := 'Fetch c_cust_check error!!!';
		FETCH c_cust_check into ls_debitid;
		EXIT WHEN c_cust_check%NOTFOUND;
		ls_debug := 'Update month_debit_note!!!';
		UPDATE MONTH_DEBIT_NOTE_DET SET FEE = 10 
		 WHERE DEBIT_ID = ls_debitid AND FEE_TYPE = '48';
		UPDATE MONTH_DEBIT_NOTE SET AMOUNT = AMOUNT - 2
		 where debit_id = ls_debitid; 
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