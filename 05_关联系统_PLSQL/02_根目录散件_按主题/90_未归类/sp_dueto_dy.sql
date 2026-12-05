-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_dueto_dy 该过程给sp_get_game_info调用，完成
 * 用户操作输入订阅信息时用
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2003/03/03
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_dueto_dy
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ls_gsmno varchar2(11);
    ls_menu  varchar2(200);
    ls_sertype varchar2(6);
    ln_row     number;
    ln_num     number;
    ls_cityid varchar2(7);
    ls_desc   varchar2(20);
    

 BEGIN
     ls_gsmno :=v_gsmno;
     select menu ,ser_type,descript into ls_menu,ls_sertype,ls_desc from g_service 
     where service_type=v_actcode;

     begin
     if substr(ls_gsmno,1,2) <> '13' then
        select city_id into ls_cityid from xmi_userno where gsm_no=substr(ls_gsmno,1,2);
     else
        v_socketstr   :='*';
        v_menu        :='目前该业务只开通给珠海小灵通用户使用，谢谢。';
        v_comid       :='*';
        v_respcode    :='0';
        Return;
        --select city_id into ls_cityid from xmi_userno where gsm_no=substr(ls_gsmno,1,7);
     end if;
     exception when NO_DATA_FOUND then
         ls_cityid :='SZ';
     end ;
     if ls_menu<>'' or ls_menu is not null then
        v_socketstr   :='*';
        v_menu        :=ls_menu;
        v_comid       :='*';
        v_respcode    :='0';
     else
        select count(*) into ln_num from xmiuser where user_no=ls_gsmno;
        if ln_num = 0 then
           Insert into xmiuser(user_no,opendate,status,city_id,user_id)
           Values(ls_gsmno,sysdate,'A',ls_cityid,'MO');
           
           Insert into xmisub(subid,user_no,ser_type,ordertime)
           values(seq_xmisub.nextval,ls_gsmno,ls_sertype,sysdate);

           Insert into xmisub_log(subid,user_no,ser_type,ordertime)
           values(seq_xmisub.nextval,ls_gsmno,ls_sertype,sysdate);
           
           v_socketstr   :='*';
           v_menu        :='您定制的'||ls_desc||'已成功。';
           v_comid       :='*';
           v_respcode    :='0';
            
        else
           select count(*) into ln_row from xmisub where user_no=ls_gsmno 
           and ser_type=ls_sertype;
           if ln_row = 0 then 
              Insert into xmisub(subid,user_no,ser_type,ordertime)
              values(seq_xmisub.nextval,ls_gsmno,ls_sertype,sysdate);

              Insert into xmisub_log(subid,user_no,ser_type,ordertime)
              values(seq_xmisub.nextval,ls_gsmno,ls_sertype,sysdate);
              
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               v_menu     :='您定制的'||ls_desc||'已成功。';
            else
              
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               v_menu     :='您已经定制过该类信息,输入DZ进入润迅信息订阅中心。';

            end if;
         end if;
     end if;
     commit;
     
 EXCEPTION WHEN OTHERS THEN
           Rollback;
           v_socketstr :='*';
           v_menu      :='*';
           v_respcode  :='-1'||SQLERRM;
           v_comid     :='*';
           return;

 END;
/
