-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *******************************************************
 *  数据接口格式                                         *
 *  transtype[2]     交易类型（AU，MU，DU，QU，00）      *
 *  uid[10]          商户号
 *  serial[12]       流水号
 *  payserial[13]    手机号码
 *  callno[20]       传呼号（暂保留）
 *  modelcode[2]     机型（C，E）
 *  status[1]        状态（A，S）
 *  passwd[8]        密码
 *  callword[40]     招呼语
 *  replyword[40]    复台语
 *  transtime[14]    交易时间
 *  result[2]        处理结果
 *  balance[20]      保留
 * for example: mu00000000ZH00000000924313802673351                     * C A00002931您好，全球通
 ****************************************************** */


create or replace procedure sp_sms_get_data_from_hx
(
	as_instring	IN	VARCHAR2,
	as_resptext	OUT	VARCHAR2
) IS
cursor exist_flag(v1 varchar2) is
          select status from sms_cust
            where gsm_no=v1;
ls_type         VARCHAR2(2);
ls_uid		VARCHAR2(10);
ls_serno        VARCHAR2(12);
ls_gsmno        VARCHAR2(15);
ls_status       VARCHAR2(1);
ls_passwd       VARCHAR2(8);
ls_pagtype      VARCHAR2(2);
ls_call_word    VARCHAR2(40);
ls_repl_word    VARCHAR2(40);
ls_memo         VARCHAR2(40);
ls_exist_status VARCHAR2(3);
ls_debug	VARCHAR2(500);
ls_instr	VARCHAR2(500);
v_posttime      DATE;
v_code		NUMBER;
v_text		VARCHAR2(250);
old_status      VARCHAR2(1);
old_passwd      VARCHAR2(8);
old_pagtype     VARCHAR2(2);
old_call_word   VARCHAR2(40);
old_repl_word   VARCHAR2(40);
old_memo        VARCHAR2(40);
BEGIN
	ls_debug := 'Get instring ...';
	ls_instr := as_instring;
