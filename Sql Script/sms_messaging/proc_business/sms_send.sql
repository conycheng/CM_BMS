-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SMS_SEND_INFO
*    Created by: Robert Lu  99.01.19
*    Last Modified:
***********************************************/

CREATE OR REPLACE PROCEDURE sp_sms_send_info(
	as_gsmno	IN	VARCHAR2,
	as_content	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(80);
ls_content	VARCHAR2(600);

v_text		VARCHAR2(600);
v_code		VARCHAR2(10);

BEGIN

	ls_content := SUBSTRB(as_content, 1, 120);

	post_tran('C','L',as_gsmno, 'BMS', ls_content, ' ', v_text, v_code);
	
	ls_debug := 'out parm error!!!';
	IF	v_code = '00'	THEN
		as_resptext := 'OK';
	ELSE
		as_resptext := 'POST ERROR!!!';
	END IF;
	ai_respcode := TO_NUMBER(v_code);
	

EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
END;
/
show error;
