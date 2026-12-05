-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_check_input 该过程给sp_get_game_info调用，完成
 * 用户操作输入的容错性检查
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/12/16
 * modify by kevin 2003/3/26  支持上行LOG功能 sp_mot_log
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_check_input
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_portid     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS
           
    ln_num1     number;
    ln_num2  number;
    ln_num3  number;
    ls_gsmno varchar2(11);
    ls_servicetype	varchar2(6);
    ls_subtype		varchar2(6);
    ls_actcode		varchar2(10);
    ls_sertype		varchar2(6);
    ls_outcode		varchar2(3);
    
    

 BEGIN
     ls_gsmno :=v_gsmno;
     begin
     select service_type,sub_service into ls_servicetype,ls_subtype from g_receiveinfo where user_no=ls_gsmno;
     if (ls_servicetype<>'' and ls_subtype<>'') or ((ls_servicetype is not null) and (ls_subtype is not null)) then
        ls_actcode	:=ls_servicetype;
     elsif (ls_servicetype<>'' and ls_subtype='') or ((ls_servicetype is not null) and (ls_subtype is null)) then
        ls_actcode	:=ls_servicetype;
     else
        ls_actcode	:=v_actcode;
     end if;
        begin
           select ser_type into ls_sertype from g_service where service_type=ls_actcode;
           sp_mot_log('cmims','MO',v_portid,ls_gsmno,ls_actcode,v_actcode,ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               return;

           end if;
        exception WHEN NO_DATA_FOUND then  --操作码不存在
           sp_mot_log('cmims','MO',v_portid,ls_gsmno,ls_actcode,v_actcode,ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               return;

           end if;
        end;
     
     exception WHEN NO_DATA_FOUND then  --the first play game
        begin
           select ser_type into ls_sertype from g_service where service_type=V_actcode;
           sp_mot_log('cmims','MO',v_portid,ls_gsmno,v_actcode,'',ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               return;
           end if;
        exception when NO_DATA_FOUND then  --操作码不正确
               select menu into v_menu from g_service where service_type='ERR';
               sp_mot_log('cmims','MO',v_portid,ls_gsmno,v_actcode,'',ls_outcode);
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               return;                
        end;
     end;

     
 EXCEPTION WHEN OTHERS THEN
               v_menu      :='系统忙，谢谢光临。';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               return;

 END;
/ 
@sp_get_game_info; 
