-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_update_motlog_CG
(
 in_vsp_id       in    varchar2,
 in_mobile_no    in    varchar2,
 in_dst_no       in    varchar2,
 in_game_code    in    varchar2,
 in_action_code  in    varchar2,
 out_response     out   varchar2
)
is
ls_vsp_id    varchar2(20);
ls_mobile_no  varchar2(20);
ls_port_id     varchar2(20);
ls_game_code  varchar2(20);
ls_action_code varchar2(20);
ls_response    varchar2(1);
ls_temp        varchar2(150);
ls_temp_no     number;
ls_response_code  varchar2(5);
begin
 ls_action_code :=ltrim(rtrim(in_action_code));
 ls_vsp_id      :=ltrim(rtrim(in_vsp_id));
 ls_mobile_no   :=ltrim(rtrim(in_mobile_no));
 ls_port_id      :=ltrim(rtrim(in_dst_no));
 ls_game_code   :=ltrim(rtrim(in_game_code));

 if ls_action_code ='0000' then  --开始处理取消服务的情况
     ls_action_code  := ls_game_code;
     dbms_output.put_line('enter leave forever');
     sp_mot_log(ls_vsp_id,'MO',ls_port_id,ls_mobile_no,ls_game_code,'0000',ls_response_code);
     sp_cancel_service(ls_mobile_no,'1',ls_port_id,ls_game_code,ls_action_code,ls_temp,ls_temp,ls_temp,ls_temp,ls_temp,ls_temp_no,ls_temp_no,ls_temp_no,ls_response_code);

 else
      dbms_output.put_line('add into m_motlog');
      sp_mot_log(ls_vsp_id,'MO',ls_port_id,ls_mobile_no,ls_game_code,ls_action_code,ls_response_code);

  end if;
 commit;
 out_response :=ls_response_code;
return;
end sp_update_motlog_CG;
/
