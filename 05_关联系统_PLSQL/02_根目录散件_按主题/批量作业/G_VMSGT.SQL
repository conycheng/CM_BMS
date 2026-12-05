-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_GET_GSM_RESPCODE
*    Created by: Robert  98.03.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_get_gsm_respcode (
	ai_respcode	IN	VARCHAR2
) IS

ls_gsmno	VARCHAR2(10);
ls_vmstype	VARCHAR2(3);
ls_flag		VARCHAR2(1);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

BEGIN

	ls_gsmno := SUBSTRB( ai_respcode, 2, 10);
	ls_vmstype := SUBSTRB( ai_respcode, 12, 3);
	ls_flag := SUBSTRB( ai_respcode, 15, 1);
	IF SUBSTRB(ls_vmstype,1,1) = 'A'	THEN
		ls_vmstype := SUBSTRB(ls_vmstype, 1, 2);
	END IF;

	INSERT INTO VMS_LOG ( GSM_NO, VMS_TYPE, VMS_DATE, VMS_FLAG, MEMO )  
	VALUES ( ls_gsmno, ls_vmstype, SYSDATE, ls_flag, null )  ;
	IF ls_flag = '0'	THEN
		ls_debug := 'Insert vms_log error!!!';
		DELETE BMS_VMS_CALL WHERE GSM_NO = ls_gsmno AND VMS_TYPE = ls_vmstype;
	ELSE
		UPDATE BMS_VMS_CALL SET RESP_CODE = ls_flag, VMS_DATE = SYSDATE
		 WHERE GSM_NO = ls_gsmno AND VMS_TYPE = ls_vmstype;
	END IF;
	COMMIT;

	ls_debug := '!!!';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
END;
/
show errors;