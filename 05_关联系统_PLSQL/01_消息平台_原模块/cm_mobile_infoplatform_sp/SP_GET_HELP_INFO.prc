-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE "SP_GET_HELP_INFO"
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
 begin
   Select memu_flag,nvl(menu,'*')  Into ls_menuflag,v_menu1 From g_service Where service_type=v_actcode or alias=v_actcode;
   if ls_menuflag='S' then
      Select menu1,nvl(menu2,'*') Into v_menu1,v_menu2 From g_service_menu where service_type=v_actcode and port_id=v_destno;
   else
      v_menu2 :='*';
   end if;
   sp_get_feeparm_action(v_actcode,'N',v_destno,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
   if ls_respcode !='0' then
      v_respcode :='-1';
      Return;
   end if;
 
   v_respcode  :='0';
 Exception WHEN OTHERS THEN
     v_respcode :='-2';
 end;
/
