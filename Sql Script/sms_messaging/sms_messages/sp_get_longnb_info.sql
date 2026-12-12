-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ********************************************
 * sp_get_longnb_info  该过程给用于长号的SVC调用，记录用户
 * 是否包月信息，返回socketstr，ip,port ETC
 * create by kevin  2003/6/18
 * **************************************** */
 create or replace procedure sp_get_longnb_info
 (v_gsmno      in varchar2,
  v_destno     in varchar2,
  v_gamecode   in varchar2,
  v_actcode    in varchar2,
  v_socketstr  OUT varchar2,
  v_ipaddress  OUT varchar2,
  v_portid     OUT varchar2,
  v_comid      OUT varchar2,
  v_respcode   OUT varchar2
  )
  is
   ls_respcode   varchar2(2);
   ls_actcode    varchar2(100);
   ls_gamecode   varchar2(10);
   ls_servicetype varchar2(20);
   ls_longnb   varchar2(20);
   ls_destno   varchar2(10);
   ln_temp     number;

  begin
   ls_gamecode :=upper(v_gamecode);
   ls_actcode :=upper(v_actcode);
   ls_destno  :=v_destno;
   select service_type into ls_servicetype from g_service where
   service_type =ls_gamecode or alias=ls_gamecode;
   --kevin+ 03/07/10 for longnb
   begin
      Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
      service_type=ls_servicetype and port_id=ls_destno;
   exception when NO_DATA_FOUND then
      ln_temp := 0;    --不处理
   end;
   --end+
   select g.ipaddress,g.portid,s.company_id into v_ipaddress,v_portid,v_comid
   from g_subservice s,g_gamecompany g
   where g.company_id = s.company_id and s.sub_service=substr(ls_servicetype,3,1)
   and s.service_type=substr(ls_servicetype,1,2);
   if ls_longnb<>'*' then
      ls_destno :=ls_longnb;
   end if;
   sp_mot_log('cmims','MO',ls_destno,v_gsmno,ls_servicetype,ls_actcode,ls_respcode);
   if ls_respcode='0' then
      if (ls_actcode = ls_gamecode) then  --first play a game
          v_socketstr  :=RPAD(v_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_servicetype,5)||RPAD(' ',50);
      else
          v_socketstr  :=RPAD(v_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_servicetype,5)||RPAD(ls_actcode,50);

      end if;
      v_respcode :='0';
   else
      v_respcode :='-1';
      v_socketstr:='*';
      v_ipaddress:='*';
      v_portid   :='*';
   end if;
  exception WHEN OTHERS THEN
      v_respcode :='-1';
      v_socketstr:='*';
  end;
/  