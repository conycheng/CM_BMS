-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_SCAN_RESP
*    Created by: Robert  98.06.12
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_scan_resp (
	as_scan_type	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_gsmnostart	VARCHAR2(10);
ls_gsmnoend	VARCHAR2(10);
ls_gsmno	VARCHAR2(10);
ls_content	VARCHAR2(80);

ls_r_status	VARCHAR2(1);
ls_l_status	VARCHAR2(1);
ls_r_idd	VARCHAR2(1);
ls_l_idd	VARCHAR2(1);
ls_r_sps	VARCHAR2(1);
ls_l_sps	VARCHAR2(1);

ls_debug	VARCHAR2(80);
ls_temp		VARCHAR2(20);

ln_strst	NUMBER;
ln_strend	NUMBER;
ln_strct	NUMBER;

	CURSOR c_gmcc_scan_data IS
		SELECT CALL_NO, CONTENT FROM GMCC_DATA
		 WHERE TRAN_TYPE = 'R' AND RESP_CODE = '0' AND
		       CALL_NO >= ls_gsmnostart AND
		       CALL_NO <= ls_gsmnoend;

BEGIN

	ls_debug := 'Select gsm_scan_data error!!!';
	SELECT MIN(GSM_NO), MAX(GSM_NO)
	  INTO ls_gsmnostart, ls_gsmnoend
	  FROM GSM_SCAN_DATA
	 WHERE SCAN_TYPE = as_scan_type AND FLAG = 'S';

	ls_debug := 'Open c_gmcc_scan_data error!!!';
	OPEN c_gmcc_scan_data;
	LOOP
		ls_debug := 'Fetch c_gmcc_scan_data error!!!';
		FETCH c_gmcc_scan_data INTO ls_gsmno, ls_content;
		EXIT WHEN c_gmcc_scan_data%NOTFOUND;
		ln_strst := INSTR(ls_content, ';', 1, 4) + 1;
		ln_strend := INSTR(ls_content, ';', 1, 5);
		ln_strct := ln_strend - ln_strst;
		ls_temp := SUBSTR(ls_content, ln_strst, ln_strct);
		ls_r_idd := SUBSTR(ls_temp, 1, 1);
		ls_r_status := SUBSTR(ls_temp, 2, 1);
		ls_r_sps := SUBSTR(ls_temp, 3, LENGTH(ls_temp) - 2);
		ls_l_sps := f_get_sp_service(ls_gsmno);
		SELECT STATUS, IDD into ls_l_status, ls_l_idd FROM GSM_CUST
		 WHERE GSM_NO = ls_gsmno;
		IF ls_l_sps <> ls_r_sps	THEN
			UPDATE GSM_SCAN_DATA
			 SET FLAG = 'V', SPEC_SERV = ls_r_sps, RESP_DATE = SYSDATE
			 WHERE GSM_NO = ls_gsmno;
		END IF;
		IF ls_l_status = 'A'	THEN
			IF ls_r_status <> '1'	THEN
				UPDATE GSM_SCAN_DATA
				 SET FLAG = 'V', STATUS = ls_r_status, RESP_DATE = SYSDATE
				 WHERE GSM_NO = ls_gsmno;
			END IF;
		ELSE
			IF ls_r_status = '1'	THEN
				UPDATE GSM_SCAN_DATA
				 SET FLAG = 'V', STATUS = ls_r_status, RESP_DATE = SYSDATE
				 WHERE GSM_NO = ls_gsmno;
			END IF;
		END IF;
		DELETE GMCC_DATA WHERE CALL_NO = ls_gsmno AND TRAN_TYPE = 'R';
		COMMIT;
	END LOOP;
	CLOSE c_gmcc_scan_data;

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