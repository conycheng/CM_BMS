-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_WRITE_MVF
*    Created by: Robert  98.03.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_write_mvf (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_gsmno	VARCHAR2(10);
ls_custid	VARCHAR2(15);

ln_amount	NUMBER;
ld_debitdate	DATE;

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

	CURSOR c_mobile_fee IS
		SELECT GSM_NO, G.CUST_ID, AMOUNT, DEBIT_DATE
		  FROM GSM_CUST G, DEBIT_NOTE D
		 WHERE G.CUST_ID = D.CUST_ID AND
			DEBIT_DATE >= TRUNC(ADD_MONTHS(SYSDATE,-1),'MON') AND
		 	SETTLE_FLAG = 'N' AND AMOUNT > 0 AND CUST_TYPE = 'N' AND
		 	LOCATION_TYPE <> 'H' AND STATUS = 'A' AND DEBIT_TYPE = 'D' AND
			AUTOPAY_CODE IS NULL
		 ORDER BY GSM_NO;

BEGIN

	ls_debug := 'MVF Select vms_agenda error!!!';
	SELECT START_FLAG into ls_temp
	  FROM VMS_AGENDA WHERE VMS_ROLE = 'MVF';
	IF ls_temp <> '1'	THEN
		ai_respcode := 0;
		as_resptext := 'NO';
		RETURN;
	END IF;

	ls_debug := 'MVF Open c_mobile_fee error!!!';
	OPEN c_mobile_fee;
	LOOP
		ls_debug := 'MVF Fetch c_mobile_fee error!!!';
		FETCH c_mobile_fee into ls_gsmno,ls_custid,ln_amount,ld_debitdate;
		EXIT WHEN c_mobile_fee%NOTFOUND;

		ls_debug := 'MVF Insert bms_vms_call error!!!';
		INSERT INTO BMS_VMS_CALL
		 ( GSM_NO, VMS_TYPE, FEE_DATE, AMOUNT )  
		VALUES ( ls_gsmno, 'MVF', ld_debitdate, ln_amount );
		COMMIT;
	END LOOP;
	CLOSE c_mobile_fee;
	UPDATE VMS_AGENDA SET START_FLAG = 'Y' WHERE VMS_ROLE = 'MVF';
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