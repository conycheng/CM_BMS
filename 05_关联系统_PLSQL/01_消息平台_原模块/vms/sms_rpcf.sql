-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SMS_GET_DATA_FROM_HX
*    Created by: Robert Lu  99.04.27
*    argument: 
*	as_type: 	'au' Add user,
*			'du' delete user,
*			'mu' query user,
*			'qu' query user,
*			'00' channel test
***********************************************/

CREATE OR REPLACE PROCEDURE sp_sms_get_data_from_hx(
	as_instring	IN	VARCHAR2,
	as_resptext	OUT	VARCHAR2
) IS

ls_type         VARCHAR2(2);
ls_gsmno        VARCHAR2(13);
ls_status       VARCHAR2(1);
ls_passwd       VARCHAR2(8);
ls_pagtype      VARCHAR2(1);
ls_call_word    VARCHAR2(40);
ls_repl_word    VARCHAR2(40);
ls_memo         VARCHAR2(40);
ls_debug	VARCHAR2(40);
ls_instring	VARCHAR2(500);

v_code		number;
v_text		VARCHAR2(250);

BEGIN
	ls_instring := as_instring;

	ls_debug := 'Insert debug error...';
	as_resptext := '12345...';
	INSERT INTO DEBUG VALUES (sysdate, ls_instring);
	commit;
	

exception when OTHERS THEN
  ROLLBACK;
      as_resptext := 'error!!!';
END;
/
show errors;
