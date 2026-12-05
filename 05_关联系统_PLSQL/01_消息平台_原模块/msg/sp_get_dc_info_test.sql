-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_dc_info 该过程给default.svc调用，完成
 * 用户操作记录以及返回所需要的数据
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/12/16
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_get_dc_info_test
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_menu1      OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
IS

cursor cur_dcrebate is
  select act_code,l_count
    from g_dcrebate
    order by act_code;

    ln_num        number;
    ln_actcode_a  number;
    ln_actcode_b  number;
    ln_actcode_c  number;
    ln_actcode_d  number;
    ln_actcode_e  number;
    ln_actcode_f  number;
    ln_temp       number;
    lv_actcode    varchar2(5);

    ls_menu       varchar2(140);
    ls_gsmno      varchar2(15);
    ls_menuflag   varchar2(1);
    ls_subservice varchar2(5);
    ls_descript   varchar2(30);
    ls_service    varchar2(5);
    ls_comid      varchar2(5);
    ln_splitflag  number(1);
    ls_actcode    varchar2(70);
    ls_ans        varchar2(2);
    ls_zq         varchar2(20);
    ls_wel        varchar2(60);

    -- the error code
    n_sqlcode      number(10);
    v_errtext      varchar2(200);

BEGIN
  ls_gsmno := v_gsmno;
  ls_menu  := '';
  ln_num := 0;

  if length(v_actcode) >= 4 then
    ls_ans := upper(substrb(v_actcode,1,2));
    if (ls_ans = 'CD') then
       ls_actcode := upper(substrb(v_actcode,4,1));
    end if;
  else
    ls_actcode := upper(v_actcode);
  end if;

  if ls_actcode = 'CD' Then
    v_socketstr := '*';
    select menu into v_menu from g_service where service_type = ls_actcode and memu_flag = 'Y';
    --v_menu    := ls_wel||'趣味调查，趣味多多，奖励多多。当前问题:您对95802上网服务满意吗？A棒极了B还不错C一般，凑合D只有一个字"差"'
    v_respcode  := '0';
    v_comid     := '*';
  elsif ls_actcode = 'A' or ls_actcode = 'B' or ls_actcode = 'C' or ls_actcode = 'D' then
    insert into g_dcinfo values(v_gsmno,ls_actcode,sysdate,null);
    update g_dcrebate set l_count = l_count + 1 where act_code = ls_actcode;
    commit;

    select sum(l_count) into ln_num from g_dcrebate; --取得总数

    open cur_dcrebate;
    loop
    fetch cur_dcrebate into lv_actcode,ln_temp;
      if lv_actcode = 'A' then
        ln_actcode_a := ln_temp;
      elsif lv_actcode = 'B' then
        ln_actcode_b := ln_temp;
      elsif lv_actcode = 'C' then
        ln_actcode_c := ln_temp;
      elsif lv_actcode = 'D' then
        ln_actcode_d := ln_temp;
      end if;
    exit when cur_dcrebate%NOTFOUND;
    end loop;
    close cur_dcrebate;

    v_socketstr := '*';
    v_menu      := '已经有'||to_char(ln_num)||'人进行投票，选A的有'||ln_actcode_a||'人。选B的有'||ln_actcode_b||'人。选C的有'||ln_actcode_c||'人。选D的有'||ln_actcode_d||'人。拨95802你就是上帝！';
    v_menu1     := '调查完毕。您获得午夜23:30至1:00免费上网时间。方法:拨号95802帐号god密码god，有效期至3月31日。';
    v_comid     := '*';
    v_respcode  := '0';
  else
    v_socketstr := '*';
    v_menu      := '笨笨，ABCD你都输错了！再来一次吧。注意要大写哦！';
    v_menu1     :='*';
    v_comid     := '*';
    v_respcode  := '0';
  End if;
  return;

  EXCEPTION WHEN OTHERS THEN
    n_sqlcode := sqlcode;
    v_errtext := sqlerrm;
    Rollback;
    v_socketstr := '*';
    v_menu      := '*';
    v_menu1     :='*';
    v_respcode  := '-1'||SQLERRM;
    v_comid     := '*';
    insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
    values
    ('sp_get_dc_info',n_sqlcode,v_errtext,sysdate);
    commit;
    return;

END;
/