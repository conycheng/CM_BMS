-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *****************************************************
 * sp_update_smsswitch_info 该过程被前置机进程调用，
 * 更新数据用。
 * IN parm : sid ,sflag (00-success other fail) OUT parm: 00--success  others fail
 * create by kevin : 03/4/30
 * ************************************************* */

 create or replace procedure sp_update_smsswitch_info
 (v_sid             IN  varchar2,
  v_sflag						IN  varchar2,
  v_respcode				OUT varchar2
)
is
  ls_sendflag     varchar2(1);
begin
    if v_sflag='00' then
       ls_sendflag :='Y';
    else
       ls_sendflag :='E';
    end if;
    Update p_SmsSwitch Set sendflag=ls_sendflag Where sid=v_sid;
    Commit;
    v_respcode :='00';   --success
exception when OTHERS then
    Rollback;
    v_respcode :='-9';
end;
/  