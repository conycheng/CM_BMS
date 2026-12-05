-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_DELETE_STOP_FEE
*    Created by: Robert  97.12.27
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_check_delete_stop_fee (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_custid	VARCHAR2(15);
ls_status	VARCHAR2(1);
ls_debitid	VARCHAR2(10);
ls_gsmno	VARCHAR2(10);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ln_amount	NUMBER;
ln_temp		NUMBER;

	CURSOR c_cust_check IS
		select n.debit_id, fee from debit_note n, debit_note_det d
		 where n.debit_id = d.debit_id and
			fee_type = '14' and settle_flag = 'N' and
			debit_type = 'D';

BEGIN

	ls_debug := 'Open c_cust_check error!!!';
	OPEN c_cust_check;
	LOOP
		ls_custid := '';
		ls_debug := 'Fetch c_cust_check error!!!';
		FETCH c_cust_check into ls_debitid, ln_temp;
		EXIT WHEN c_cust_check%NOTFOUND;
		DELETE DEBIT_NOTE_DET
		 WHERE DEBIT_ID = ls_debitid AND FEE_TYPE = '14';		 
		ls_debug := 'Update gsm_cust error!!!';
		UPDATE GSM_CUST SET BALANCE = BALANCE + ln_temp WHERE CUST_ID = ls_custid;
		UPDATE DEBIT_NOTE SET AMOUNT = 
			( SELECT SUM(FEE) FROM DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debitid )
		 WHERE DEBIT_ID = ls_debitid;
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