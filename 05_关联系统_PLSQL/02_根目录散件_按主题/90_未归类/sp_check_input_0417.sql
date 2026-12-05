-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_check_input 该过程给sp_get_game_info调用，完成
 * 用户操作输入的容错性检查
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/12/16
 *
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_check_input
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ln_num1     number;
    ln_num2  		number;
    ln_num3  		number;
    ls_gsmno 		varchar2(11);

    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);


 BEGIN
     ls_gsmno :=v_gsmno;
     select nvl(count(*),0) into ln_num1 from g_receiveinfo where user_no=ls_gsmno;
     select nvl(count(*),0) into ln_num2 from g_dcinfo where gsm_no=ls_gsmno;
     if ln_num1=0 and ln_num2=0 then
        begin
           select nvl(count(*),0) into ln_num3 from g_service where service_type=v_actcode;
           if ln_num3=0 then
               select menu into v_menu from g_service where service_type='ERR';
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
           else
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               v_menu     :='*';

           end if;
        exception when others then
               v_respcode :='-1';
        end;
     else
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='-1';
               v_menu     :='*';

     end if;


 EXCEPTION WHEN OTHERS THEN
	  n_sqlcode := sqlcode;
		v_errtext := sqlerrm;
		Rollback;
    v_socketstr :='*';
    v_menu      :='*';
    v_respcode  :='-1'||SQLERRM;
    v_comid     :='*';
    return;
	  insert into prog_error
  	  (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  	values
	    ('sp_check_input',n_sqlcode,v_errtext,sysdate);
  	commit;

 END;
/