-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/**************************************************
 * sp_get_dc_info 该过程给cmdc.svc,cmdcany.svc调用，完成
 * 用户操作记录以及返回SOCKET需要格式
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/12/16
 * mobify by sam 2003-1-9
 ***************************************************/

CREATE OR REPLACE PROCEDURE sp_get_dc_info
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
IS
    ln_num     		number;
    ls_menu    		varchar2(140);
    ls_gsmno   		varchar2(15);
    ls_menuflag 	varchar2(1);
    ls_subservice varchar2(5);
    ls_descript   varchar2(30);
    ls_service    varchar2(5);
    ls_comid      varchar2(5);
    ln_splitflag  number(1);
    ls_actcode    varchar2(70);
    ls_ans        varchar2(2);
    ls_zq         varchar2(20);
    ls_wel	   		varchar2(60);

    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);

BEGIN
	ls_gsmno := v_gsmno;
  ls_menu  := '';
  ln_num := 0;
	ls_actcode := upper(v_actcode);

  if ls_actcode = 'DC' Then
  	v_socketstr := '*';
    select menu into v_menu from g_service where service_type = ls_actcode and memu_flag = 'Y';
    --v_menu      := ls_wel||'A 诺基亚5510 B 摩托罗拉2688 C 松下GD92 D 摩托罗拉T191 E 爱立信T28';
    v_respcode  := '0';
    v_comid     := '*';
	elsif ls_actcode = 'A' or ls_actcode = 'B' then
		insert into g_dcinfo values(v_gsmno,ls_actcode,sysdate,null);
		update g_dcrebate set l_count = l_count + 1 where act_code = ls_actcode;
		commit;

    select l_count,rebate into ln_num,ls_zq from g_dcrebate where act_code = ls_actcode;
    v_socketstr := '*';
    v_menu      := '您已经报名成功，现在已经有'||to_char(ln_num)||'人参加'||ls_zq||'球比赛。活动详情请拨打95803333查询。润迅游戏中心回复YX进入。';
    v_comid     := '*';
    v_respcode  := '0';
  else
		v_socketstr := '*';
    v_menu      := '您的输入错误，报名参加保龄球回复大写A，报名参加乒乓球回复大写B。润迅游戏中心回复YX进入。';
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
