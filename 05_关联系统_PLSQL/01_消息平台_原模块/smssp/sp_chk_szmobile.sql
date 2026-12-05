-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_chk_szmobile
(in_gsm_no varchar2,
 out_gsm_no out varchar2)
 is
 
t_count number(3); 
begin
  select count(*) into t_count from t_shenzhenmobile where 
    in_gsm_no >= bno and in_gsm_no <= eno;
  if t_count > 0 then
    out_gsm_no := in_gsm_no;
  else
    out_gsm_no := '0'||in_gsm_no;
  end if;      
end;
/
 