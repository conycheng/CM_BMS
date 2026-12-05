-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*****************************************
  * 该过程被119.237的timer.ini进程调用；
  * 完成数据库中过时天气信息删除功能（7天以前的信息）；
  * create by kevin 2002.6.7
  ********************************************/

Create Or Replace Procedure sp_del_xminfo

IS
	
BEGIN
       Delete from xmiinfor where trunc(sysdate) - trunc(intime)>6 and sendflag='1';
       Commit;
EXCEPTION WHEN OTHERS THEN
       ROLLBACK;
    
END sp_del_xminfo;
/