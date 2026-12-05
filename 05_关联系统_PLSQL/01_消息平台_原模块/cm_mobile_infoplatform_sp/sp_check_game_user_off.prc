-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_check_game_user_off --用于执行了sp_check_game_user_on后把m_abandoned_gsm_no里面的数据清掉。
is
begin
   set transaction use rollback segment r_large;
   delete from m_abandoned_gsm_no;
  commit;
  return;
exception when others then
 rollback;
 return;
end sp_check_game_user_off;
/
