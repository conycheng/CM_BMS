-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* MODIFY BY KEVIN 99.3.18  
   last modify 1999.03.29 by robert*/

CREATE OR REPLACE PROCEDURE sp_sms_transmit_data
(
	as_instring	IN	VARCHAR2,
	as_resptext	OUT	VARCHAR2
) IS
   cursor exist_flag(v1 varchar2) is
          select status from sms_cust
            where gsm_no=v1;
ls_type         VARCHAR2(2);
ls_gsmno        VARCHAR2(11);
ls_status       VARCHAR2(1);
ls_passwd       VARCHAR2(8);
ls_pagtype      VARCHAR2(1);
ls_call_word    VARCHAR2(40);
ls_repl_word    VARCHAR2(40);
ls_memo         VARCHAR2(40);
ls_exist_status VARCHAR2(1);
ls_debug	VARCHAR2(40);
v_posttime      DATE;
v_code		number;
v_text		VARCHAR2(250);
ai_respcode	VARCHAR2(1);
old_status      VARCHAR2(1);
old_passwd      VARCHAR2(8);
old_pagtype     VARCHAR2(1);
old_call_word   VARCHAR2(40);
old_repl_word   VARCHAR2(40);
old_memo        VARCHAR2(40);
ls_flag         VARCHAR2(1) :='~';

BEGIN
       ls_type  :=RTRIM(LTRIM(SUBSTRB(as_instring,4,2)));
       ls_gsmno := RTRIM(LTRIM(SUBSTRB(as_instring,6,11)));
       insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
       values(ls_gsmno,ls_type,'N',substrb(as_instring,1,80),'BMS',sysdate);
       commit;
       if (ls_type is null) OR (ls_type='') then   
          ai_respcode :='1';
          as_resptext :=ai_respcode||'Error: FX is null...'||ls_flag;
          return;
       end if;      
       if (ls_gsmno is null) OR (ls_gsmno='') then
          ai_respcode :='1';
          as_resptext :=ai_respcode||'Error: DHHM is null...'||ls_flag;
          return;
       end if;      
       IF LENGTH(ls_gsmno) = 10        THEN
               ls_gsmno := substrb(ls_gsmno,1,3)||'0'||substrb(ls_gsmno,4,7);
       END IF;

       if ls_type='qu' or ls_type='QU' then  --inquiry infomation
          sp_sms_inquiry(ls_gsmno,v_text);
          as_resptext :=v_text;
          return;
       end if;

          
       if ls_type='AU' then   --new customer
       
          ls_status := RTRIM(LTRIM(SUBSTRB(as_instring,17,1)));
          ls_passwd := RTRIM(LTRIM(SUBSTRB(as_instring,18,6)));
          ls_pagtype := RTRIM(LTRIM(SUBSTRB(as_instring,24,1)));
          ls_call_word := RTRIM(LTRIM(SUBSTRB(as_instring,25,40)));
          ls_repl_word := RTRIM(LTRIM(SUBSTRB(as_instring,65,40)));
          ls_memo :=RTRIM(LTRIM(SUBSTRB(as_instring,105,40)));  
          v_posttime := sysdate;    
          if (ls_status is null)   or (ls_status='') then
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Error: ZT is null...'||ls_flag;
             return;
          end if;
          if (ls_passwd is null)   or (ls_passwd='') then
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Error: MM is null...'||ls_flag;
             return;
          end if;
          if (ls_pagtype is null)   or (ls_pagtype='') then
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Error: JZ is null...'||ls_flag;
             return;
          end if;
          if (ls_call_word is null)   or (ls_call_word='') then
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Error: ZHY is null...'||ls_flag;
             return;
          end if;
          if (ls_repl_word is null)   or (ls_repl_word='') then
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Error: FTY is null...'||ls_flag;
             return;
          end if;
          if ls_status='1' then   --Activite
             ls_status :='A';
          elsif ls_status='2' then  --stop
             ls_status :='S';
          elsif ls_status ='3' then  --delete
             ls_status :='D';
          else
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Cust status flag is error...'||ls_flag;
             Return;
          end if;
          if ls_pagtype='1' then   --chinese
             ls_pagtype :='C';
          elsif ls_pagtype='2' then  --digital
             ls_pagtype :='E';
          else
             ai_respcode :='1';
             as_resptext :=ai_respcode||'Mobile type flag is error...'||ls_flag;
             Return;
          end if;  
                 
          open exist_flag(ls_gsmno);
          fetch exist_flag into ls_exist_status;
             if exist_flag%NOTFOUND then
                insert into sms_cust(gsm_no,status,passwd,mobile_type,call_word,repl_word,open_date,memo,com_id) values(ls_gsmno,ls_status,ls_passwd,ls_pagtype,ls_call_word,ls_repl_word,v_posttime,ls_memo, 'YDJ');
                commit;
                if SQLCODE=0 then
                   sp_sms_post_data(ls_gsmno,'W',v_code,v_text);
                   if v_code=0 then
                      ai_respcode :='2';     
                      ls_debug :='Open Succeedfully!';
                   else
                      ai_respcode :='1';
                      as_resptext :=ai_respcode||'call sp_sms_post_data fail,'||v_text||ls_flag;
                      Return;
                   end if;
                else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'insert sms_cust fail...'||ls_flag;
                   return;
                end if;
             else
                   sp_sms_post_data(ls_gsmno,'W',v_code,v_text);
