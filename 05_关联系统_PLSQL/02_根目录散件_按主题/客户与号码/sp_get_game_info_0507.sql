-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_game_info 该过程给ztgame.svc调用，完成
 * 用户操作记录以及返回SOCKET需要格式
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/10/11
 * modify by kevin 2002/10/13 add out parm comp_id for due to different company's game
 * modify by kevin 2003/01/21 add in parm dest_no for long number
 * modify by kevin 2003/3/3   add sp_dueto_dy for order msg when mult_flag='D'
 * modify by kevin 2003/3/4   add sp_get_special_info for special game
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_get_game_info
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_destno     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ln_num	number;
    ls_menu	varchar2(140);
    ls_gsmno	varchar2(15);
    ls_destno   varchar2(10);
    ls_menu1   	varchar2(200);
    ls_menuflag varchar2(1);
    ls_subservice varchar2(10);
    ls_descript   varchar2(30);
    ls_service    varchar2(10);
    ls_comid      varchar2(5);
    ln_splitflag  number(1);
    ls_actcode    varchar2(70);
    ls_ans        varchar2(2);
    ls_zq         varchar2(20);
    ln_pos1	  number;
    ln_pos2       number;
    ls_multflag   varchar2(1);
    ls_actioncode varchar2(70);
    
    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);

 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_menu  := '';
    ls_ans   := '';
    
    ls_actioncode :=Upper(v_actcode);
    -- kevin+ for ZQMM,ZQZC...
    ls_actcode := substrb(ls_actioncode,1,2);

    if ls_actcode= 'ZQ' then
    	if substrb(ls_actioncode,3,2) = 'ZC' then
      	ls_zq :='完成注册,如 '||substrb(ls_actioncode,1,2)||' '||substrb(ls_actioncode,3,2);
      elsif substrb(ls_actioncode,3,2)='MM' then
      	ls_zq :='取回密码，如 '||substrb(ls_actioncode,1,2)||' '||substrb(ls_actioncode,3,2);
     	elsif substrb(ls_actioncode,3,2)='ZX' then
        ls_zq :='完成注销,如 '||substrb(ls_actioncode,1,2)||' '||substrb(ls_actioncode,3,2);
      else
        ls_zq :='输入错误,';
      end if;
        v_socketstr :='*';
        v_menu      :='您好！润迅波波Q已升级,请发:'||substrb(ls_actioncode,1,2)||'<空格>'||substrb(ls_actioncode,3,2)||ls_zq||',详情登陆sms.cmmobile.com或致电95803322查询。--润迅波波Q';
        v_comid     :='*';
        v_respcode  :='0';
        return;
     end if;
     --end+
     --kevin+ 2002/12/20 check input str
     sp_check_input(ls_gsmno,ls_actioncode,v_destno,v_socketstr,v_menu,v_comid,v_respcode);
     if v_respcode = '0' then
        return;
     end if;
     --end+
     if length(ls_actioncode) > 4 and substrb(ls_actioncode,1,2)='YX' then  --due to YX A Y
        ln_pos1     :=instrb(ls_actioncode,' ',1,1);
        ln_pos2     :=instrb(ls_actioncode,' ',1,2);
        if ln_pos2 = 0 then    --for YXHK A   etc
           ls_actcode :=ls_actioncode;
        else
           ls_actcode := substrb(ls_actioncode,1,ln_pos2-1);
           ls_ans     := substrb(ls_actioncode,ln_pos2+1,length(ls_actioncode) - ln_pos2);
        end if;
     else
        ls_actcode := ls_actioncode;
     end if;
     select Nvl(count(*),0) Into ln_num From g_receiveinfo Where user_no=ls_gsmno;
     If ln_num = 0 Then   --the first play game
        begin
             select mult_flag,memu_flag,Nvl(split_flag,0),menu into ls_multflag,ls_menuflag ,ln_splitflag,ls_menu1
             From g_service where service_type=ls_actcode;
        exception when NO_DATA_FOUND then
               v_socketstr :='*';
               v_comid     :='*';
               v_respcode :='0';
               v_menu     :='您的输入有误，回复YX进入润迅游戏中心。';
               Return;
        end;
        --kevin+2003/03/03 for order msg
        if ls_multflag='D' then
           sp_dueto_dy(ls_gsmno,ls_actioncode,v_socketstr,v_menu,v_comid,v_respcode);
           if v_respcode = '0' then
              return;
           end if;
        end if;
        --end+
        --kevin+ 03/1/10 due to DJ
        If (ls_menuflag='N' and ls_menu1<>'') or (ls_menuflag='N' and ls_menu1 is not null) Then
        	Select nvl(company_id,'*') Into ls_comid
        	From g_subservice
          Where service_type=ls_actcode
          and sub_service=Rtrim(Ltrim(substrb(ls_menu1,1,5)));

          insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
          values(ls_gsmno,ls_actcode,Rtrim(Ltrim(substrb(ls_menu1,1,5))),null,sysdate);
          v_comid      :=ls_comid;
          v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',50);
          v_menu       :='*';
          v_respcode   :='0';
          commit;
          return;
        end if;
        --end+
        If ln_splitflag<>0 Then
          ls_service :=Rtrim(substrb(ls_actcode,1,length(ls_actcode)-ln_splitflag));
          ls_subservice :=substrb(ls_actcode,length(ls_actcode)-ln_splitflag + 1,ln_splitflag);

          Select nvl(company_id,'*') Into ls_comid From g_subservice
          Where service_type=ls_service and sub_service=ls_subservice;

          if ls_ans<>'' or ls_ans is not null then
          	insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
            values(ls_gsmno,ls_service,ls_subservice,ls_ans,sysdate);
             --add by kevin 03/03/03 for special game
             if ls_subservice in ('H') then
                sp_get_special_info(ls_gsmno,'N',ls_subservice,ls_ans,v_socketstr,v_menu,v_comid,v_respcode);
                if v_respcode = '0' then
                        return;
                end if;             
             end if;
             --end+
            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(ls_ans,50);
          else
          	insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
            values(ls_gsmno,ls_service,ls_subservice,null,sysdate);

             --add by kevin 03/03/03 for special game
             if ls_subservice in ('H') then
                sp_get_special_info(ls_gsmno,'N',ls_subservice,' ',v_socketstr,v_menu,v_comid,v_respcode);
                if v_respcode = '0' then
                        return;
                end if;             
             end if;
             --end+

            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(' ',50);
          end if;
          v_comid     :=ls_comid;

        Else
          insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
          values(ls_gsmno,ls_actcode,null,null,sysdate);
          v_socketstr :='*';
          v_comid     :='*';

        End if;
        commit;

        if (ls_menuflag='Y' and ls_menu1<>'') or (ls_menuflag='Y' and ls_menu1 is not null) then
           if ls_actioncode='YXHK' then
              v_menu :='歡迎來到潤迅游戲中心，回復  A 猜猜猜      B  骰骰骰      C 天堂之約       D 情場錦囊      E 不見不散';
           else
              v_menu      :=ls_menu1;
           end if;
           v_respcode  :='0';
        else
           v_menu     :='*';
           v_respcode :='0';
        end if;
     Else     --not first play game
        select Nvl(count(*),0) into ln_num
        From g_service Where service_type=ls_actcode;
        If ln_num>0 Then
           select mult_flag,memu_flag,Nvl(split_flag,0),menu into ls_multflag,ls_menuflag,ln_splitflag,ls_menu1
           From g_service where service_type=ls_actcode;
           
           --kevin+2003/03/03 for order msg
           if ls_multflag='D' then
              sp_dueto_dy(ls_gsmno,ls_actioncode,v_socketstr,v_menu,v_comid,v_respcode);
              if v_respcode = '0' then
                 return;
              end if;
           end if;
           --end+           
           --kevin+ 03/1/10 due to DJ
           If (ls_menuflag='N' and ls_menu1<>'') or (ls_menuflag='N' and ls_menu1 is not null) Then

              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_actcode and sub_service=Rtrim(Ltrim(substrb(ls_menu1,1,5)));

              Update g_receiveinfo set service_type=ls_actcode,sub_service= Rtrim(Ltrim(substrb(ls_menu1,1,5))),
                     intime=sysdate,act_code=null
              Where user_no=ls_gsmno;

              v_comid      :=ls_comid;
              v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',50);
              v_menu       :='*';
              v_respcode   :='0';
              commit;
              Return;
           End if;
            --end+
           If ln_splitflag<>0 Then
              ls_service :=Rtrim(substrb(ls_actcode,1,length(ls_actcode)-ln_splitflag));
              ls_subservice :=substrb(ls_actcode,length(ls_actcode)-ln_splitflag + 1,ln_splitflag);

              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=ls_subservice;

              if ls_ans<>'' or ls_ans is not null then
                  Update g_receiveinfo set service_type=ls_service,sub_service=ls_subservice,act_code=ls_ans,intime=sysdate
                  Where user_no=ls_gsmno;

                  --add by kevin 03/03/03 for special game
                 if ls_subservice in ('H') then
                    sp_get_special_info(ls_gsmno,'N',ls_subservice,ls_ans,v_socketstr,v_menu,v_comid,v_respcode);
                    if v_respcode = '0' then
                        return;
                    end if;             
                 end if;
                 --end+

                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(ls_ans,50);
              else
                  Update g_receiveinfo set service_type=ls_service,sub_service=ls_subservice,act_code=null,intime=sysdate
                  Where user_no=ls_gsmno;
                  
                  --add by kevin 03/03/03 for special game
                 if ls_subservice in ('H') then
                    sp_get_special_info(ls_gsmno,'N',ls_subservice,' ',v_socketstr,v_menu,v_comid,v_respcode);
                    if v_respcode = '0' then
                        return;
                    end if;             
                 end if;
                 --end+
                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(' ',50);
              end if;
              v_comid     :=ls_comid;


           Else
              Update g_receiveinfo set service_type=ls_actcode,sub_service=null,act_code=null,intime=sysdate
              Where user_no=ls_gsmno;

              v_socketstr :='*';
              v_comid     :='*';

          End if;
          commit;

        if (ls_menuflag='Y' and ls_menu1<>'') or (ls_menuflag='Y' and ls_menu1 is not null) then
           if ls_actioncode='YXHK' then
              v_menu :='歡迎來到潤迅游戲中心，回復  A 猜猜猜      B  骰骰骰      C 天堂之約       D 情場錦囊      E 不見不散';
           else
              v_menu      :=ls_menu1;
           end if;

              v_respcode  :='0';
          else
              v_menu      :='*';
              v_respcode  :='0';

          end if;
        Else
          select  sub_service,service_type into ls_subservice,ls_service
          from g_receiveinfo where user_no=ls_gsmno;
           if ls_subservice='' or ls_subservice is null then
              update g_receiveinfo set sub_service=ls_actcode where user_no=ls_gsmno;
              commit;
              
                  --add by kevin 03/03/03 for special game
                 if ls_actcode in ('H') then
                    sp_get_special_info(ls_gsmno,'N',ls_actcode,' ',v_socketstr,v_menu,v_comid,v_respcode);
                    if v_respcode = '0' then
                        return;
                    end if;             
                 end if;
                 --end+
                               
              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=ls_actcode;
              v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_actcode,5)||RPAD(' ',50);
              v_menu      :='*';
              v_respcode  :='0';
              v_comid     :=ls_comid;
           else
              update g_receiveinfo set act_code=ls_actcode where user_no=ls_gsmno;
              commit;
              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=ls_subservice;

                  --add by kevin 03/03/03 for special game
                 if ls_subservice in ('H') then
                    sp_get_special_info(ls_gsmno,'O',ls_subservice,ls_actcode,v_socketstr,v_menu,v_comid,v_respcode);
                    if v_respcode = '0' then
                        return;
                    end if;             
                 end if;
                 --end+
                 
              v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(ls_actcode,50);
              v_menu      :='*';
              v_respcode  :='0';
              v_comid     :=ls_comid;

           end if;
        End if;

     End if;
 EXCEPTION WHEN OTHERS THEN
 		Rollback;
    v_socketstr :='*';
    v_menu      :='*';
    v_respcode  :='-1'||SQLERRM;
    v_comid     :='*';


    return;

 END;
/
