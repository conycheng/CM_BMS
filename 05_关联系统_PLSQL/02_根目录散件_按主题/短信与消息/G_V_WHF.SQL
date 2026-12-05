-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_WRITE_HF
*    Created by: Robert  98.03.24
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_write_hf (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

BEGIN

	ls_debug := 'HF Select vms_agenda error!!!';
	SELECT START_FLAG into ls_temp
	  FROM VMS_AGENDA WHERE VMS_ROLE = 'HF';
	IF ls_temp <> '1'	THEN
		ai_respcode := 0;
		as_resptext := 'NO';
		RETURN;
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