-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_game_info 该过程给ztgame.svc调用，完成
 * 用户操作记录以及返回SOCKET需要格式
 * in parm:gsm_no,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2002/10/11
 * modify by kevin 2002/10/13 add out parm comp_id for due to different company's game
 * modify by kevin 2003/01/21 add in parm dest_no for long number
 * modify by kevin 2003/3/3   add sp_dueto_dy for order msg when mult_flag='D'
 * modify by kevin 2003/4/9  游戏菜单和输入方法调整
 *
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_get_game_info
( v_gsmno      IN   VARCHAR2,
  v_actcode    IN   VARCHAR2,
  v_destno     IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_menu2      OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_ipaddress  OUT  VARCHAR2,
  v_portid     OUT  VARCHAR2,
  v_servicetype OUT VARCHAR2,
  v_feetype			OUT VARCHAR2,
  v_feecode     OUT VARCHAR2,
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
    ls_actcode    varchar2(140);
    ls_ans        varchar2(2);
    ls_zq         varchar2(20);
    ln_pos1	  number;
    ln_pos2       number;
    ls_multflag   varchar2(1);
    ls_actioncode varchar2(140);
    ls_servicetype varchar2(10);
    ln_moflag      number;
    ln_feeusertype    number;
    ln_delivery    number;
    ls_respcode    varchar2(2);
    ls_longnb      varchar2(20);

    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);

 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_menu  := '';
    ls_ans   := '';


    ls_actioncode :=Upper(v_actcode);
    
    --kevin+ 03/7/15为移动统一业务查询的垃圾需求
    if ls_actioncode=v_gsmno then
       sp_get_help_yd('2',v_destno,v_menu,v_menu2,v_servicetype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
       if ls_respcode='0' then
          v_menu2 :='*';
          v_respcode :='0';
          v_socketstr :='*'; 
          return;
       end if;
    end if;
    --end+

     --kevin+ 2002/12/20 check input str
     sp_check_input(ls_gsmno,ls_actioncode,v_destno,v_socketstr,v_menu,v_comid,v_servicetype,v_feetype,v_feecode,v_respcode);
     if v_respcode = '0' then
        v_menu2  :='*';
        return;
     end if;
     --end+
    
     ln_pos1     :=instrb(ls_actioncode,' ',1,1);
     if ln_pos1 = 0 then    --for ZTA Y   etc
           ls_actcode :=ls_actioncode;
     else
           ls_actcode := substrb(ls_actioncode,1,ln_pos1-1);
           ls_ans     := substrb(ls_actioncode,ln_pos1+1,length(ls_actioncode) - ln_pos1);
     end if;

     select Nvl(count(*),0) Into ln_num From g_receiveinfo Where user_no=ls_gsmno;
    
     If ln_num = 0 Then   --the first play game
        begin
             select service_type,mult_flag,memu_flag,Nvl(split_flag,0),menu into ls_servicetype,ls_multflag,ls_menuflag ,ln_splitflag,ls_menu1
             From g_service where service_type=ls_actcode or alias=ls_actcode;
        exception when NO_DATA_FOUND then
             sp_get_help_info('ERR',v_destno,v_menu,v_menu2,v_servicetype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
             if ls_respcode='0' then
                    v_socketstr :='*';
                    v_comid     :='*';
                    v_menu2     :='*';
                    v_respcode :='0';
             end if;
             return;
        end;
        If ls_servicetype<>ls_actcode Then
           ls_actcode :=ls_servicetype;
        End if ;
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
           Select service_type into ls_service From g_service where service_type=ls_actcode or alias=ls_actcode;
        	Select nvl(company_id,'*') Into ls_comid
        	From g_subservice
          Where service_type=ls_service
          and sub_service=Rtrim(Ltrim(substrb(ls_menu1,1,5)));
          --kevin+ 03/07/10 for longnb
          begin
             Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
             service_type=ls_service and port_id=ls_destno;
          exception when NO_DATA_FOUND then
             n_sqlcode := 0;    --不处理
          end;
          --end+
          --kevin+ 03/04/28
          Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
          --end+
          insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
          values(ls_gsmno,ls_service,Rtrim(Ltrim(substrb(ls_menu1,1,5))),null,sysdate);
          commit;
          --kevin+ 03/4/28
          if ls_multflag='J' then   --调查交互业务
             sp_get_dcjh_info(ls_gsmno,ls_service,ls_actioncode,ls_destno,v_socketstr,v_menu,v_menu2,v_comid,v_ipaddress,v_portid,v_respcode);
             if v_respcode = '0' then
                return;
             end if;
          end if;
          --end+
          if ls_longnb<>'*' then
             ls_destno :=ls_longnb;
          end if;
          v_comid      :=ls_comid;
          v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',50);
          v_menu       :='*';
          v_menu2      :='*';
          v_respcode   :='0';
          return;
        end if;
        --end+
        If ln_splitflag<>0 Then
          ls_service :=Rtrim(substrb(ls_actcode,1,length(ls_actcode)-ln_splitflag));
          ls_subservice :=substrb(ls_actcode,length(ls_actcode)-ln_splitflag + 1,ln_splitflag);

          Select nvl(company_id,'*') Into ls_comid From g_subservice
          Where service_type=ls_service and sub_service=ls_subservice;
          --kevin+ 03/07/10 for longnb
          begin
             Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
             service_type=ls_service||ls_subservice and port_id=ls_destno;
          exception when NO_DATA_FOUND then
             n_sqlcode := 0;    --不处理
          end;
          --end+
          --kevin+ 03/04/28
          Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
          --end+
          if ls_longnb<>'*' then
             ls_destno :=ls_longnb;
          end if;
          if ls_ans<>'' or ls_ans is not null then
          	insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
            values(ls_gsmno,ls_service,ls_service||ls_subservice,ls_ans,sysdate);

            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_ans,50);
          else
          	insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
            values(ls_gsmno,ls_service,ls_service||ls_subservice,null,sysdate);

            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD(' ',50);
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
              v_menu2      :='*';

           else
              v_menu      :=ls_menu1;
              v_menu2      :='*';

           end if;
           v_respcode  :='0';
        else
           v_menu     :='*';
           v_menu2      :='*';
           v_respcode :='0';
        end if;

        if ls_menuflag='S'  then
           begin
             Select menu1,nvl(menu2,'*') Into v_menu,v_menu2 From g_service_menu Where service_type=ls_actioncode and port_id=ls_destno;
             v_respcode  :='0';
           exception when NO_DATA_FOUND then
             v_menu  :='没有定义该类菜单';
             v_menu2 :='*';
             v_respcode :='-2';
           end;
        end if;

     Else     --not first play game
        select Nvl(count(*),0) into ln_num
        From g_service Where service_type=ls_actcode or alias=ls_actcode;
        If ln_num>0 Then
           select service_type,mult_flag,memu_flag,Nvl(split_flag,0),menu into ls_servicetype,ls_multflag,ls_menuflag,ln_splitflag,ls_menu1
           From g_service where service_type=ls_actcode or alias=ls_actcode;
           If ls_servicetype <> ls_actcode Then
              ls_actcode :=ls_servicetype;
           End if;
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
              Select service_type into ls_service From g_service Where service_type=ls_actcode or
                 alias=ls_actcode;
              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=Rtrim(Ltrim(substrb(ls_menu1,1,5)));
              --kevin+ 03/07/10 for longnb
              begin
                 Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
                 service_type=ls_service and port_id=ls_destno;
              exception when NO_DATA_FOUND then
                 n_sqlcode := 0;    --不处理
              end;
              --end+
              --kevin+ 03/04/28
              Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
              --end+
              if ls_longnb<>'*' then
                 ls_destno :=ls_longnb;
              end if;

              Update g_receiveinfo set service_type=ls_service,sub_service= Rtrim(Ltrim(substrb(ls_menu1,1,5))),
                     intime=sysdate,act_code=null
              Where user_no=ls_gsmno;
              commit;
              --kevin+ 03/4/28
              if ls_multflag='J' then   --调查交互业务
                 sp_get_dcjh_info(ls_gsmno,ls_service,ls_actioncode,ls_destno,v_socketstr,v_menu,v_menu2,v_comid,v_ipaddress,v_portid,v_respcode);
                 if v_respcode = '0' then
                    return;
                 end if;
              end if;
              --end+
              v_comid      :=ls_comid;
              v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',50);
              v_menu       :='*';
              v_menu2      :='*';
              v_respcode   :='0';
              Return;
           End if;
            --end+
           If ln_splitflag<>0 Then
              ls_service :=Rtrim(substrb(ls_actcode,1,length(ls_actcode)-ln_splitflag));
              ls_subservice :=substrb(ls_actcode,length(ls_actcode)-ln_splitflag + 1,ln_splitflag);

              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=ls_subservice;
              --kevin+ 03/07/10 for longnb
              begin
                 Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
                 service_type=ls_service||ls_subservice and port_id=ls_destno;
              exception when NO_DATA_FOUND then
                 n_sqlcode := 0;    --不处理
              end;
              --end+
              --kevin+ 03/04/28
              Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
              --end+
              if ls_longnb<>'*' then
                 ls_destno :=ls_longnb;
              end if;
              if ls_ans<>'' or ls_ans is not null then
                  Update g_receiveinfo set service_type=ls_service,sub_service=ls_service||ls_subservice,act_code=ls_ans,intime=sysdate
                  Where user_no=ls_gsmno;


                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_ans,50);
              else
                  Update g_receiveinfo set service_type=ls_service,sub_service=ls_service||ls_subservice,act_code=null,intime=sysdate
                  Where user_no=ls_gsmno;


                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD(' ',50);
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
              v_menu2      :='*';
           else
              v_menu      :=ls_menu1;
              v_menu2      :='*';
       end if;

              v_respcode  :='0';
          else
              v_menu      :='*';
              v_menu2      :='*';
              v_respcode  :='0';

          end if;
        if ls_menuflag='S'  then
           begin
             Select menu1,nvl(menu2,'*') Into v_menu,v_menu2 From g_service_menu Where service_type=ls_actioncode and port_id=ls_destno;
             v_respcode  :='0';
           exception when NO_DATA_FOUND then
             v_menu  :='没有定义该类菜单';
             v_menu2 :='*';
             v_respcode :='-2';
           end;
        end if;

        Else   --NUM<0
          select  sub_service,service_type into ls_subservice,ls_service
          from g_receiveinfo where user_no=ls_gsmno;
           if ls_subservice='' or ls_subservice is null then


              begin
                 Select nvl(company_id,'*') Into ls_comid From g_subservice
                 Where service_type=ls_service and sub_service=ls_actcode;
                 update g_receiveinfo set sub_service=ls_service||ls_actcode where user_no=ls_gsmno;
                 commit;
              exception WHEN NO_DATA_FOUND Then
                    sp_get_help_info('ERR',v_destno,v_menu,v_menu2,v_servicetype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
                    if ls_respcode='0' then
                           v_socketstr :='*';
                           v_comid     :='*';
                           v_menu2     :='*';
                           v_respcode :='0';
                    end if;
                    return;
              end;
              --kevin+ 03/07/10 for longnb
              begin
                 Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
                 service_type=ls_service||ls_actcode and port_id=ls_destno;
              exception when NO_DATA_FOUND then
                 n_sqlcode := 0;    --不处理
              end;
              --end+
              --kevin+ 03/04/28
              Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
              --end+
              if ls_longnb<>'*' then
                 ls_destno :=ls_longnb;
              end if;
              v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_actcode,5)||RPAD(' ',50);
              v_menu      :='*';
              v_menu2      :='*';
              v_respcode  :='0';
              v_comid     :=ls_comid;

           else
              update g_receiveinfo set act_code=ls_actcode where user_no=ls_gsmno;
              commit;
              Select nvl(split_flag,0),mult_flag,memu_flag,menu Into ln_splitflag,ls_multflag,ls_menuflag,ls_menu1 From g_service where service_type=ls_subservice;
              --kevin+ 03/4/28
              if ls_multflag='J' then   --调查交互业务
                 sp_get_dcjh_info(ls_gsmno,ls_service,ls_actioncode,ls_destno,v_socketstr,v_menu,v_menu2,v_comid,v_ipaddress,v_portid,v_respcode);
                 if v_respcode = '0' then
                    return;
                 end if;
              end if;
              --end+
              --If ln_splitflag>0 Then
                  ls_subservice :=substr(ls_subservice,length(ls_subservice)-ln_splitflag+1);  --from ZBA get A
              --End if;
              if (ls_menuflag='N' and ls_menu1<>'') or (ls_menuflag='N' and ls_menu1 is not null) then
                 ls_subservice :=ls_service;
              end if;
              Select nvl(company_id,'*') Into ls_comid From g_subservice
              Where service_type=ls_service and sub_service=ls_subservice;
              --kevin+ 03/07/10 for longnb
              begin
                 Select nvl(longnb,'*') Into ls_longnb From g_service_longnb where
                 service_type=ls_service||ls_subservice and port_id=ls_destno;
              exception when NO_DATA_FOUND then
                 n_sqlcode := 0;    --不处理
              end;
              --end+
              --kevin+ 03/04/28
              Select ipaddress,portid Into v_ipaddress,v_portid From g_gamecompany where company_id=ls_comid;
              --end+
              if ls_longnb<>'*' then
                 ls_destno :=ls_longnb;
              end if;
              if (ls_menuflag='N' and ls_menu1<>'') or (ls_menuflag='N' and ls_menu1 is not null) then
                 v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_subservice,5)||RPAD(ls_actcode,50);
              else
                 v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,10)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_actcode,50);

              end if;

              v_menu      :='*';
              v_menu2      :='*';
              v_respcode  :='0';
              v_comid     :=ls_comid;

           end if;
        End if;

     End if;
 EXCEPTION WHEN OTHERS THEN
    Rollback;
    sp_get_help_info('ERR',v_destno,v_menu,v_menu2,v_servicetype,v_feetype,v_feecode,ln_moflag,ln_feeusertype,ln_delivery,ls_respcode);
    if ls_respcode='0' then
           v_socketstr :='*';
           v_comid     :='*';
           v_menu2     :='*';
           v_respcode :='0';
    end if;
    return;


 END;
/
