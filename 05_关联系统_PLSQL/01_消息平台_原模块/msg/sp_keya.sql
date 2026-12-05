-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_special_info 该过程给sp_get_game_info调用，完成
 * 用户操作特殊游戏时使用
 * in parm:gsm_no,flag,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2003/03/03
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_keya
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_destno     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ls_gsmno varchar2(11);
    ls_menu  varchar2(200);
    ls_actcode varchar2(10);  --游戏代码
    ls_content varchar2(100); --用户输入内容
    ls_sendmsg varchar2(1000);
    ls_msg     varchar2(100);
    ls_id      varchar2(2);
    ls_flag  varchar2(1);
    ln_row     number;
    ln_num     number;
    ln_pos     number;
    ls_inp1    varchar2(100);
    ls_inp2    varchar2(100);
    ls_item    varchar2(20);
    ls_endflag varchar2(1);
 
    
    
    
 BEGIN
     ls_gsmno :=v_gsmno;

     ls_actcode :=v_actcode;

     
     IF upper(ls_actcode) = 'KEY' THEN
           v_socketstr :='*';
           v_menu      :='欢迎来到润迅游戏中心!A.水果占卜（0.5元/条）B.情场锦囊（5元/月）C星座情人（6元/月）D四次婆（8元/月）E决斗（0.1元/条）';
           v_respcode  :='0';
           v_comid     :='*';
           return;
     
     ELSIF upper(ls_actcode)='A' Then
        sp_get_special_info(ls_gsmno,'N','I',ls_actcode,v_socketstr,v_menu,v_comid,v_respcode);
        if v_respcode='0' then
           return;     
        end if;
     ELSE
        sp_get_special_info(ls_gsmno,'O','I',ls_actcode,v_socketstr,v_menu,v_comid,v_respcode);
        if v_respcode='0' then
           return;     
        end if;
     
     END IF;
     
    
     
 EXCEPTION WHEN OTHERS THEN
 
           v_socketstr :='*';
           v_menu      :='*';
           v_respcode  :='-1'||SQLERRM;
           v_comid     :='*';
           return;

 END;
/
