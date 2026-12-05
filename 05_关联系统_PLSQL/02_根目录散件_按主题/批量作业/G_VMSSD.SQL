-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_SEND_GSM_INFO
*    Created by: Robert  98.03.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_send_gsm_info (
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ls_gsmno	VARCHAR2(10);
ls_vmstype	VARCHAR2(3);
ls_feedate	VARCHAR2(7);
ls_autodate	VARCHAR2(10);
ls_failresp	VARCHAR2(1);

ln_amount	NUMBER;
ln_sum		NUMBER;
ln_temp		NUMBER;

	CURSOR c_bms_vms_call	IS
		SELECT GSM_NO, VMS_TYPE, TO_CHAR(FEE_DATE,'YYYYMM'), AMOUNT,
			TO_CHAR(AUTOPAY_DATE,'YYYYMMDD'), AUTOPAY_FAIL_RESP
		  FROM BMS_VMS_CALL B, VMS_ROLE V
		 WHERE B.VMS_TYPE = V.VMS_ROLE AND
			( READ_FLAG = '' OR READ_FLAG IS NULL )
		 ORDER BY SORT_ID;
BEGIN

	as_resptext := '0';
	SELECT COUNT(*) into ln_temp FROM BMS_VMS_CALL WHERE RESP_CODE = '' OR READ_FLAG IS NULL;
	IF ln_temp = 0	THEN
		UPDATE BMS_VMS_CALL SET READ_FLAG = NULL;
		COMMIT;
		RETURN;
	END IF;	

	ls_debug := 'Open c_bms_vms_call Error!!!';
	OPEN c_bms_vms_call;
	FETCH c_bms_vms_call into ls_gsmno, ls_vmstype,
		 ls_feedate, ln_amount, ls_autodate, ls_failresp;
	CLOSE c_bms_vms_call;
	IF ls_vmstype = 'HF'	THEN
--		ÔÝÎÞÐèÇó;
		UPDATE BMS_VMS_CALL SET READ_FLAG = '0', VMS_DATE = SYSDATE
		 WHERE GSM_NO = ls_gsmno AND VMS_TYPE = ls_vmstype;
	ELSE
		SELECT NVL(SUM(AMOUNT),0) into ln_sum
		  FROM DEBIT_NOTE D, GSM_CUST G
		 WHERE D.CUST_ID = G.CUST_ID AND GSM_NO = ls_gsmno AND
		       DEBIT_TYPE = 'D' AND SETTLE_FLAG = 'N';
		IF ln_sum > 0	THEN
			ls_temp := f_number_convert_stringb(ln_amount);
			IF ls_vmstype = 'CHF'	THEN
				as_resptext := '1'||ls_vmstype||ls_gsmno||ls_feedate||'  '||ls_temp;
			ELSIF ls_vmstype = 'MVF'	THEN
				as_resptext := '1'||ls_vmstype||ls_gsmno||ls_feedate||'  '||ls_temp;
			ELSIF ls_vmstype = 'A1'	THEN
				as_resptext := '1'||ls_vmstype||ls_failresp||ls_gsmno||ls_autodate||ls_temp;
			ELSIF ls_vmstype = 'A2'	THEN
				as_resptext := '1'||ls_vmstype||ls_failresp||ls_gsmno||ls_autodate||ls_temp;
			END IF;
			UPDATE BMS_VMS_CALL SET READ_FLAG = '0', VMS_DATE = SYSDATE
			 WHERE GSM_NO = ls_gsmno AND VMS_TYPE = ls_vmstype;
		ELSE
			DELETE BMS_VMS_CALL 
			 WHERE GSM_NO = ls_gsmno AND VMS_TYPE = ls_vmstype;
		END IF;
	END IF;
	COMMIT;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	as_resptext := '0';
END;
/
show errors;