-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_dcjh_info 该过程处理调查交互类业务
 * 用户操作记录以及返回SOCKET需要格式
 * in parm:gsm_no,act_code  out parm:socket_string,menu1,menu2,comp_id,respcode
 * create by kevin 2002/10/11

 *
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_get_dcjh_info
( v_gsmno      IN   VARCHAR2,
  v_servicetype IN  VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_destno     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu1       OUT  VARCHAR2,
  v_menu2       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_ipaddress  OUT  VARCHAR2,
  v_portid	OUT VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ls_gsmno	varchar2(15);
    ls_destno   varchar2(10);
    ls_actcode    varchar2(70);
    ls_quesid			varchar2(6);
    ls_servicetype varchar2(10);
    ls_question		varchar2(140);
    ls_endflag		varchar2(1);
    ls_menu1				varchar2(140);
    ls_menu2				varchar2(140);
    ls_maxqueid			varchar2(6);
    ls_nextqid			varchar2(6);
    ls_rightans			varchar2(6);
    ls_ansround			varchar2(20);
    ls_rightmenu		varchar2(140);
    ls_errormenu		varchar2(140);
    ls_endmenu			varchar2(7);
    ln_eans         number;


    Cursor c_question(cur_servicetype varchar2,cur_qid varchar2) is
    Select question_id,question,end_flag From d_question Where service_type=cur_servicetype and
       question_id>cur_qid  order by question_id;


 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_actcode :=Upper(v_actcode);
    ls_servicetype :=v_servicetype;
    If ls_destno<>'861001' then
          v_socketstr	:='*';
          v_menu1	:='该服务只提供给861001用户使用，谢谢。';
          v_menu2	:='*';
          v_comid	:='*';
          v_respcode	:='0';
          Return;

    End if;
    begin
       Select question_id Into ls_quesid From d_action
       Where gsm_no=ls_gsmno and service_type=ls_servicetype;
       Select max(question_id) Into ls_maxqueid From d_question Where service_type=ls_servicetype;
       If ls_maxqueid = ls_quesid Then  --上一次玩完了
          select question_id,question,end_flag Into ls_quesid,ls_question,ls_endflag
          From d_question Where service_type=ls_servicetype and end_flag='B'; --the first item again
          Update d_action Set question_id=ls_quesid,rans_num=0,eans_num=0,sourceno=ls_destno,tran_date=sysdate
          Where gsm_no=ls_gsmno and service_type=ls_servicetype;
          commit;
          v_socketstr	:='*';
          v_menu1	:=ls_question;
          v_menu2	:='*';
          v_comid	:='*';
          v_respcode	:='0';
          Return;
       Else     --上次没玩完，这次接着玩
          If ls_servicetype=ls_actcode Then   --接着玩
             open c_question(ls_servicetype,ls_quesid);
             fetch c_question into ls_nextqid,ls_question,ls_endflag;
             close c_question;
             Update d_action Set question_id=ls_nextqid,sourceno=ls_destno,tran_date=sysdate
             Where gsm_no=ls_gsmno and service_type=ls_servicetype;
             commit;
             if ls_endflag='E' then    --the end item
                   select rans_num,nvl(eans_num,0) into ls_endmenu,ln_eans from d_action where gsm_no=ls_gsmno and service_type=ls_servicetype;
                   v_menu1	:=ls_question||ls_endmenu||'题,积分为：'||ls_endmenu*2 + ln_eans*1;
             else
                   v_menu1	:=ls_question;

             end if;
             v_socketstr	:='*';
             v_menu2		:='*';
             v_comid		:='*';
             v_respcode		:='0';
             Return;

          Else   --接着本次玩
             select right_ans,ans_round,right_menu,error_menu into ls_rightans,ls_ansround,ls_rightmenu,ls_errormenu
             from d_answer where question_id=ls_quesid;
             if ls_rightans=ls_actcode then   --答对了
                open c_question(ls_servicetype,ls_quesid);
                fetch c_question into ls_nextqid,ls_question,ls_endflag;
                close c_question;
                update d_action set question_id=ls_nextqid,rans_num=rans_num+1,sourceno=ls_destno
                where gsm_no=ls_gsmno and service_type=ls_servicetype;
                commit;
                if ls_endflag='E' then
                   select rans_num,nvl(eans_num,0) into ls_endmenu,ln_eans from d_action where gsm_no=ls_gsmno and service_type=ls_servicetype;
                   v_menu1	:=ls_question||ls_endmenu||'题,积分为：'||ls_endmenu*2 + ln_eans*1;
                else
                   v_menu2      :=ls_question;
                end if;
                v_socketstr	:='*';
                v_menu1		:=ls_rightmenu;
                v_comid		:='*';
                v_respcode	:='0';
                Return;
             else                   --答错了
                open c_question(ls_servicetype,ls_quesid);
                fetch c_question into ls_nextqid,ls_question,ls_endflag;
                close c_question;
                update d_action set question_id=ls_nextqid,eans_num=eans_num+1,sourceno=ls_destno
                where gsm_no=ls_gsmno and service_type=ls_servicetype;
                commit;
                if ls_endflag='E' then
                   select rans_num,nvl(eans_num,0) into ls_endmenu,ln_eans from d_action where gsm_no=ls_gsmno and service_type=ls_servicetype;
                   v_menu1	:=ls_question||ls_endmenu||'题,积分为：'||ls_endmenu*2 + ln_eans*1;
                else
                   v_menu2      :=ls_question;
                end if;
                v_socketstr	:='*';
                v_menu1		:=ls_errormenu;
                v_comid		:='*';
                v_respcode	:='0';
                Return;

             end if;
          End if;
       End if;

    exception WHEN NO_DATA_FOUND then  --first play game
       select question_id,question,end_flag Into ls_quesid,ls_question,ls_endflag
       From d_question Where service_type=ls_servicetype and end_flag='B'; --the first item

       Insert into d_action(gsm_no,question_id,service_type,rans_num,eans_num,sourceno,tran_date)
       values(ls_gsmno,ls_quesid,ls_servicetype,0,0,ls_destno,sysdate);
       commit;

       v_socketstr	:='*';
       v_menu1		:=ls_question;
       v_menu2		:='*';
       v_comid		:='*';
       v_respcode	:='0';
       Return;
    end;

 EXCEPTION WHEN OTHERS THEN
 		Rollback;
    v_socketstr :='*';
    v_menu1     :='*';
    v_menu2     :='*';
    v_respcode  :='-1'||SQLERRM;
    v_comid     :='*';
    return;

 END;
/