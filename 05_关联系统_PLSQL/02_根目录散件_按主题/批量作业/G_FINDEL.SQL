-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_SERVICE_FEE_INPORT_DELETE
*    Created by: Robert  97.07.25
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_serfee_inport_delete(
	as_inport_type	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_ddd_type	VARCHAR2(2);
ls_idd_type	VARCHAR2(2);
ls_mob_type	VARCHAR2(2);
ls_debit_id	VARCHAR2(8);

ln_temp		NUMBER;
ln_sum		NUMBER;

	CURSOR c_debit_id	IS
	SELECT DEBIT_ID FROM MONTH_DEBIT_NOTE_DET
	 WHERE FEE_TYPE IN (ls_mob_type, ls_ddd_type, ls_idd_type)
	 GROUP BY DEBIT_ID;
BEGIN
	IF as_inport_type = 'L'		THEN
		ls_mob_type := '84';
		ls_ddd_type := '85';
		ls_idd_type := '86';
	ELSIF as_inport_type = 'P'	THEN
		ls_mob_type := '87';
		ls_ddd_type := '88';
		ls_idd_type := '89';
	ELSIF as_inport_type = 'N'	THEN
		ls_mob_type := '90';
		ls_ddd_type := '91';
		ls_idd_type := '92';
	ELSIF as_inport_type = 'I'	THEN
		ls_mob_type := '93';
		ls_ddd_type := '94';
		ls_idd_type := '95';
	ELSIF as_inport_type = 'V'	THEN
		ls_mob_type := '96';
		ls_ddd_type := 'No';
		ls_idd_type := 'нч';
	ELSE
		ai_respcode := -1102;
		as_resptext := 'SYSTEM ERROR!!!';
		RETURN;
	END IF;

	ls_debug := 'Open c_debit_id Error!!!';
	OPEN c_debit_id;
	LOOP
		ls_debug := 'Fetch c_debit_id Error!!!';
		FETCH c_debit_id into ls_debit_id;
		EXIT WHEN c_debit_id%NOTFOUND;
		ls_debug := 'Select sum det Error!!!';
		SELECT SUM(FEE) into ln_sum FROM MONTH_DEBIT_NOTE_DET
		 WHERE DEBIT_ID = ls_debit_id AND
		       FEE_TYPE IN (ls_mob_type, ls_ddd_type, ls_idd_type);
		ls_debug := 'Delete month_debit_note_det Error!!! ' || ls_debit_id;
		DELETE MONTH_DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id AND
			FEE_TYPE IN (ls_mob_type, ls_ddd_type, ls_idd_type);
		ls_debug := 'Update month_debit_note Error!!!';
		UPDATE MONTH_DEBIT_NOTE SET AMOUNT = AMOUNT - ln_sum
		 WHERE DEBIT_ID = ls_debit_id;
	END LOOP;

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