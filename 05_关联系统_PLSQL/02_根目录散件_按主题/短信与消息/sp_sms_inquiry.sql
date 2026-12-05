-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* gsm中文秘书查询
 * create by kevin 99.3.18
 * last modify:
 */
--Extend gsm No to 15 byte and Id NO to 30 bytes

 CREATE OR REPLACE PROCEDURE sp_sms_inquiry
 (v_gsmno       IN  VARCHAR2,
  v_desc        OUT VARCHAR2)
  IS
    --ls_gsm_no      varchar2(11);
    ls_gsm_no      varchar2(15); 
    --Extend gsm no to 15 byte added by kooni at 99.5.25
    ls_status      varchar2(1);
    ls_passwd      varchar2(8);
    ls_pagtype     varchar2(1);
    ls_call_word   varchar2(40);
    ls_repl_word   varchar2(40);
    ls_memo        varchar2(40);
    ls_flag        varchar2(1) :='~';
    ls_desc        varchar2(250);
    ls_code        varchar2(1);
    
  BEGIN
    ls_gsm_no :=v_gsmno;
    ls_desc :='cust info not found';
    SELECT status,passwd,mobile_type,call_word,repl_word,memo
    INTO ls_status,ls_passwd,ls_pagtype,ls_call_word,ls_repl_word,ls_memo
    FROM sms_cust
    WHERE gsm_no=ls_gsm_no;
    if ls_status='A' then   --Activite
       ls_status :='1';
    elsif ls_status='S' then  --stop
       ls_status :='2';
    elsif ls_status ='D' then  --delete
       ls_status :='3';    
    end if;
    if ls_pagtype='C' then
       ls_pagtype :='1';
    else
       ls_pagtype :='2';      
    end if;   
    ls_code :='2';
    ls_desc :=ls_code||'inquiry successful'||ls_flag||ls_gsm_no||ls_flag||ls_status||ls_flag||ls_passwd||ls_flag||ls_pagtype||ls_flag||ls_call_word||ls_flag||ls_repl_word||ls_flag||ls_memo||ls_flag;
    v_desc :=ls_desc;
    insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
    values(ls_gsm_no,'n1','N',substrb(ls_desc,1,80),'BMS',sysdate);
    commit;
    
  EXCEPTION WHEN OTHERS THEN  
    ls_code :='1';
    v_desc :=ls_code||ls_desc||ls_flag;
    insert into sms_log(gsm_no,tran_type,flag,descript,sms_user,tran_date)
    values(ls_gsm_no,'n1','N',substrb(ls_desc,1,80),'BMS',sysdate);
    commit;
  END;
/