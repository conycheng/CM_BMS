-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_POST_READ
*    Created by: Robert  97.11.18
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_post_read(
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

BEGIN

	INSERT INTO GMCC_POST_LOG select * from gmcc_data where resp_code = '0';

	DELETE GMCC_DATA WHERE RESP_CODE = '0' AND TRAN_TYPE <> 'R';
	commit;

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