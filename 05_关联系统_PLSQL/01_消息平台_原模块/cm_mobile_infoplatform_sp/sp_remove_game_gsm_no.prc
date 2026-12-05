-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_remove_game_gsm_no --created by xuyongzhi@2003-10-13
(
 in_gsm_no     in varchar2,
 in_port_id    in varchar2,
 in_service_type in varchar2
)
is
ls_gsm_no     varchar2(21);
ls_port_id    varchar2(21);
ls_service_type  varchar2(21);
ls_temp        varchar2(150);
ls_temp_no     number;
ls_response_code  varchar2(10);
begin
ls_gsm_no :=ltrim(rtrim(in_gsm_no));
ls_port_id :=ltrim(rtrim(in_port_id));
ls_service_type :=ltrim(rtrim(UPPER(in_service_type)));
sp_cancel_service(ls_gsm_no,'1',ls_port_id,ls_service_type,'no use',ls_temp,ls_temp,ls_temp,ls_temp,ls_temp,ls_temp_no,ls_temp_no,ls_temp_no,ls_response_code);
commit;
end sp_remove_game_gsm_no;
/
