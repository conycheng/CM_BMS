-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BMS_VMS_ROAM
*    Created by: Robert  98.06.24
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_bms_vms_roam (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(1);
ls_instring	VARCHAR2(100);

BEGIN

	ls_type := SUBSTR(ai_instring,2,1);
	ls_instring := SUBSTR(ai_instring,1,1) || SUBSTR(ai_instring,3,LENGTH(ai_instring) - 2);
	ls_instring := Rtrim(ls_instring);

	IF ls_type = '1'	THEN
		sp_bms_vms_roam_login(ls_instring, ai_outstring);
	ELSIF ls_type = '2'	THEN
		sp_bms_vms_roam_update(ls_instring, ai_outstring);
	ELSIF ls_type = '3'	THEN
		sp_bms_vms_roam_modify(ls_instring, ai_outstring);
	END IF;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
END;
/
show errors;