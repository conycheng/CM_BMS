-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE SP_GET_GAME_INFO
( v_gsmno		IN   VARCHAR2,
  v_actcode		IN   VARCHAR2,
  v_destno		IN   VARCHAR2,
  v_socketstr	OUT  VARCHAR2,
  v_menu		OUT  VARCHAR2,
  v_menu2		OUT  VARCHAR2,
  v_comid		OUT  VARCHAR2,
  v_ipaddress	OUT  VARCHAR2,
  v_portid		OUT  VARCHAR2,
  v_servicetype OUT VARCHAR2,
  v_feetype		OUT VARCHAR2,
  v_feecode     OUT VARCHAR2,
  v_respcode   	OUT  VARCHAR2
 )
 IS
    ln_num			     number;
    ln_num_temp      number;
    ls_menu			varchar2(200);
    ls_gsmno		varchar2(15);
    ls_destno   	varchar2(20);
    ls_menu1   		varchar2(200);
    ls_menuflag 	varchar2(1);
    ls_subservice 	varchar2(10);
    ls_descript   	varchar2(30);
    ls_service    	varchar2(10);
    ls_comid      	varchar2(5);
    ln_splitflag  	number(1);
    ls_actcode    	varchar2(200);
    ls_ans        	varchar2(2);
    ls_zq         	varchar2(20);
    ln_pos1	  		number;
    ln_pos2       	number;
    ls_multflag   	varchar2(1);
    ls_actioncode 	varchar2(200);
    ls_servicetype 	varchar2(10);
    ln_moflag      	number;
    ln_feeusertype  number;
    ln_delivery    	number;
    ls_respcode    	varchar2(2);
    ls_longnb      	varchar2(20);
    -- the error code
  	n_sqlcode      	number(10);
  	v_errtext	    varchar2(200);

    ls_fee_type_temp            varchar2(2);
    ls_fee_code_temp            varchar2(10);
    ls_service_id_temp          varchar2(50);
    ls_out_content_temp         varchar2(140);
    ls_smscenterid_temp         varchar2(21);

    ls_random varchar2(12);
    ln_dg_id number(8);
    ls_temp varchar2(200);

 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_menu  := '';
    ls_ans   := '';
    ls_actioncode := Upper(rtrim(ltrim((v_actcode))));
    
    --cony chen add for mo_log
    Insert into mlogic_mot_log
    (sid,
    gsm_no,
    mo_flag,
    service_type,
    msg_type,
    content,
    port_id,
    tran_date,
    memo)
    Values
    (m_motsid_seq.nextval,
    ls_gsmno,
    '2',
    'PSW',
    '01',
    ls_actioncode,
    ls_destno,
    SYSDATE,
    NULL);
    COMMIT;
    
    if ls_actioncode = '00000' or ls_actioncode = '0000'
       or (ls_actioncode like 'QX%' and ls_actioncode <> 'QXXQ')  then
       sp_mlogic_cancel_service(ls_gsmno,ls_destno,ls_actioncode,ls_respcode);
       return;
    end if;

    if ls_actioncode in('111','1','2','3','4','5','6','7','8') then
       sp_111(ls_gsmno,ls_destno,ls_actioncode,ls_respcode);
       return;
    end if;
    
    if ( ls_actioncode = 'DG' or ls_actioncode = '168' ) and ls_destno in ('0958022','801822') then
       ls_random := to_char(trunc(dbms_random.value(0,999999)));
       select nvl(max(dg_id),0) + 1 into ln_dg_id from mlogic_dg_memo;
       insert into mlogic_dg_memo values(ln_dg_id,ls_gsmno,ls_random,'N',sysdate);

