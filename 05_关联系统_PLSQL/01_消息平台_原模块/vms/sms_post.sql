-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ASYNC
*    Created by: Robert Lu  96.3.28
*    argument: as_type: 'W' writing, 'M' Modify
*    W: Intro1 is space, M: Intro1 is $, not change
***********************************************/

CREATE OR REPLACE PROCEDURE sp_sms_post_data(
	as_gsmno	IN	VARCHAR2,
	as_type		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(80);

ls_pagerid	VARCHAR2(10);
ls_status	VARCHAR2(1);
ls_passwd	VARCHAR2(8);
ls_pagtype	VARCHAR2(2);
ls_capcode	VARCHAR2(10);
ls_call_word	VARCHAR2(40);
ls_repl_word	VARCHAR2(40);
ls_format	VARCHAR2(2);

post_content	VARCHAR2(800);

v_text		VARCHAR2(600);
v_code		VARCHAR2(2);

BEGIN

	ls_debug := 'Select Sms_cust...';
	SELECT STATUS, CALL_NO, RPAD(PASSWD, 8), MOBILE_TYPE, 
		RPAD(NVL(CALL_WORD,' '), 40), RPAD(NVL(REPL_WORD,' '), 40)
	  INTO ls_status, ls_pagerid, ls_passwd, ls_pagtype, ls_call_word, ls_repl_word
	  FROM SMS_CUST
	 WHERE GSM_NO = as_gsmno ;

	ls_debug := 'ls_status Error!!!';
	if ls_status <> 'A' then
	   ls_status := 'S';
	end if;

	ls_debug := 'ls_pagerid Error!!!';
	ls_pagerid := 'A20 000044';
	ls_format := ' 1';

	ls_capcode := SUBSTRB(as_gsmno, 4,7);

	if ls_pagtype='C' then
		ls_pagtype := ' 9';
	else
		ls_pagtype := '96'; 
	end if;

	ls_debug := 'post_content error!!!';
	post_content := ls_call_word||ls_repl_word;
	post_content := post_content || ls_pagtype;
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || lpad(ls_capcode,10);
	post_content := post_content || RPAD('1',  8, '1');
	post_content := post_content || ls_format;
	post_content := post_content || RPAD('SZ4', 32);
	post_content := post_content || RPAD('Y', 8, 'N');
	post_content := post_content || 'YNNNNNNN';
	post_content := post_content || RPAD('9220', 32);
	post_content := post_content || RPAD(' ', 224, ' ');
	post_content := post_content || RPAD('Y', 18, 'N');
	post_content := post_content || RPAD(' ',32, ' ');
	post_content := post_content || ls_passwd;
	post_content := post_content || ls_status;
	post_content := post_content || '01';
	post_content := post_content || rpad(' ',50,' ');
	post_content := post_content || 'Y';

	ls_debug := 'Call post_tran error!!!';

	post_tran('D', 'D', ls_pagerid, 'BMS', ' ', ' ', v_text, v_code);

	post_tran('D', 'W', ls_pagerid, 'BMS', post_content, ' ', v_text, v_code);
	
	ls_debug := 'out parm error!!!';
	as_resptext := 'OK';
	ai_respcode := 0;
	

EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
END;
/
show error;