/*	IF LENGTH(ls_instr) <> 182 THEN
		as_resptext := SUBSTRB(ls_instr,1,162)||'99'||RPAD('length error',18, ' ');
		RETURN;
 	END IF;*/
	ls_type := LTRIM(RTRIM(SUBSTRB(ls_instr, 1, 2)));
	ls_uid := LTRIM(RTRIM(SUBSTRB(ls_instr, 3, 10)));
	/*暂定商户号*/
		ls_uid := SUBSTRB(ls_uid, 9, 2);
	ls_serno := LTRIM(RTRIM(SUBSTRB(ls_instr, 13, 12)));
	ls_gsmno := LTRIM(RTRIM(SUBSTRB(ls_instr, 25, 13)));
	IF LENGTH(ls_gsmno) = 10	THEN
		ls_gsmno := SUBSTRB(ls_gsmno, 1, 3) || '0' || SUBSTRB(ls_gsmno, 4, 7);
	END IF;
	ls_pagtype := LTRIM(RTRIM(SUBSTRB(ls_instr, 57, 2)));
	ls_status := LTRIM(RTRIM(SUBSTRB(ls_instr, 60, 1)));
	ls_passwd := LTRIM(RTRIM(SUBSTRB(ls_instr, 61, 8)));
	if length(ls_passwd) > 4 then
		ls_passwd := substrb(ls_passwd,5,4);
	else
		if ls_passwd = '****' then
			ls_passwd := '8888';
		end if;
	end if;
	ls_call_word := LTRIM(RTRIM(SUBSTRB(ls_instr, 69, 40)));
	ls_repl_word := LTRIM(RTRIM(SUBSTRB(ls_instr, 109, 40)));
	ls_debug := 'Channel test error ...';
	if ls_type='00' then  --channel test
		as_resptext := SUBSTRB(ls_instr,1,162)||'00'||SUBSTRB(ls_instr,165,18);
		return;
	end if;
	ls_debug := 'ls_pagtype error...';
	if (ls_pagtype <> 'C') AND (ls_pagtype <> 'E') then
        	as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('pagtype error',18, ' ');
        	return;
	end if;
	ls_debug := 'ls_type error...';
	--kevin++ 2000.12.5 不允许中文变英文
	if ls_pagtype='E' then
	   ls_pagtype :='C';
	end if;
	--end++
	if (ls_type is null) OR (ls_type='') then
        	as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('type null',18, ' ');
        	return;
	end if;
	ls_debug := 'ls_gsmno error ...';
	if (ls_gsmno is null) OR (ls_gsmno='') then
        	as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('gsm_no null',18, ' ');
        	return;
	end if;
	IF LENGTH(ls_gsmno) = 10 THEN
		ls_gsmno := substrb(ls_gsmno,1,3)||'0'||substrb(ls_gsmno,4,7);
	END IF;
	--kevin++ 永远不改变状态
	IF ls_status = 'S'	THEN
	   ls_status := 'A';
	END IF;
	--end
	ls_debug := 'SMS Insert into sms_log error...';
	insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date,memo)
		values(ls_gsmno,ls_type,'N',substrb(ls_instr,1,80),'HX',sysdate,ls_uid||' '||ls_status);
	commit;
	if ls_type='au' or ls_type='AU' then   --new customer
		ls_debug := 'SMS Open exit_flag error ...';
		open exist_flag(ls_gsmno);
		ls_debug := 'SMS fetch exist_flag error ...';
		fetch exist_flag into ls_exist_status;
		if exist_flag%NOTFOUND then
			if (ls_passwd is null) or (ls_passwd='') then
				ls_passwd :='8888';
			end if;
			if (ls_call_word is null) or (ls_call_word='') then
				ls_call_word :='您好，请问贵姓找机主?';
			end if;
			if (ls_repl_word is null) or (ls_repl_word='') then
				ls_repl_word :='您好！请问有什么可以帮您？';
			end if;
			--IF ls_status = 'S'	THEN
			--	ls_status := 'A';
			--END IF;
			ls_debug := 'SMS Insert sms_cust error ...';
        	        insert into sms_cust(gsm_no,status,passwd,mobile_type,call_word,repl_word,open_date,memo,com_id)
			 values (ls_gsmno,ls_status,ls_passwd,ls_pagtype,ls_call_word,ls_repl_word,sysdate,ls_memo,ls_uid);
			COMMIT;
			ls_debug := 'SMS Call sp_sms_psot_data W error ...';
     	        	sp_sms_post_data(ls_gsmno,'W',v_code,v_text);
     		        if v_code<>0 then
				DELETE SMS_CUST WHERE GSM_NO = ls_gsmno;
				COMMIT;
	               		as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('post w error',18, ' ');
	              		Return;
	       		end if;
		else
	               	as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('cust is exist',18, ' ');
                	Return;
		end if;
	elsif ls_type='mu'or ls_type='MU' then  --modify cust info
		ls_debug := 'SMS open exist_flag error ...';
		open exist_flag(ls_gsmno);
		ls_debug := 'SMS fetch exist_flag error ...';
		fetch exist_flag into ls_exist_status;
		if exist_flag%NOTFOUND then
			as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('cust not exist',18, ' ');
			Return;
		else
			ls_debug := 'SMS Select sms_cust error ...';
			select status,passwd,mobile_type,call_word,repl_word,memo
			into old_status,old_passwd,old_pagtype,old_call_word,old_repl_word,old_memo
			from sms_cust where gsm_no=ls_gsmno;
			if (ls_passwd is null) or (ls_passwd='') then
				ls_passwd :=old_passwd;
			end if;
			if (ls_call_word is null) or (ls_call_word='') then
				ls_call_word :=old_call_word;
			end if;
			if (ls_repl_word is null) or (ls_repl_word='') then
				ls_repl_word :=old_repl_word;
			end if;
			ls_debug := 'SMS Update sms_cust error ...';
	                update sms_cust set
				status=ls_status,passwd=ls_passwd,mobile_type=ls_pagtype,
				call_word=ls_call_word,repl_word=ls_repl_word,memo=ls_memo
			where gsm_no=ls_gsmno;
        	        commit;
			ls_debug := 'SMS Call sp_sms_psot_data M error ...';
			sp_sms_post_data(ls_gsmno,'M',v_code,v_text);
			if v_code<>0 then
				as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('post m error',18, ' ');
				Return;
			end if;
		end if;
	elsif ls_type='du'or ls_type='DU' then --delete cust
		open exist_flag(ls_gsmno);
		fetch exist_flag into ls_exist_status;
		if exist_flag%NOTFOUND then
			as_resptext :=SUBSTRB(ls_instr,1,162)||'00'||RPAD('cust not exist',18, ' ');
			Return;
		else
		/* add by kevin 00/9/8  for insert into sms_cust_cancel */
		   sp_del_smscust(ls_gsmno,v_code,v_text);
		/* end add */
			ls_debug := 'SMS Delete sms_cust error...';
			delete sms_cust where gsm_no=ls_gsmno;
			COMMIT;
			ls_debug := 'SMS Call sp_sms_psot_data D error ...';
			sp_sms_post_data(ls_gsmno,'D',v_code,v_text);
			if v_code <> 0 then
				as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('post d error',18, ' ');
				Return;
			end if;
		end if;
	elsif ls_type='qu' or ls_type='QU' then  --inquiry infomation
		open exist_flag(ls_gsmno);
		fetch exist_flag into ls_exist_status;
		if exist_flag%NOTFOUND then
			as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('cust not exist',18, ' ');
			Return;
		else
			ls_debug := 'SMS Select sms_cust error ...';
			select status, RPAD(passwd, 8), RPAD(mobile_type, 2),
			RPAD(call_word, 40), RPAD(repl_word, 40)
			into old_status,old_passwd,old_pagtype,old_call_word,old_repl_word
			from sms_cust where gsm_no=ls_gsmno;
			as_resptext := SUBSTRB(ls_instr,1,57) || old_pagtype || old_status || old_passwd ||
					old_call_word || old_repl_word || SUBSTRB(ls_instr, 149, 14) ||
					'00' || SUBSTRB(ls_instr,165, 18);
			ls_debug := 'Insert into sms_log error ...';
			insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
			      values(ls_gsmno,ls_type,'N','OK','HX',sysdate);
			COMMIT;
			return;
		end if;
	else
		as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('type error',18, ' ');
		Return;
	end if;
      as_resptext :=SUBSTRB(ls_instr,1,162)||'00'||SUBSTRB(ls_instr,165,18);
      insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date,memo)
      values(ls_gsmno,ls_type,'N','OK','HX',sysdate,ls_status);
      commit;
exception
	when OTHERS THEN
	ROLLBACK;
	as_resptext :=SUBSTRB(ls_instr,1,162)||'99'||RPAD('system error',18, ' ');
END;
