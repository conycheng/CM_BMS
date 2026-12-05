-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_WRITE_CHF
*    Created by: Robert  98.03.24
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_write_chf (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_custid	VARCHAR2(15);
ls_gsmno	VARCHAR2(10);
ls_bank		VARCHAR2(3);
ls_account	VARCHAR2(25);

ln_amount	NUMBER;
ld_debitdate	DATE;

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

	CURSOR c_cust_stop IS
--除公务机，已停机的客户及香港客户；
		select gsm_no, g.cust_id, autopay_bank,
			autopay_bank_account, amount, debit_date
		  from debit_note d, gsm_cust g
		 where d.cust_id = g.cust_id and status = 'A' and
			location_type <> 'H' and cust_type <> 'I' and 
			nvl(assure_amount,2000) + 1000 < amount and amount > 3000 and
			debit_type = 'D' and settle_flag = 'N';

BEGIN

	ls_debug := 'CHF Select vms_agenda error!!!';
	SELECT START_FLAG into ls_temp
	  FROM VMS_AGENDA WHERE VMS_ROLE = 'CHF';
	IF ls_temp <> '1'	THEN
		ai_respcode := 0;
		as_resptext := 'NO';
		RETURN;
	END IF;

	ls_debug := 'CHF Delete error!!!';
	DELETE BMS_VMS_CALL WHERE VMS_TYPE = 'CHF';
	COMMIT;

	ls_debug := 'CHF Open c_cust_stop error!!!';
	OPEN c_cust_stop;
	LOOP
		ls_debug := 'CHF Fetch c_cust_stop error!!!';
		FETCH c_cust_stop into ls_gsmno,ls_custid,
			ls_bank,ls_account,ln_amount,ld_debitdate;
		EXIT WHEN c_cust_stop%NOTFOUND;

		IF ls_bank IS NULL OR ls_account IS NULL THEN
			ls_debug := 'CHF Insert bms_vms_call error!!!';
			INSERT INTO BMS_VMS_CALL ( GSM_NO, VMS_TYPE, FEE_DATE, AMOUNT )  
			VALUES ( ls_gsmno, 'CHF', ld_debitdate, ln_amount );
			COMMIT;
		END IF;
	END LOOP;
	CLOSE c_cust_stop;
	UPDATE VMS_AGENDA SET START_FLAG = 'Y' WHERE VMS_ROLE = 'CHF';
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
show errors;