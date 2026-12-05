-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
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
