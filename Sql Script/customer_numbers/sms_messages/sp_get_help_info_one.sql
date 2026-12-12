-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************************************
 * sp_get_help_info_one 提供帮助服务用,给出该客户定制的菜单,用户输入0000
 * in parm: gsmno,destno, out parm:  v_serviceid,v_feetype, v_feecode,
 * v_moflag,v_fee_usertype,v_reg_delivery,v_menu1,v_menu2,v_respcode
 * create by kevin 03/5/15
 * modify by :03/5/21 联通0000和移动00000处理一样，加入sp_cancel_service处理
 * 联通0000
 ************************************************************************** */
 Create or Replace procedure sp_get_help_info_one
 ( v_gsmno				 IN		VARCHAR2,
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
   ls_menu		varchar2(140);
   ls_desc    varchar2(30);
   ls_title   varchar2(60);
   ls_servicetype varchar2(10);
   ls_respcode   varchar2(3);
   ln_num      number;
   ls_menu1    varchar2(140);

   cursor c_zz(cur_port varchar2) is
     Select service_type,descript From m_service_port Where s_type='ZZ' and port_id=cur_port;
   Cursor c_yx(cur_gsmno varchar2) is
     Select service_type From m_action_log Where gsm_no=cur_gsmno and status='A';

 begin
      If v_destno in ('89598','8610') then
         sp_cancel_service(v_gsmno,'0',v_destno,'','00000',v_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
         if ls_respcode='0' then
            v_respcode :='0';
            Return;
         end if;
      End if;

      ln_num :=0;
      ls_menu  :='';
      ls_title :='回复QX+空格+代码如(QX TQ)，取消相应服务：';
      Open c_zz(v_destno);
      Loop
      Fetch c_zz Into ls_servicetype,ls_desc;
      EXIT WHEN c_zz%NOTFOUND;
           ls_menu :=ls_menu||ls_servicetype||' '||ls_desc||',';
           ln_num :=ln_num + 1;
      End loop;
      Close c_zz;

      Open c_yx(v_gsmno);
      Loop
      Fetch c_yx Into ls_servicetype;
      EXIT WHEN c_yx%NOTFOUND;
           select descript into ls_desc from g_service where service_type=ls_servicetype or alias=ls_servicetype;
           ls_menu :=ls_menu||ls_servicetype||' '||ls_desc||',';
           ln_num :=ln_num + 1;
      End loop;
      Close c_yx;
      sp_get_help_info('0000',v_destno,ls_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
      If ln_num>0 Then
        v_menu1 :=ls_title||substr(ls_menu,1,length(ls_menu)-1);  --去掉最后一个，
        v_menu2 :='*';
      Else
        select menu2 into v_menu2 from g_service_menu where service_type='00000' and
        port_id=v_destno;
        v_menu1 :='*';
      End if ;

/*
      sp_get_feeparm_action('0000','N',v_destno,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,ls_respcode);
      if ls_respcode !='0' then
         v_respcode :='-1';
         Return;
      end if;
*/
   v_respcode  :='0';
 Exception WHEN OTHERS THEN
     v_respcode :='-2';
 end;
/    