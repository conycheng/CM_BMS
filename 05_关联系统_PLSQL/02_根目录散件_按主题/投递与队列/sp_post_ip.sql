-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
* 
* sp_post_ip
* modify by: Daniel 2000.09.06
***********************************************/

CREATE OR REPLACE PROCEDURE sp_post_ip
(  
      as_stnid          IN  VARCHAR2, 
      as_pageno         IN  VARCHAR2, 
      as_modify_type    IN  VARCHAR2, 
      as_modify_content IN  VARCHAR2, 
      as_userid         IN  postdata.operator%TYPE, 
      ai_respcode       OUT NUMBER, 
      as_resptext       OUT VARCHAR2 
) IS
 
post_sysid        VARCHAR2(2); 
post_actcode      postdata.actcode%TYPE; 
post_operator     postdata.operator%TYPE; 
post_pagerid      postdata.pagerid%TYPE; 
post_content      postdata.content%TYPE; 
post_cont_out     postdata.content%TYPE; 
post_respcode     VARCHAR2(2); 
post_resp_out     VARCHAR2(2); 
li_respcode       NUMBER; 
li_count          NUMBER; 
j                 NUMBER; 
ls_def_chn        VARCHAR2(8); 
lc_flag           VARCHAR2(1); 
ls_status         VARCHAR2(1); 
ls_instr          VARCHAR2(50);
ls_modify_content VARCHAR2(1); 
li_resend         NUMBER(1); 
ls_capcode        VARCHAR2(10); 
li_cap_respcode   NUMBER; 
ls_cap_resptext   VARCHAR2(100); 
ls_debug          VARCHAR2(100); 

ls_stnid          VARCHAR2(4); 
ls_pageno         VARCHAR2(8); 
ls_stratus_stnid  VARCHAR2(40); 
ls_stnid_resptext VARCHAR2(100); 
li_stnid_respcode NUMBER; 
ls_temp           VARCHAR2(100); 
ls_channels       VARCHAR2(256); 
ls_stntype        varchar2(2);
 
BEGIN 

  ls_stnid := as_stnid; 
  ls_pageno := as_pageno; 

  dbms_output.put_line('1'); 

  li_resend := 0;
 
  sp_stnid(ls_stnid, ls_pageno,post_pagerid, ls_temp, post_sysid, ls_stntype, 
           ls_stnid_resptext, li_stnid_respcode); 
  if li_stnid_respcode <> 0 then 
     ai_respcode := li_stnid_respcode; 
     as_resptext := ls_stnid_resptext; 
     return; 
  end if;
 
  post_actcode := 'M'; 
  post_operator := SubStr(as_userid, 1, 8);
 
  dbms_output.put_line(post_operator); 

  if as_modify_type = '6' then -- modify NetworkAccess 
   -- daniel 2000.07.28 
    post_content := RPAD('$', 485, '$') || '06' || RPAD('$', 51, '$'); 
  else 
    ai_respcode := -999; 
    as_resptext := 'Invalid modify_type: ' || as_modify_type; 
    return; 
  end if;
  
  dbms_output.put_line('2'); 

  post_cont_out := '  '; 
  if as_userid = 'NOWAIT' then 
    post_respcode := '-1'; 
  else 
    post_respcode := '  '; 
  end if; 
  post_resp_out := '  '; 

  <<LAB_RESEND>> 
-- call procedure now! 
  post_tran ( 
   post_sysid, 
   post_actcode, 
   post_pagerid, 
   post_operator, 
   post_content, 
   post_respcode, 
   post_cont_out, 
   post_resp_out 
  ); 

  if post_resp_out = '00' then 
    as_resptext := 'OK'; 
  elsif post_resp_out = '-3' then 
    as_resptext := '传输线路有问题, 超时出错. 请尽快通知维护人员!'; 
  elsif li_resend = 0 and (post_resp_out = '30' or post_resp_out = '43') then 
    li_resend := 1; 
    sp_build_async_data(ls_stnid, ls_pageno, 'M', li_respcode, post_content); 
    if li_respcode <> 0 then 
      ai_respcode := li_respcode; 
      as_resptext := 'Call sp_build_async_data fail, return: ' || post_content; 
      return; 
    end if; 
    post_cont_out := '  '; 
    post_respcode := '  '; 
    post_resp_out := '  '; 
    goto LAB_RESEND; 
  elsif post_resp_out = '10' then
    sp_post_write(ls_stnid, ls_pageno, 'WAIT', li_respcode, post_content); 
    ai_respcode := li_respcode; 
    as_resptext := 'Record not found, force to call sp_post_write, return: ' || post_content; 
    return; 
  end if; 
  ai_respcode := TO_NUMBER(post_resp_out); 
END;
/
show errors

