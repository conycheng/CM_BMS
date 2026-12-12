-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ********************************************
 * sp_get_sh_info  该过程给SH.svc用，记录用户
 * 是否包月信息，返回socketstr
 * create by kevin  2003/6/18
 * **************************************** */
 create or replace procedure sp_get_sh_info
 (v_gsmno      in varchar2,
  v_destno     in varchar2,
  v_gamecode   in varchar2,
  v_actcode    in varchar2,
  v_socketstr  OUT varchar2,
  v_respcode   OUT varchar2
  )
  is
   ls_respcode   varchar2(2);
   ls_actcode    varchar2(100);
   ls_gamecode   varchar2(10);
  begin
   ls_gamecode :=upper(v_gamecode);
   ls_actcode :=upper(v_actcode);
   sp_mot_log('cmims','MO',v_destno,v_gsmno,ls_gamecode,ls_actcode,ls_respcode);
   if ls_respcode='0' then
      if (ls_actcode ='' or ls_actcode is null) then
          v_socketstr  :=RPAD(v_gsmno,15)||RPAD(v_destno,10)||RPAD(ls_gamecode,5)||RPAD(' ',50);
      else
          v_socketstr  :=RPAD(v_gsmno,15)||RPAD(v_destno,10)||RPAD(ls_gamecode,5)||RPAD(ls_actcode,50);

      end if;
      v_respcode :='0';
   else
      v_respcode :='-1';
      v_socketstr:='*';
   end if;
  exception WHEN OTHERS THEN
      v_respcode :='-1';
      v_socketstr:='*';
  end;
/  