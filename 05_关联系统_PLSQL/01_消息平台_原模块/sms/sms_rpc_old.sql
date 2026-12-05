-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_SMS_GET_DATA_FROM_HX
*    Created by: Robert Lu  99.04.27
*
*    typedef struct SOCKETPACKET
*	{ trantype2, uid8, ser_id12, gsmno13, callno20
*	  modelcode2, status1, passwd8, callword40, 
*	  replyword40, transdate14, result2, memo20
*	}
*
*    argument: 
*	as_type: 	'au' Add user,
*			'du' delete user,
*			'mu' modify user,
*			'qu' query user,
*			'00' channel test
*	
***********************************************/

CREATE OR REPLACE PROCEDURE sp_sms_get_data_from_hx(
	as_instring	IN	VARCHAR2,
	as_resptext	OUT	VARCHAR2
) IS

ls_type         VARCHAR2(2);
ls_uid		VARCHAR2(8);
ls_gsmno        VARCHAR2(13);
ls_status       VARCHAR2(1);
ls_passwd       VARCHAR2(8);
ls_pagtype      VARCHAR2(1);
ls_call_word    VARCHAR2(40);
ls_repl_word    VARCHAR2(40);
ls_memo         VARCHAR2(40);
ls_debug	VARCHAR2(40);
ls_instr	VARCHAR2(500);

v_code		number;
v_text		VARCHAR2(250);

BEGIN

	ls_debug := 'Get instring ...';
	ls_instr := as_instring;

/*	INSERT INTO SMS_CUST VALUSE (ls_gsmno, ls_status, ls_passwd,
		ls_pagtype, ls_call_word, ls_repl_word, SYSDATE, 'YDJ');
*/
	ls_debug := 'Insert debug error...';
	as_resptext := '12345...';
	INSERT INTO DEBUG VALUES (sysdate, ls_instr);
	commit;
	

exception when OTHERS THEN
	ROLLBACK;
	INSERT INTO DEBUG VALUES (sysdate, ls_debug);
	commit;
	as_resptext := SUBSTRB(ls_instr, 1, 160) || '99' || SUBSTRB(ls_instr, 163, 20);
END;
/
show errors;
