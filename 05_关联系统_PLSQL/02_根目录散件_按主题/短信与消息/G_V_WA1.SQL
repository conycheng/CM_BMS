-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_WRITE_A1
*    Created by: Robert  98.03.24
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_write_a1 (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_custid	VARCHAR2(15);
ls_gsmno	VARCHAR2(10);
ls_flag		VARCHAR2(1);

ln_amount	NUMBER;
ld_date		DATE;

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

	CURSOR c_autopay_fail_info IS
		 SELECT G.CUST_ID, GSM_NO, SUM(AMOUNT), FLAG, TRAN_DATE
		   FROM GSM_CUST G, GSM_AUTOPAY_FAIL A
		  WHERE G.CUST_ID = A.CUST_ID AND TRAN_DATE >= TRUNC(SYSDATE, 'MON') AND
			AUTOPAY_COUNT = '1' AND NVL(A.VMS_FLAG,'N') <> 'Y' AND STATUS = 'A'
		  GROUP BY G.CUST_ID, GSM_NO, FLAG, TRAN_DATE;

BEGIN

	ls_debug := 'A1 Select vms_agenda error!!!';
	SELECT START_FLAG into ls_temp
	  FROM VMS_AGENDA WHERE VMS_ROLE = 'A1';
	IF ls_temp <> '1'	THEN
		ai_respcode := 0;
		as_resptext := 'NO';
		RETURN;
	END IF;

	ls_debug := 'A1 Open c_autopay_fail_info error!!!';
	OPEN c_autopay_fail_info;
	LOOP
		ls_debug := 'A1 Fetch c_autopay_fail_info error!!!';
		FETCH c_autopay_fail_info into ls_custid,ls_gsmno,ln_amount,ls_flag,ld_date;
		EXIT WHEN c_autopay_fail_info%NOTFOUND;

		ls_debug := 'A1 Update gsm_autopay_fail error!!!';
		UPDATE GSM_AUTOPAY_FAIL SET VMS_FLAG = 'Y'
		 WHERE CUST_ID = ls_custid AND AUTOPAY_COUNT = '1' AND
			TRAN_DATE >= TRUNC(SYSDATE, 'MON');
		ls_debug := 'A1 Insert bms_vms_call error!!!' || ls_gsmno;
		INSERT INTO BMS_VMS_CALL
		 ( GSM_NO, VMS_TYPE, AUTOPAY_DATE, AMOUNT, AUTOPAY_FAIL_RESP )  
		VALUES ( ls_gsmno, 'A1', ld_date, ln_amount, ls_flag );
		COMMIT;
	END LOOP;
	CLOSE c_autopay_fail_info;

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