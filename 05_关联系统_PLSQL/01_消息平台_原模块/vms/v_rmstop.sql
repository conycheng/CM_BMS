-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ROAM_AUTO_STOP
*    Created by: Robert  98.07.23
*    Last Updated:
*    自动停漫游进程；
**********************************************/

CREATE OR REPLACE PROCEDURE sp_roam_auto_stop (
	ai_outstring	OUT	VARCHAR2
) IS

BEGIN

	ai_outstring := '0';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := '1';
END;
/
show errors;