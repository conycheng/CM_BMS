-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_AGENDA_SET
*    Created by: Robert  98.03.24
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_agenda_set (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_chf		VARCHAR2(1);
ls_mvf		VARCHAR2(1);
ls_a1		VARCHAR2(1);
ls_a2		VARCHAR2(1);
ls_hf		VARCHAR2(1);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ln_temp		NUMBER;

BEGIN

	ls_debug := 'Select vms_agenda error!!!';
	SELECT START_FLAG into ls_chf FROM VMS_AGENDA WHERE VMS_ROLE = 'CHF';
	SELECT START_FLAG into ls_mvf FROM VMS_AGENDA WHERE VMS_ROLE = 'MVF';
	SELECT START_FLAG into ls_a1 FROM VMS_AGENDA WHERE VMS_ROLE = 'A1';
	SELECT START_FLAG into ls_a2 FROM VMS_AGENDA WHERE VMS_ROLE = 'A2';
--	SELECT START_FLAG into ls_hf FROM VMS_AGENDA WHERE VMS_ROLE = 'HF';

	SELECT NVL(SUM(AMOUNT),0) into ln_temp FROM GSM_AUTOPAY_FAIL
	 WHERE TRAN_DATE >= TRUNC(SYSDATE,'MON') AND AUTOPAY_COUNT = '2';
	IF ln_temp > 0 AND ls_a2 = '0'	then
		UPDATE VMS_AGENDA SET START_FLAG = '0', END_FLAG = '1', END_DATE = SYSDATE
		 WHERE VMS_ROLE = 'A1';
		UPDATE VMS_AGENDA SET START_FLAG = '1', START_DATE = SYSDATE, END_FLAG = '0'
		 WHERE VMS_ROLE = 'A2';		
		DELETE BMS_VMS_CALL;
	END IF;

	SELECT NVL(SUM(AMOUNT),0) into ln_temp FROM GSM_AUTOPAY_FAIL
	 WHERE TRAN_DATE >= TRUNC(SYSDATE,'MON') AND AUTOPAY_COUNT = '1';
	IF ln_temp > 0 AND ls_a1 = '0'	then
		UPDATE VMS_AGENDA SET END_FLAG = '1', END_DATE = SYSDATE
		 WHERE VMS_ROLE = 'MVF';
		UPDATE VMS_AGENDA SET START_FLAG = '1', START_DATE = SYSDATE, END_FLAG = '0'
		 WHERE VMS_ROLE = 'A1';		
		DELETE BMS_VMS_CALL;
	END IF;

	SELECT NVL(SUM(AMOUNT),0) into ln_temp FROM DEBIT_NOTE 
	 WHERE DEBIT_DATE >= TRUNC(ADD_MONTHS(SYSDATE,-1), 'MON') AND DEBIT_TYPE = 'D';
	IF ln_temp > 0 AND ls_mvf = '0'		THEN
		UPDATE VMS_AGENDA SET START_FLAG = '1', START_DATE = SYSDATE
		 WHERE VMS_ROLE = 'MVF';
		UPDATE VMS_AGENDA SET START_FLAG = '1', START_DATE = SYSDATE
		 WHERE VMS_ROLE = 'CHF';
		DELETE BMS_VMS_CALL;
	END IF;

	IF ls_chf = '1'	THEN
		UPDATE VMS_AGENDA SET START_FLAG = '0', END_FLAG = '1', END_DATE = SYSDATE
		 WHERE VMS_ROLE = 'CHF';
		DELETE BMS_VMS_CALL WHERE VMS_TYPE = 'CHF';
	END IF;

	COMMIT;
	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := '0';
END;
/
show errors;