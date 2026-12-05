-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_get_help_yd
 ( v_ask				 IN		VARCHAR2,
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
   ls_actcode     varchar2(10);
   ls_menu     varchar2(140);
 begin
   if v_ask='1' then
      ls_actcode :='CMCCTEST';
      select menu1 into ls_menu from g_service_menu where service_type='CMCCTEST' and port_id=v_destno;
      v_menu1 :=ls_menu||substr(to_char(sysdate,'yyyy.mm.dd hh24:mi:ss'),6,2)||'ÔÂ'||substr(to_char(sysdate,'yyyy.mm.dd hh24:mi:ss'),9,2)||'ÈÕ'||substr(to_char(sysdate,'yyyy.mm.dd hh24:mi:ss'),12,5);
      v_menu2 :='*';
   elsif v_ask='2' then
      ls_actcode :='YWCX';
      select menu1 into ls_menu from g_service_menu where service_type='YWCX' and port_id=v_destno;
      v_menu1 :=ls_menu;
      v_menu2 :='*';
   end if;
   sp_get_feeparm_action(ls_actcode,'N',v_destno,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
   if ls_respcode !='0' then
      v_respcode :='-1';
      Return;
   end if;
   v_respcode  :='0';
 Exception WHEN OTHERS THEN
     v_respcode :='-2';
 end;
/
