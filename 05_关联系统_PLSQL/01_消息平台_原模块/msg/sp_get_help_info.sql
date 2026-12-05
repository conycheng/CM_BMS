-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************************************
 * sp_get_help_info 提供帮助服务用
 * in parm: act_code,destno, out parm:  v_serviceid,v_feetype, v_feecode,
 * v_moflag,v_fee_usertype,v_reg_delivery,v_menu1,v_menu2,v_respcode
 * create by kevin 03/5/15
 * modify by :
 ************************************************************************** */
 Create or Replace procedure sp_get_help_info
 ( v_actcode				 IN		VARCHAR2,
   v_destno					 IN   VARCHAR2,
   v_menu1		       OUT  VARCHAR2,
   v_menu2           OUT  VARCHAR2,
   v_serviceid       OUT  VARCHAR2,
   v_feetype         OUT  VARCHAR2,
   v_feecode         OUT  VARCHAR2,
   v_moflag	         OUT  NUMBER,
   v_fee_usertype    OUT  NUMBER,
   v_reg_delivery    OUT  NUMBER,
   v_respcode        OUT  VARCHAR2
 )
 is
   ls_menuflag		varchar2(1);
   ls_respcode    varchar2(10);
   ls_servicetype varchar2(10);
 begin
   Select service_type,memu_flag,nvl(menu,'*')  Into ls_servicetype,ls_menuflag,v_menu1 From g_service Where service_type=v_actcode or alias=v_actcode;
   if ls_menuflag='S' then
      Select menu1,nvl(menu2,'*') Into v_menu1,v_menu2 From g_service_menu where service_type=ls_servicetype and port_id=v_destno;
   else
      v_menu2 :='*';
   end if;
   sp_get_feeparm_action(v_actcode,'N',v_destno,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
   if ls_respcode !='0' then
      v_respcode :='-1';
      Return;
   end if;
   if v_destno='8610' then
      v_serviceid :='PSW';
   elsif v_destno='89598' then
      v_serviceid :='mmsq';
   end if;
   v_respcode  :='0';
 Exception WHEN OTHERS THEN
     v_respcode :='-2';
 end;
/    