/*       ls_fee_type_temp := '01';
       ls_fee_code_temp := '00';
       ls_service_id_temp := 'PSW';*/


       ls_fee_type_temp := '02';
       ls_fee_code_temp := 50;
       ls_service_id_temp := 'YXZB';

       ls_smscenterid_temp := ls_destno;

       if substr(ls_destno,1,5) = '09580' then
         ls_temp := '09580';
       else
         ls_temp := '8018';
       end if;

       ls_out_content_temp := '欢迎您来到润迅96899899第五季音乐榜。您的点歌服务密码为'||ls_random||'。';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
       0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);

       ls_out_content_temp := '如果您想点播更多歌曲，请拨打人工点歌及客服电话96899800或0755-25588988。';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
       0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);

       ls_out_content_temp := '如果因为对方电话占线或手机关机使得歌曲发送不成功，服务密码可再次使用。发送XQ到'||ls_temp||'510看姿势大全-做爱做的事，注意姿势！';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
       0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);

       ls_out_content_temp := '欢迎您再次使用润迅点歌系统。发送XQ到'||ls_temp||'511订阅洞房大事业务-点亮洞房花烛，引你进入垂帘后的轻吟世界。';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
       0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);

       commit;
       v_menu2 :='*';
       v_respcode :='0';
       v_socketstr :='*';
       return;
    end if;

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
    --cony chen add at 2003/09/15 for ai
    if  ls_actioncode in( '520','510','511','512','500','555','100','550','505','YF','567' ) then
        select Nvl(count(*),0) Into ln_num_temp
        From mlogic_action_log
        where gsm_no = ls_gsmno and service_type = 'AQD';

        If ln_num_temp = 0 and ls_actioncode = 'YF' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','南方精品');
        elsif ln_num_temp = 0 and ls_actioncode = '520' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','信息技术520');
        elsif ln_num_temp = 0 and ls_actioncode = '510' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','法制报');
        elsif ln_num_temp = 0 and ls_actioncode = '511' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','新快报');
        elsif ln_num_temp = 0 and ls_actioncode = '512' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','电梯广告');
        elsif ln_num_temp = 0 and ls_actioncode = '500' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','宝安日报');
        elsif ln_num_temp = 0 and ls_actioncode = '555' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','单张');
        elsif ln_num_temp = 0 and ls_actioncode = '100' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','北行线');
        elsif ln_num_temp = 0 and ls_actioncode = '550' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','中国游戏中心');
        elsif ln_num_temp = 0 and ls_actioncode = '505' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','亚太经济时报');
        elsif ln_num_temp = 0 and ls_actioncode = '567' Then
           Insert into mlogic_action_log(gsm_no,service_type,service_id,port_id,tran_date,status,worker)
           Values(ls_gsmno,'AQD','YXAQAI',ls_destno,sysdate,'A','中山国际网');
        end if;

        commit;
        ls_actioncode := 'AQD';

    end if;

    if  ( ls_actioncode = 'QX520' ) then

        select Nvl(count(*),0) Into ln_num_temp
        From mlogic_action_log
        where gsm_no = ls_gsmno and service_type = 'AQD';

        if ln_num_temp <> 0 Then
           update mlogic_action_log
           set status = 'S'
           WHERE gsm_no = ls_gsmno and worker = '信息技术520';
           commit;

           if ls_destno like '09580%' then
               ls_smscenterid_temp := '09580';
            elsif ls_destno like '9581%' then
               ls_smscenterid_temp := '9581';
            elsif ls_destno like '8018%' then
               ls_smscenterid_temp := '8018';
            else
               v_respcode :='0';
               return;
            end if;
            ls_fee_type_temp := '01';
            ls_fee_code_temp := '00';
            ls_service_id_temp := 'PSW';
            ls_out_content_temp := '您已经取消润迅心动百分百游戏,谢谢您的使用!';
            Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
            data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
            Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
            0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);
            commit;
            return;

        else
            if ls_destno like '09580%' then
               ls_smscenterid_temp := '09580';
            elsif ls_destno like '9581%' then
               ls_smscenterid_temp := '9581';
            elsif ls_destno like '8018%' then
               ls_smscenterid_temp := '8018';
            else
               v_respcode :='0';
               return;
            end if;
            ls_fee_type_temp := '01';
            ls_fee_code_temp := '00';
            ls_service_id_temp := 'PSW';
            ls_out_content_temp := '您并未定制润迅心动百分百游戏,无需取消!';
            Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
            data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
            Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
            0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);
            commit;
            return;

        end if;

    end if;

    --end by add cony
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
          v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',140);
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

            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_ans,140);
          else
          	insert into g_receiveinfo(user_no,service_type,sub_service,act_code,intime)
            values(ls_gsmno,ls_service,ls_service||ls_subservice,null,sysdate);
            v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_subservice,5)||RPAD(' ',140);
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
              v_menu :='？g迎？淼？？迅游？蛑行模？？？ A 猜猜猜      B  骰骰骰      C 天堂之？       D 情？鲥\囊      E 不？不散';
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
              v_socketstr  :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(Rtrim(Ltrim(substrb(ls_menu1,1,5))),5)||RPAD(' ',140);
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
                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_ans,140);
              else
                  Update g_receiveinfo set service_type=ls_service,sub_service=ls_service||ls_subservice,act_code=null,intime=sysdate
                  Where user_no=ls_gsmno;
                  v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_subservice,5)||RPAD(' ',140);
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
              v_menu :='？g迎？淼？？迅游？蛑行模？？？ A 猜猜猜      B  骰骰骰      C 天堂之？       D 情？鲥\囊      E 不？不散';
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
              v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_actcode,5)||RPAD(' ',140);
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
                 v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_subservice,5)||RPAD(ls_actcode,140);
              else
                 v_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_destno,20)||RPAD(ls_service||ls_subservice,5)||RPAD(ls_actcode,140);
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
