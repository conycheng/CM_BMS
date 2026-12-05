-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_SCAN_SEND
*    Created by: Robert  98.06.12
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_scan_send (
	as_gsmno_start	IN	VARCHAR2,
	as_gsmno_end	IN	VARCHAR2,
	as_scan_type	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_gsmno	VARCHAR2(10);

ls_debug	VARCHAR2(80);
ls_temp		VARCHAR2(20);

	CURSOR c_status IS
		SELECT GSM_NO FROM GSM_CUST 
		 WHERE GSM_NO >= as_gsmno_start AND GSM_NO <= as_gsmno_end AND
			STATUS <> 'A';

BEGIN

	IF as_scan_type = 'S'	THEN
		OPEN c_status;
		LOOP
			FETCH c_status into ls_gsmno;
			EXIT WHEN c_status%NOTFOUND;
			ls_debug := 'Insert gsm_scan_data error!!!';
			INSERT INTO GSM_SCAN_DATA
				( GSM_NO, SCAN_TYPE, FLAG, SEND_DATE )  
			VALUES ( ls_gsmno, as_scan_type, 'S', SYSDATE); 
			INSERT INTO GMCC_DATA
				(SOURCE,TRAN_TYPE,CALL_NO,TRAN_DATE,OPR,CONTENT,RESP_CODE)
			VALUES ('SZ','R',ls_gsmno,sysdate,'BMS',NULL,' ');
		END LOOP;
		CLOSE c_status;
	ELSE
		ls_gsmno := as_gsmno_start;
		IF ls_gsmno > as_gsmno_end	THEN
			ls_debug := 'Insert gsm_scan_data error!!!';
			INSERT INTO GSM_SCAN_DATA
				( GSM_NO, SCAN_TYPE, FLAG )  
			VALUES ( ls_gsmno, as_scan_type, 'S'); 
			INSERT INTO GMCC_DATA
				(SOURCE,TRAN_TYPE,CALL_NO,TRAN_DATE,OPR,CONTENT,RESP_CODE)
			VALUES ('SZ','R',ls_gsmno,sysdate,'BMS',NULL,' ');
			ls_gsmno := TO_CHAR(TO_NUMBER(ls_gsmno) + 1);
			COMMIT;
		END IF;
	END IF;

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