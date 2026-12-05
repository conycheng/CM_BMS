-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_check_input 该过程给sp_get_game_info调用，完成
 * 用户操作输入的容错性检查
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,,service_type,fee_type,fee_code,respcode
 * create by kevin 2002/12/16
 * modify by kevin 2003/3/26  支持上行LOG功能 sp_mot_log
 * modify by kevin 2003/4/29 new parm sertype,feetype,feecode
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_check_input
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_portid     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_sertype			OUT  VARCHAR2,
  v_feetype			OUT VARCHAR2,
  v_feecode			OUT VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ln_num1     number;
    ln_num2  number;
    ln_num3  number;
    ls_gsmno varchar2(11);
    ls_servicetype	varchar2(10);
    ls_subtype		varchar2(10);
    ls_actcode		varchar2(10);
    ls_sertype		varchar2(10);
    ls_outcode		varchar2(3);
    ln_moflag			number;
    ln_feeusertype number;
    ln_delivery    number;
    ls_respcode    varchar2(10);
    ls_recvcode    varchar2(100);
    ls_menu2       varchar2(140);




 BEGIN
     ls_gsmno :=v_gsmno;
     ls_recvcode := upper(v_actcode);

     if (substr(upper(v_actcode),1,4)) in ('YX A','YX B','YX C','YX D','YX E','YX F') then
        sp_get_help_info('ERR',v_portid,v_menu,ls_menu2,v_sertype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
        if ls_respcode='0' then
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
        end if;
        return;
     end if;
     begin
     select service_type,sub_service into ls_servicetype,ls_subtype from g_receiveinfo where user_no=ls_gsmno;
     if (ls_servicetype<>'' and ls_subtype<>'') or ((ls_servicetype is not null) and (ls_subtype is not null)) then
        ls_actcode	:=ls_subtype;
     elsif (ls_servicetype<>'' and ls_subtype='') or ((ls_servicetype is not null) and (ls_subtype is null)) then
        ls_actcode	:=ls_servicetype;
     else
        ls_actcode	:=v_actcode;
     end if;
        begin
           select ser_type into ls_sertype from g_service where service_type=ls_recvcode or alias=ls_recvcode;
           ls_actcode :=ls_recvcode;
        exception WHEN NO_DATA_FOUND then  --操作码不存在
              ln_num1 :=1;
        end ;
           sp_get_feeparm_action(ls_actcode,'N',v_portid,v_sertype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
           sp_mot_log('cmims','MO',v_portid,ls_gsmno,ls_actcode,v_actcode,ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               return;

           end if;
/*
        exception WHEN NO_DATA_FOUND then  --操作码不存在
           sp_mot_log('cmims','MO',v_portid,ls_gsmno,ls_actcode,v_actcode,ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               v_sertype  :='YX';
               v_feetype  :='02';
               v_feecode  :='20';

               return;

           end if;
        end;
*/
     exception WHEN NO_DATA_FOUND then  --the first play game

        begin
           select ser_type into ls_sertype from g_service where service_type=ls_recvcode or alias=ls_recvcode;
           ls_actcode :=ls_recvcode;
        exception WHEN NO_DATA_FOUND then  --操作码不存在
              ln_num1 :=1;
        end ;
        sp_get_feeparm_action(v_actcode,'N',v_portid,v_sertype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
        sp_mot_log('cmims','MO',v_portid,ls_gsmno,v_actcode,'',ls_outcode);
           if ls_outcode='0' then
               v_menu      :='*';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               return;
           end if;
 /*
        exception when NO_DATA_FOUND then  --操作码不正确
               select menu into v_menu from g_service where service_type='ERR';
               sp_mot_log('cmims','MO',v_portid,ls_gsmno,v_actcode,'',ls_outcode);
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               v_sertype  :='YX';
               v_feetype  :='02';
               v_feecode  :='20';

               return;
        end;
*/
     end;  --no data found's end


 EXCEPTION WHEN OTHERS THEN
        sp_get_help_info('ERR',v_portid,v_menu,ls_menu2,v_sertype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
        if ls_respcode='0' then
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
        end if;
        return;
 END;
--@sp_get_game_info;
/