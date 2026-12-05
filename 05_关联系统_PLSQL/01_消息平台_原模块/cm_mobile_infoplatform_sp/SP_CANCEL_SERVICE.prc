-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE "SP_CANCEL_SERVICE"
 ( v_gsmno           IN   VARCHAR2,
   v_flag            IN   VARCHAR2,
   v_destno					 IN   VARCHAR2,
   v_seleitem        IN   VARCHAR2,
   v_actcode         IN   VARCHAR2,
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
   ls_servicetype    varchar2(10);
   ls_actcode        varchar2(20);
   ls_desc           varchar2(20);
   ls_portid         varchar2(20);
   ls_nenu					 varchar2(140);
   ls_socketstr      varchar2(100);
   ln_splitflag      number(1);
   ls_comid          varchar2(5);
   ls_ipaddress         varchar2(30);
   ls_service        varchar2(10);
   ls_subservice     varchar2(10);
   ls_stype          varchar2(2);
   ln_moflag         number;
   ln_usertype       number;
   ln_delivery       number;
   ls_seleitem       varchar2(20);
   ln_num            number;
   ln_row            number;
   
   ls_c_gsmno       varchar2(20);
   ls_c_servicetype  varchar2(20);
   ls_c_serviceid    varchar2(20);
   ls_c_portid       varchar2(30);
   ls_c_respcode    varchar2(50);

   cursor c_zz(cur_port varchar2) is
     Select service_type,act_code,descript From m_service_port Where s_type='ZZ' and port_id=cur_port;
   Cursor c_yx(cur_gsmno varchar2) is
     Select service_type,port_id From m_action_log Where gsm_no=cur_gsmno and status='A';
 begin
   ln_num :=0;
   ls_seleitem :=upper(v_seleitem);
   
   If v_flag = '0' Then  -- 0 is cancel all service
      
      --add by cony 2003.09.19
      Insert into m_moinfo(info_id,service_type,content,source_no,dest_no,due_flag,opr_date)
      Values(seq_infoid.nextval,'0000','00000',v_gsmno,v_gsmno,'N',sysdate);
      --end by add
        
      Open c_zz(v_destno);
      Loop
      Fetch c_zz Into ls_servicetype,ls_actcode,ls_desc;
      EXIT WHEN c_zz%NOTFOUND;
        Insert into m_moinfo(info_id,service_type,content,source_no,dest_no,due_flag,opr_date)
        Values(seq_infoid.nextval,'0000',ls_actcode,v_gsmno,v_gsmno,'N',sysdate);
        ln_num :=ln_num+1;
      End loop;
      Close c_zz;
      Commit;
      ls_servicetype :='';
      Open c_yx(v_gsmno);
      Loop
      Fetch c_yx Into ls_servicetype,ls_portid;
      EXIT WHEN c_yx%NOTFOUND;
        if (ls_servicetype is not null) or ls_servicetype <>'' then
           Select split_flag into ln_splitflag From g_service Where service_type=ls_servicetype or alias=ls_servicetype;
           if ln_splitflag>0 then
              ls_service :=Rtrim(substrb(ls_servicetype,1,length(ls_servicetype)-ln_splitflag));
              ls_subservice :=substrb(ls_servicetype,length(ls_servicetype)-ln_splitflag + 1,ln_splitflag);
           else
              ls_service :=ls_servicetype;
              ls_subservice :=ls_servicetype;
           end if;

           Select m.company_id,m.ipaddress,m.portid Into ls_comid,ls_ipaddress,ls_portid
           From g_gamecompany m,g_subservice g
           Where g.company_id=m.company_id and g.service_type=ls_service and g.sub_service=ls_subservice;

           ls_socketstr :=RPAD(v_gsmno,15)||RPAD(v_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',50);
           Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
           Values(seq_cancelid.nextval,v_gsmno,v_destno,ls_comid,ls_socketstr,ls_ipaddress,ls_portid,'N',sysdate);

           --add by cony for 用户计费信息 at 2003-08-14
           --cancel all service
           Select gsm_no,service_type,service_id,port_id
           into ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid
           from m_action_log 
           where gsm_no=v_gsmno and service_type=ls_servicetype;
           
           begin
                  sp_cancel_fee_user(ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid,ls_c_respcode);
                    --insert into m_fee_user(create_time,memo) values(sysdate,ls_c_respcode);
           --        if ls_c_respcode <> '0' then
           --            v_menu1 :='*';
           --         end if;
           --      end if;
           end; 
           --end by cony 
             
           Insert into m_action_cancel(gsm_no,service_type,service_id,port_id,tran_date,status,modify_date)
           Select gsm_no,service_type,service_id,port_id,tran_date,'S',sysdate from m_action_log where gsm_no=v_gsmno and service_type=ls_servicetype;
           delete from m_action_log where gsm_no=v_gsmno and service_type=ls_servicetype;
           ln_num :=ln_num+1;

        end if;
      End loop;
      Close c_yx;
      commit;
      sp_get_help_info(v_actcode,v_destno,v_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,v_respcode);
      if v_respcode='0' and ln_num>0 then
         v_menu2 :='*';
      end if;
      if v_respcode='0' and ln_num<1 then
         v_menu1 :='*';
      end if;

   Else                  -- cancel one service
     ln_num :=0;
     begin
     Select service_type,act_code,descript,s_type into ls_servicetype,ls_actcode,ls_desc,ls_stype
     From m_service_port Where service_type=ls_seleitem and port_id=v_destno;
     if ls_stype='ZZ' then
        Insert into m_moinfo(info_id,service_type,content,source_no,dest_no,due_flag,opr_date)
        Values(seq_infoid.nextval,'0000',ls_actcode,v_gsmno,v_gsmno,'N',sysdate);

        ln_num :=ln_num + 1;
     end if;
     exception WHEN NO_DATA_FOUND THEN  --游戏业务
           select count(*) into ln_row from m_action_log where gsm_no=v_gsmno and service_type=ls_seleitem;
           if ln_row<1 then   --该用户没定
               sp_get_help_info(v_actcode,v_destno,v_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,v_respcode);
               if v_respcode='0' then
                  v_menu1 :='*';
               end if;
               Return;
           end if;
           Select service_type,split_flag into ls_servicetype,ln_splitflag From g_service Where service_type=ls_seleitem or alias=ls_seleitem;
           if ln_splitflag>0 then
              ls_service :=Rtrim(substrb(ls_servicetype,1,length(ls_servicetype)-ln_splitflag));
              ls_subservice :=substrb(ls_servicetype,length(ls_servicetype)-ln_splitflag + 1,ln_splitflag);
           else
              ls_service :=ls_servicetype;
              ls_subservice :=ls_servicetype;
           end if;

           Select m.company_id,m.ipaddress,m.portid Into ls_comid,ls_ipaddress,ls_portid
           From g_gamecompany m,g_subservice g
           Where g.company_id=m.company_id and g.service_type=ls_service and g.sub_service=ls_subservice;

           --ls_socketstr :=RPAD(v_gsmno,15)||RPAD(v_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',50);
           --Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
           --Values(seq_cancelid.nextval,v_gsmno,v_destno,ls_comid,ls_socketstr,ls_ipaddress,ls_portid,'N',sysdate);

           --add by cony for 用户计费信息 at 2003-08-14
           --cancel one service
           Select gsm_no,service_type,service_id,port_id
           into ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid
           from m_action_log 
           where gsm_no=v_gsmno and service_type=ls_servicetype;
           
           ls_socketstr :=RPAD(v_gsmno,15)||RPAD(ls_c_portid,10)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',50);
           Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
           Values(seq_cancelid.nextval,v_gsmno,ls_c_portid,ls_comid,ls_socketstr,ls_ipaddress,ls_portid,'N',sysdate);

           begin
                  sp_cancel_fee_user(ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid,ls_c_respcode);
                    --insert into m_fee_user(create_time,memo) values(sysdate,ls_c_respcode);
           --        if ls_c_respcode <> '0' then
           --            v_menu1 :='*';
           --         end if;
           --      end if;
           end; 
           --end by cony 
           
           Insert into m_action_cancel(gsm_no,service_type,service_id,port_id,tran_date,status,modify_date)
           Select gsm_no,service_type,service_id,port_id,tran_date,'S',sysdate from m_action_log where gsm_no=v_gsmno and service_type=ls_servicetype;
           delete from m_action_log where gsm_no=v_gsmno and service_type=ls_servicetype;

           ln_num :=ln_num + 1;

     end;
     commit;
      sp_get_help_info(v_actcode,v_destno,v_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,v_respcode);
      if v_respcode='0' and ln_num>0 then
         v_menu2 :='*';
      end if;
      if v_respcode='0' and ln_num<1 then
         v_menu1 :='*';
      end if;

   End if;
 exception WHEN OTHERS THEN
      sp_get_help_info(v_actcode,v_destno,v_menu1,v_menu2,v_serviceid,v_feetype,v_feecode,v_moflag,v_fee_usertype,v_reg_delivery,v_respcode);
      if v_respcode='0' then
         v_menu1 :='*';
      end if;
end;
/
