-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VMS_WRITE_VMS_INFO
*    Created by: Robert  98.03.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_vsm_write_vms_info (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

v_resp		NUMBER;
v_rtext		VARCHAR2(100);

BEGIN

	ls_debug := 'sp_vms_write_chf!!!';
	sp_vsm_write_chf(v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -1110;
		as_resptext := v_rtext;
		return;
	end if;

	ls_debug := 'sp_vms_write_mvf!!!';
	sp_vsm_write_mvf(v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -1110;
		as_resptext := v_rtext;
		return;
	end if;

	ls_debug := 'sp_vms_write_a1!!!';
	sp_vsm_write_a1(v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -1110;
		as_resptext := v_rtext;
		return;
	end if;

	ls_debug := 'sp_vms_write_a2!!!';
	sp_vsm_write_a2(v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -1110;
		as_resptext := v_rtext;
		return;
	end if;

	ls_debug := 'sp_vms_write_hf!!!';
	sp_vsm_write_hf(v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -1110;
		as_resptext := v_rtext;
		return;
	end if;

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