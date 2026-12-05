-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_dz_info 该过程完成用户取消定制或查询定制信息功能
 * 
 * in parm:gsm_no,act_code ,act_flag out parm:menu,respcode
 * create by kevin 2003/03/24
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_dz_info
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_actflag    IN   VARCHAR2,   --D 取消定制，G 取回定制信息
  v_menu       OUT  VARCHAR2,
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
    
    cursor	c_dzinfo(cur_gsmno varchar2) IS
    Select ser_type from xmisub where user_no=cur_gsmno;
    
 BEGIN
     ls_gsmno :=v_gsmno;
     ls_sertype :=v_actcode;
     If v_actflag='D' Then
        select count(*) into ln_num from xmisub where user_no=ls_gsmno and ser_type=ls_sertype;
        if ln_num > 0 then
           delete from xmisub where user_no=ls_gsmno and ser_type=ls_sertype;
           
           Insert into xmisub_log(subid,user_no,ser_type,ordertime)
           values(seq_xmisub.nextval,ls_gsmno,'QX '||ls_sertype,sysdate);
        else
           v_menu :='你没有定制该信息，取消失败';   
           v_respcode :='0';
           Return;
        end if;
        commit;
        begin
           Select descript into ls_desc from g_service where ser_type=ls_sertype;
        exception WHEN NO_DATA_FOUND THEN
           v_menu :='没有该类定制信息，取消失败';
           v_respcode :='0';
           Return;
        end;
        v_menu :='您已成功取消'||ls_desc;
        v_respcode :='0';
     Else
        open c_dzinfo(ls_gsmno);
        loop
          Fetch c_dzinfo into ls_sertype;
          EXIT WHEN c_dzinfo%NOTFOUND;
              select descript into ls_desc from g_service where ser_type=ls_sertype;
              ls_menu :=ls_menu ||' '||ls_desc;
        end loop;
        close c_dzinfo;
        if ltrim(rtrim(ls_menu))='' or ltrim(rtrim(ls_menu)) is null then
           v_menu :='您没有定制信息，欢迎您回复DZ到润迅信息服务平台。';
           v_respcode :='0';
        else
           v_menu :='您定制了'||ls_menu;
           v_respcode :='0';
        end if;
     End if;
    
     
 EXCEPTION WHEN OTHERS THEN
           Rollback;
           v_menu      :='*';
           v_respcode  :='-1'||SQLERRM;
           return;

 END;
/