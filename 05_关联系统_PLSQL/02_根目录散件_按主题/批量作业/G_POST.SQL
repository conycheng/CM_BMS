-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_POST
*    Created by: Robert  97.11.04
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_post(
	as_gsmno	IN	VARCHAR2,
	as_type		IN	VARCHAR2,
	as_user_id	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_content	VARCHAR2(100);
ls_specsvr	VARCHAR2(20);
ls_puk		VARCHAR2(30);
ls_idd		VARCHAR2(1);
ls_roam		VARCHAR2(1);
ls_status	VARCHAR2(1);
ls_soure	VARCHAR2(2);
ls_model_code	VARCHAR2(9);

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

	CURSOR c_gmcc_data IS
		SELECT OPR FROM GMCC_DATA
		 WHERE CALL_NO = as_gsmno AND TRAN_TYPE = as_type;

BEGIN
	ls_debug := 'Select bms_code error!!!';
	SELECT PARM_VAL into ls_soure FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';

	IF as_type = 'W'	THEN
		ls_debug := 'Select PUK error!!!';
		SELECT IMSI, MODEL_CODE into ls_puk, ls_model_code FROM SIM S, GSM_CUST G
		 WHERE S.SIM_ID = G.SIM_ID AND G.GSM_NO = as_gsmno;
		IF SUBSTRB(ls_model_code, 4) <> SUBSTRB(as_gsmno,1,6)	THEN
			ai_respcode := -1001;
			as_resptext := '¸ÃSIM¿¨ÓëºÅÂë¶Î²»·û!!!';
			return;
		END IF;
		ls_specsvr := f_get_sp_service(as_gsmno);
		IF ls_specsvr = 'error'	THEN
			ai_respcode := '-1002';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_puk || '~' || ls_idd || '~' || ls_specsvr; 
	ELSIF as_type = 'M'	THEN
		ls_debug := 'Select PUK error!!!';
		SELECT IMSI, MODEL_CODE into ls_puk, ls_model_code FROM SIM S, GSM_CUST G
		 WHERE S.SIM_ID = G.SIM_ID AND G.GSM_NO = as_gsmno;
		IF SUBSTRB(ls_model_code, 4,7) <> SUBSTRB(as_gsmno,1,7)	THEN
			ai_respcode := '-1001';
			as_resptext := '¸ÃSIM¿¨ÓëºÅÂë¶Î²»·û!!!';
			return;
		END IF;
		ls_specsvr := f_get_sp_service(as_gsmno);
		IF ls_specsvr = 'error'	THEN
			ai_respcode := '-1002';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_status := f_get_status(as_gsmno);
		IF ls_status = 'error'	THEN
			ai_respcode := '-1003';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_roam := f_get_roam(as_gsmno);
		IF ls_roam = 'error'	THEN
			ai_respcode := '-1003';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_puk || '~' || ls_idd || '~' || ls_specsvr || '~' || ls_status || '~' || ls_roam;
	ELSIF as_type = 'V'	THEN
		ls_specsvr := f_get_sp_service(as_gsmno);
		IF ls_specsvr = 'error'	THEN
			ai_respcode := '-1002';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_idd || '~' || ls_specsvr || '~1234679jkl';
	ELSIF as_type = 'D'	THEN
		ls_specsvr := f_get_sp_service(as_gsmno);
		IF ls_specsvr = 'error'	THEN
			ai_respcode := '-1002';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_specsvr;
	ELSIF as_type = 'N'	THEN
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_idd;
		DELETE GMCC_DATA WHERE CALL_NO = as_gsmno AND TRAN_TYPE = 'E';
	ELSIF as_type = 'E'	THEN
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_idd;
		DELETE GMCC_DATA WHERE CALL_NO = as_gsmno AND TRAN_TYPE = 'N';
	ELSIF as_type = 'S'	THEN
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_idd;
		DELETE GMCC_DATA WHERE CALL_NO = as_gsmno AND TRAN_TYPE = 'A';
	ELSIF as_type = 'A'	THEN
		ls_debug := 'Idd error';
		ls_idd := f_get_idd(as_gsmno);
		IF ls_idd = 'error'	THEN
			ai_respcode := '-1001';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_idd;
		DELETE GMCC_DATA WHERE CALL_NO = as_gsmno AND TRAN_TYPE = 'S';
	ELSIF as_type = 'C'	THEN
		ls_debug := 'Select PUK error!!!';
		SELECT IMSI into ls_puk FROM SIM S, GSM_CUST G
		 WHERE S.SIM_ID = G.SIM_ID AND G.GSM_NO = as_gsmno;
		ls_content := ls_puk;
	ELSIF as_type = 'I'	THEN
		ls_roam := f_get_roam(as_gsmno);
		IF ls_roam = 'error'	THEN
			ai_respcode := '-1003';
			as_resptext := 'Function error!!!';
			RETURN;
		END IF;
		ls_content := ls_roam;	
	ELSIF as_type = 'R'	THEN
		ls_content := '';
	END IF;

	ls_temp := null;
	OPEN c_gmcc_data;
	ls_debug := 'Fetch c_gmcc_data Error!!!';
	FETCH c_gmcc_data into ls_temp;
	CLOSE c_gmcc_data;
	IF ls_temp is null or ls_temp = ''	THEN
		ls_debug := ls_soure||as_type||as_gsmno||as_user_id||ls_content;
		INSERT INTO GMCC_DATA (SOURCE,TRAN_TYPE,CALL_NO,TRAN_DATE,OPR,CONTENT,RESP_CODE)
		VALUES (ls_soure,as_type,as_gsmno,sysdate,as_user_id,ls_content,' ');
	ELSE
		ls_debug := 'Update gmcc_data error!!!';
		UPDATE GMCC_DATA SET RESP_CODE = ' ', READ_FLAG = NULL, 
		TRAN_DATE = SYSDATE, OPR = as_user_id, CONTENT = ls_content
		 WHERE CALL_NO = as_gsmno AND TRAN_TYPE = as_type;
	END IF;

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
