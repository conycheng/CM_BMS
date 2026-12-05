-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_sms_post_data_silence
(
	as_gsmno		IN		VARCHAR2,
	as_type		IN		VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug			VARCHAR2(80);
ls_pagerid		VARCHAR2(15);
ls_status		VARCHAR2(1);
ls_passwd		VARCHAR2(8);
ls_pagtype		VARCHAR2(2);
ls_capcode		VARCHAR2(10);
ls_call_word	VARCHAR2(40);
ls_repl_word	VARCHAR2(40);
ls_format		VARCHAR2(2);
ls_tmp			VARCHAR2(40);
post_content	VARCHAR2(800);
v_text			VARCHAR2(800);
v_code			VARCHAR2(10);
ls_stnid       varchar2(4);
ls_pageno      varchar2(10);
li_respcode    number;
c_msg1         varchar2(200);
c_msg2         varchar2(200);
c_msg3         varchar2(200);
e_msg1         varchar2(200);
e_msg2         varchar2(200);
e_msg3         varchar2(200);

BEGIN
/*
	SELECT STATUS, CALL_NO, RPAD(PASSWD, 8), MOBILE_TYPE,
       SUBSTRB(RPAD(NVL(CALL_WORD,' '), 40),1,40),
       SUBSTRB(RPAD(NVL(REPL_WORD,' '), 40),1,40)
 	INTO ls_status, ls_pagerid, ls_passwd, ls_pagtype,
      ls_call_word, ls_repl_word
 	FROM SMS_CUST
 	WHERE GSM_NO = as_gsmno ;
*/
-- Add Message by lauhwa 1999/06/07
	c_msg1 := '恭喜，您的全球通秘书服务现已开通，随时准备为您服务。';
	c_msg2 := '使用秘书服务，请您在手机上做以下设置：1、设置呼叫前转号码：“本地区号”1258；'||
          '2、设置短讯中心号码 +861380“区号”500。';
	c_msg3 := '如果您对于使用全球通秘书服务有任何疑问，请拨服务热线：1860，' ||
          '(润迅用户请拨打本地热线)。';
	e_msg1 := 'Congratulations,your Global Tone Secretarial Service ' ||
          'is available now,';
	e_msg2 := 'To use secretarial service, please set your mobile phone as: ' ||
          '1 set “area code” 1258 for pre-call ' ||
          'transfer phone number; and 2 set +861380 “area code” 500 for short ' ||
          'message senter number.';
	e_msg3 := 'If you have any queries in using Global Tone Secretarial ' ||
          'Service,please do not hesitate to call our free hotline 1860 ' ||
          '(China-Motion customer please call local CM service hot Number).';
--  Modified by Lauhwa 1999/05/21
	if length(as_gsmno) = 11 then
   	ls_stnid  := substr(as_gsmno, 1, 4);
   	ls_pageno := substr(as_gsmno, 5, length(as_gsmno)-4);
   	ls_pagerid := as_gsmno;
	else
   	ls_stnid  := substr(as_gsmno, 1, 3);
   	ls_pageno := substr(as_gsmno, 4, length(as_gsmno)-3);
   	ls_pagerid := as_gsmno;
	end if;

	ls_tmp := substr(as_gsmno, 4, 1);

	if as_type = 'W' or as_type = 'M' then
      ls_debug := 'sp_build_bpgsm_data error';
   	sp_build_bpgsm_data(ls_stnid,ls_pageno,'M','+',li_respcode,post_content);
   	if length(as_gsmno) = 11 then
    		if ls_tmp <> '0'	then
      		ls_pagerid := substr(as_gsmno, 2, 3)||substr(as_gsmno, 5, 7);
    		else
      		ls_pagerid := substr(as_gsmno, 1, 3)||substr(as_gsmno, 5, 7);
    		end if;
   	end if;

      ls_debug := 'post_tran error';
   	post_tran('C', as_type, ls_pagerid, 'BMS', post_content, ' ',v_text, v_code);
   	if v_code = '00' then
      	as_resptext := 'OK';
      	--post_tran('C','L',ls_pagerid, 'BMS', '888', ' ', v_text, v_code);
   	else
     		if as_type = 'W' then
        		post_tran('C', 'M', ls_pagerid, 'BMS', post_content, ' ',v_text, v_code);
     		else
				select ltrim(rtrim(v_code)) into v_code from dual;
        		if v_code = '02' or v_code = '2' then
         		post_tran('C', 'W', ls_pagerid, 'BMS', post_content, ' ',v_text, v_code);
        		end if;
     		end if;
   	end if;
	elsif as_type = 'D' then
   	ls_pagerid := as_gsmno;
   	if length(as_gsmno) = 11 then
    		if ls_tmp <> '0'    then
      		ls_pagerid := substr(as_gsmno, 2, 3)||substr(as_gsmno, 5, 7);
    		else
      		ls_pagerid := substr(as_gsmno, 1, 3)||substr(as_gsmno, 5, 7);
    		end if;
   	end if;
   	post_tran('C', 'D', ls_pagerid, 'BMS', ' ', ' ', v_text, v_code);
	else
   	as_resptext := 'Type error!!!';
   	ai_respcode := -1001;
   	RETURN;
	end if;
	ls_debug := 'out parm error!!!';
	if v_code = '00' then
   	as_resptext := 'OK';
  /*
   	if as_type = 'W' then
      	select mobile_type into ls_pagtype from sms_cust
        	where gsm_no = as_gsmno;
      	if ls_pagtype = 'C' then
         	post_tran('C','L',ls_pagerid, 'NOWAIT', c_msg1, ' ', v_text, v_code);
         	post_tran('C','L',ls_pagerid, 'NOWAIT', c_msg2, ' ', v_text, v_code);
         	post_tran('C','L',ls_pagerid, 'NOWAIT', c_msg3, ' ', v_text, v_code);
      	else
         	post_tran('C','L',ls_pagerid, 'NOWAIT', e_msg1, ' ', v_text, v_code);
         	post_tran('C','L',ls_pagerid, 'NOWAIT', e_msg2, ' ', v_text, v_code);
         	post_tran('C','L',ls_pagerid, 'NOWAIT', e_msg3, ' ', v_text, v_code);
      	end if;
      	end if;
    */
	else
   	ai_respcode := -1;
   	as_resptext := 'POST ERROR!!!'||ls_debug;
   	return;
	end if;
	ai_respcode := 0;
   ls_debug := 'OK';
EXCEPTION
   WHEN OTHERS THEN
      ROLLBACK;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug||post_content;
END;

