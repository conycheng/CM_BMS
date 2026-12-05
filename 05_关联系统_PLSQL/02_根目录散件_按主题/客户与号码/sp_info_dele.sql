-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* **********************************************
 * 该进程用于清除天气预报和手机上行信息的过期内容，
 * 方法：删除7天以前的内容
 * sp_info_delete
 * create by kevin 2002-9-12
 * modify by
 * ******************************************** */

 Create or Replace Procedure sp_info_delete
 is

    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);
 begin
     delete from xmiinfor where intime < sysdate - 8;
     delete from m_moinfo where opr_date < sysdate -8;
     commit;
 Exception WHEN OTHERS THEN
		n_sqlcode := sqlcode;
  	v_errtext := sqlerrm;
  	rollback;
  	insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  	values
    ('sp_info_delete',n_sqlcode,v_errtext,sysdate);
  	commit;

 end;
/