/*                   if v_code=0 then
                      ai_respcode :='2';     
                      ls_debug :='Open Succeedfully!';
                   else
                      ai_respcode :='1';
                      as_resptext :=ai_respcode||'call sp_sms_post_data fail,'||v_text||ls_flag;
                      Return;
                   end if;*/
                ai_respcode :='2';
                as_resptext :=ai_respcode||'post_data ok'||ls_flag;
                Return;
             end if;
             
       elsif ls_type='MU' then  --modify cust info
           ls_status := RTRIM(LTRIM(SUBSTRB(as_instring,17,1)));
           ls_passwd := RTRIM(LTRIM(SUBSTRB(as_instring,18,6)));
           ls_pagtype := RTRIM(LTRIM(SUBSTRB(as_instring,24,1)));
           ls_call_word := RTRIM(LTRIM(SUBSTRB(as_instring,25,40)));
           ls_repl_word := RTRIM(LTRIM(SUBSTRB(as_instring,65,40)));
           ls_memo :=RTRIM(LTRIM(SUBSTRB(as_instring,105,40)));  

           open exist_flag(ls_gsmno);
           fetch exist_flag into ls_exist_status;
           if exist_flag%NOTFOUND then
                ai_respcode :='1';
                as_resptext :=ai_respcode||'Cust not exist,couldnot update...'||ls_flag;
                Return;
           else
                select status,passwd,mobile_type,call_word,repl_word,memo             
                into old_status,old_passwd,old_pagtype,old_call_word,old_repl_word,old_memo
                from sms_cust where gsm_no=ls_gsmno;
                if (ls_status is null ) or (ls_status='') then
                   ls_status :=old_status;
                elsif ls_status='1' then
                   ls_status :='A'; 
                elsif ls_status='2' then
                   ls_status :='S';      
                elsif ls_status ='3' then  --delete
                   ls_status :='D';
                else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'Cust status flag is error...'||ls_flag;
                   Return;
                end if;
                if (ls_pagtype is null) or (ls_pagtype='') then
                   ls_pagtype :=old_pagtype;
                elsif ls_pagtype='1' then   --chinese
                   ls_pagtype :='C';
                elsif ls_pagtype='2' then  --digital
                   ls_pagtype :='E';
                else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'Mobile type flag is error...'||ls_flag;
                   Return;
                 end if;                 
                 if (ls_passwd is null) or (ls_passwd='') then
                    ls_passwd :=old_passwd;
                 end if;
                 if (ls_call_word is null) or (ls_call_word='') then
                    ls_call_word :=old_call_word;
                 end if;
                 if (ls_repl_word is null) or (ls_repl_word='') then
                    ls_repl_word :=old_repl_word;
                 end if;
                 if (ls_memo is null) or (ls_memo='') then
                     ls_memo :=old_memo;
                 end if;       
                update sms_cust set status=ls_status,passwd=ls_passwd,mobile_type=ls_pagtype,call_word=ls_call_word,repl_word=ls_repl_word,memo=ls_memo where gsm_no=ls_gsmno;
                commit;
                if SQLCODE=0 then
                   sp_sms_post_data(ls_gsmno,'M',v_code,v_text);
                   if v_code=0 then
                      ai_respcode :='2';     
                      ls_debug :='Update Succeedfully!';
                   else
                      ai_respcode :='1';
                      as_resptext :=ai_respcode||'call sp_sms_post_data fail'||ls_flag;
                      Return;
                   end if;
                else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'Couldnot update sms_cust...'||ls_flag;
                   return;
                end if;
             end if;
        elsif ls_type='DU' then --delete cust
             open exist_flag(ls_gsmno);
             fetch exist_flag into ls_exist_status;
             if exist_flag%NOTFOUND then
                ai_respcode :='1';
                as_resptext :=ai_respcode||'Cust not exist,couldnot delete...'||ls_flag;
                Return;
             else
                delete sms_cust where gsm_no=ls_gsmno;
                commit;
                if SQLCODE=0 then
                   sp_sms_post_data(ls_gsmno,'D',v_code,v_text);
                   if v_code=0 then
                      ai_respcode :='2';
                      ls_debug :='Delete Succeedfully!';
                   else
                      ai_respcode :='1';
                      as_resptext :=ai_respcode||'call sp_sms_post_data fail'||v_text||ls_flag;
                      Return;
                   end if;
                else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'Couldnot delete sms_cust...'||ls_flag;
                   return;
                end if;
             end if;
	elsif ls_type='SM' then --send message
		ls_memo :=RTRIM(LTRIM(SUBSTRB(as_instring,105,40)));
		if ls_memo is null or ls_memo = ''	then
			ls_memo := '888';
		end if;
		open exist_flag(ls_gsmno);
		fetch exist_flag into ls_exist_status;
		if exist_flag%NOTFOUND then
 			ai_respcode :='1';
 			as_resptext :=ai_respcode||'Cust not exist';
 			Return;
		else
			sp_sms_send_info(ls_gsmno,ls_memo,v_code,v_text);
			ai_respcode :='2';
			ls_debug :='Send Message Succeedfully!';
		end if;
        else
                   ai_respcode :='1';
                   as_resptext :=ai_respcode||'Operate type is error...'||ls_flag;
                   Return;
          end if;
      as_resptext := ai_respcode||ls_debug||ls_flag;
      insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
      values(ls_gsmno,ls_type,'N',substrb(ls_debug,1,80),'BMS',sysdate);
      commit;
exception when OTHERS THEN
  ROLLBACK;
      ai_respcode :='1';
      ls_debug :='Oracle error'||SQLCODE;
      as_resptext := ai_respcode||ls_debug||ls_flag;
      insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
      values(ls_gsmno,ls_type,'N',substrb(as_instring,1,80),'BMS',sysdate);
      commit;
END sp_sms_transmit_data;
/
--@sp_sms_inquiry.sql
