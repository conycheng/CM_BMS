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
 begin
     delete from xmiinfor where intime < sysdate - 8;
     delete from m_moinfo where opr_date < sysdate -8;
     commit;
 Exception WHEN OTHERS THEN
     rollback;
 end;
/