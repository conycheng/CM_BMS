-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_saloon
(
 --客户终端号码
 in_gsm_no          in		varchar2,
 --客户接入号码
 in_dst_no          in		varchar2,
 --客户输入操作码
 in_act_code        in		varchar2,
 --客户输出操作码
 out_resp_code	    out		varchar2
 )
 
/*
端口号：095800,801800
'100':普通 
'200':法制报
'300':北行线
'84':巴士娱乐站
'500':爱屋网
'600':中山信息港
*/
is
  ls_gsm_no        	varchar2(21);
  ls_gsm_no_temp   	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);
  ls_temp_content	  varchar2(140);
  ls_out_response  	varchar2(10);
  ls_dst_no        	varchar2(21);
  ls_dst_no_temp       	varchar2(21);  
  ls_temp			      varchar2(140);
  ls_temp_str	      varchar2(140);
  ls_temp_status    varchar2(10);
  ls_fee_type       varchar2(2);
  ls_fee_code       varchar2(2);
  ls_temp_rand      varchar2(21);
  ls_port_id_temp                varchar2(21);
  ls_port_id              varchar2(21);
  ls_status          varchar2(140);
  ls_cust_nickname        varchar2(50);
  ls_temp_nickname        varchar2(50);
  ls_cust_sex             varchar2(2);
  ls_integral             varchar2(21);
  ls_temp_integral             varchar2(21);  
  cust_session_status     varchar2(140);
  ln_temp_num                    number(8);
  ln_temp_rand_max               number(8);
  ln_temp2                       number(8);
  ln_temp                        number(8);
  ln_temp1                       number(8);
  ls_temp_num_swap               varchar2(21);
  ls_temp_session                varchar2(140);
  ls_recp_code_other             varchar2(140);
  ls_gsm_no_temp_dst             varchar2(21);
  ls_port_id_temp_sou            varchar2(21);
  ls_resp_code                   varchar2(200);

  m_cust                         mlogic_log_v_nomen%rowtype;
  m_search                       mlogic_search_temp%rowtype;

  ls_smscenterid                 varchar2(21);
  ls_act_code_action             varchar2(140):= '100';--注册指令
  ls_service_id                  varchar2(50);
  mlogic_collaborator_name       varchar2(100);
  ls_access_no                   varchar2(21);      --初始接入聊天室号码
  ls_chat_flag                   varchar2(1);       --聊天室标志编号
  ls_chat_catalog                varchar2(2);       --聊天室分类编号,'00'代表没有分类
  ln_chat_length                 number;            --聊天室编号长度
  ls_chat_header_id              varchar2(10);      --聊天室主题编号
  ls_chat_header                 varchar2(50);      --聊天室主题
  ls_chat_content                varchar2(140);     --聊天室主题内容,'00'代表没有
  ln_chat_max                    number := 30;      --一个聊天室的最多人数

  ls_chat_id                     varchar2(21);
  ls_chat_id_sou                 varchar2(21);
  ls_cust_city                  varchar2(20);
  ls_temp_city                  varchar2(20);
  ls_dst_no_function             varchar2(21);      --客户菜单功能接入号

  ln_num_temp_swap               number(8);
  ln_access_length               number(8);

  ls_sn                          varchar2(21);

  ln_temp_rand                   number(8);
  ln_temp_rand_max1              number(8);
  ln_temp_count                  number(8);

  m_song mlogic_dg_song%rowtype;
  ls_memo varchar2(140);
  ls_welcome varchar2(140):= '欢迎来到第二身份社区，请发送100加入您的心动之旅吧！本节目包月5元，客服电话：95803322。';

  --普通客户资料搜索
  cursor c_cust(v1 varchar2) is
         select * from mlogic_log_v_nomen where status = 'A' and cust_sex = v1
         order by integral desc;

  --客户搜索结果
  cursor c_search(v1 varchar2) is
      select * from mlogic_search_temp where port_id = v1 order by seq_no;

  cursor c_song is
      select * from mlogic_dg_song order by songcode;
      
  cursor c_cust_city(v1 varchar2) is
         select * from mlogic_log_v_nomen where status = 'A' and cust_city = v1
         order by integral desc;
  cursor c_cust_name(v1 varchar2) is
         select * from mlogic_log_v_nomen where status = 'A' and cust_nickname = v1
         order by integral desc;
  cursor c_cust_id(v1 varchar2) is
         select * from mlogic_log_v_nomen where status = 'A' and integral = v1
         order by integral desc;
  cursor c_city(v1 varchar2) is 
         select place from mlogic_city where code = v1 order by serialid;      

  cursor c_cust_chat is 
         select a.* from mlogic_log_v_chat a,t_telephonist_online b 
         where a.integral = b.id and a.status = 'A' 
         order by a.integral ;

      
begin
  out_resp_code := '0';
  --入参数赋值
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  --针对客户输入内容转换大写
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  --针对接入号的处理
  ls_dst_no   :=ltrim(rtrim(in_dst_no));

      if ls_dst_no like '095800%' then
         ls_smscenterid := '09580';
         ls_access_no := '095800';
      elsif ls_dst_no like '801800%' then
         ls_smscenterid := '8018';
         ls_access_no := '801800';
      end if;


  ls_fee_type := '01';
  ls_fee_code := '00';
  ls_service_id := 'PSW';

  --客户上行记录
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
  ls_gsm_no,
  '2',
  'PSW',
  '01',
  ls_out_act_code,
  ls_dst_no,
  SYSDATE,
  NULL);
  COMMIT;
  
  if ls_out_act_code = '00000'
    or (ls_out_act_code like 'QX%' and ls_out_act_code <> 'QXXQ')  then
    sp_mlogic_cancel_service(in_gsm_no,in_dst_no,in_act_code,out_resp_code);
    return;
  end if;

      
  if ls_out_act_code = '0000'  then
    delete from mlogic_chat_temp where gsm_no =ls_gsm_no;
    update mlogic_log_v_nomen set status ='S' where gsm_no =ls_gsm_no and status ='A';
    if sql%rowcount > 0 then
        ls_out_content := '您已取消本业务,从下月起不收费.咨询95803322';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
    else
        ls_out_content := '您没有本业务,咨询95803322';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
    end if;
    commit;
    return;
  end if;

  if ls_out_act_code = 'H' and --帮助
     ls_dst_no in ('095800','801800') then
      update mlogic_log_v_nomen  set cust_session_status = 'START'
         where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
      commit;  
      sp_saloon(ls_gsm_no,ls_dst_no,'5',ls_resp_code);
      return;
  end if;   
  
  --第二身份普通版本业务处理
  if ( ls_dst_no in ('095800','801800') ) or
     --第二身份号码段处理
     ( ( ls_dst_no like '0958001%' ) or ( ls_dst_no like '8018001%' ) )  or
     --聊天室号段
     ( ( ls_dst_no like '0958009_00__' ) or ( ls_dst_no like '8018009_00__') ) 
     then

     ls_port_id_temp := ls_dst_no;
     --判断客户的状态
     begin
      select port_id,integral,status,cust_nickname,cust_sex,cust_session_status,chat_id,cust_city,memo
      into   ls_port_id,ls_integral,ls_status,ls_cust_nickname,ls_cust_sex,ls_temp_session,ls_chat_id_sou,ls_cust_city,ls_memo
      from   mlogic_log_v_nomen
      where gsm_no = ls_gsm_no;
            ls_temp_status := 'OLD';
      exception when no_data_found then
            ls_temp_status := 'NEW';
      when others then
           ls_temp_status := 'ERROR';
           out_resp_code	 :=	'ERROR查询客户状态系统处理错误!';
           RETURN;
      end;

     --新用户或已注销用户发乱码进入时，提醒注册功能
     if  ( ls_temp_status = 'NEW' or ls_status = 'S' ) and
--         ( ls_out_act_code <> ls_act_code_action ) and
         ( ls_out_act_code not in ('100','200','300','84','500','600')) and
         ( ls_dst_no in ('095800','801800') ) THEN
         ls_out_content := ls_welcome;
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         commit;
         return;
     end if;
     
     --注册用户发100进入 
--     if  ( ls_out_act_code = ls_act_code_action ) and (ls_status = 'A') and
     if  ( ls_out_act_code in ('100','200','300','84','500','600')) and (ls_status = 'A') and
         ( ls_dst_no in ('095800','801800') ) then
        update mlogic_log_v_nomen  set cust_session_status = 'START'
           WHERE gsm_no = ls_gsm_no and service_id ='-LTQTXD';
         ls_out_content := '欢迎来到第二身份社区（5元/月），请回复代码开始游戏：
1搜索会员 
2娱乐之城
3个性设置
4聊天室
5帮助';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
       commit;
       return;    
     end if;     
     
     --新用户或已注销用户发100进入
--     if  ( ls_out_act_code = ls_act_code_action ) and 
     if  ( ls_out_act_code in ('100','200','300','84','500','600') ) and 
         ( ls_dst_no in ('095800','801800') ) THEN
         sp_saloon_adduser(ls_gsm_no,ls_dst_no,ls_out_act_code,ls_resp_code); 
         commit;              
         return;
     end if;    
     

     if  ( ls_out_act_code = '0' ) and--主页
         ( ls_dst_no in ('095800','801800') ) then
        update mlogic_log_v_nomen  set cust_session_status = 'START',status = 'A'
           WHERE gsm_no = ls_gsm_no and service_id ='-LTQTXD';

         ls_out_content := '欢迎来到第二身份社区（5元/月），请回复代码开始游戏：
1搜索会员 
2娱乐之城
3个性设置
4聊天室
5帮助';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
       commit;
       return;    
     end if;     

     if  ( ls_out_act_code = '9' ) and--返回
         ( ls_dst_no in ('095800','801800') ) then
        if (ls_temp_session = 'START' or ls_temp_session like 'START_') then--主页
          sp_saloon(ls_gsm_no,ls_dst_no,'0',ls_resp_code);
          return;
        end if;
        if ls_temp_session like 'START1%' then
          update mlogic_log_v_nomen  set cust_session_status = 'START'
            where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
          commit;  
          sp_saloon(ls_gsm_no,ls_dst_no,'1',ls_resp_code);
          return;
        end if;
        if ls_temp_session like 'START2%' then
          update mlogic_log_v_nomen  set cust_session_status = 'START'
            where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
          commit;  
          sp_saloon(ls_gsm_no,ls_dst_no,'2',ls_resp_code);
          return;
        end if;
        if ls_temp_session like 'START3%' then
          update mlogic_log_v_nomen  set cust_session_status = 'START'
            where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
          commit;  
          sp_saloon(ls_gsm_no,ls_dst_no,'3',ls_resp_code);
          return;
        end if;
        if ls_temp_session like 'START4%' then
          update mlogic_log_v_nomen  set cust_session_status = 'START'
            where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
          commit;  
          sp_saloon(ls_gsm_no,ls_dst_no,'4',ls_resp_code);
          return;
        end if;
        if ls_temp_session like 'START5%' then
          update mlogic_log_v_nomen  set cust_session_status = 'START'
            where gsm_no = ls_gsm_no and service_id ='-LTQTXD';
          commit;  
          sp_saloon(ls_gsm_no,ls_dst_no,'5',ls_resp_code);
          return;
        end if;
     end if;     


     if  ( ls_temp_session = 'START' ) and
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then

         update mlogic_log_v_nomen  set cust_session_status = 'START1'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '请选择条件进行搜索：
1按城市搜索 
2按性别搜索
3按昵称搜索
4按编号搜索
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    

     elsif  ( ls_temp_session = 'START' ) and
         ( ls_out_act_code = '2' ) and
         ( ls_dst_no in ('095800','801800') ) then

         update mlogic_log_v_nomen  set cust_session_status = 'START2'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '娱乐之城，乐在其中：
1点歌送歌
2性趣笑话
3心理测试
4淑女屋
0主页';


       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    

     elsif  ( ls_temp_session = 'START' ) and
         ( ls_out_act_code = '3' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START3'
           WHERE gsm_no = ls_gsm_no;
         
         ls_out_content := '个性设置，请选择：
1修改昵称
2修改性别
3修改城市
4修改表白
5查看资料
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    

     elsif  ( ls_temp_session = 'START' ) and
         ( ls_out_act_code = '4' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START4'
           WHERE gsm_no = ls_gsm_no;
         
         ls_out_content := '会员聊天室下设不同主题的包间，请挑选感兴趣的主题：
1红男绿女
2成人随想
3一夜迷情
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    

     elsif  ( ls_temp_session = 'START' ) and
         ( ls_out_act_code = '5' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START5'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '请选择你要了解的帮助信息：
1功能说明 
2注册
3注销
4资费
5客服
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    

     elsif  ( ls_temp_session = 'START' ) and
         ( ls_dst_no in ('095800','801800') ) then
        update mlogic_log_v_nomen  set cust_session_status = 'START',status = 'A'
           WHERE gsm_no = ls_gsm_no and service_id ='-LTQTXD';

         ls_out_content := '欢迎来到第二身份社区（5元/月），请回复代码开始游戏：
1搜索会员 
2娱乐之城
3个性设置
4聊天室
5帮助
';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
       commit;
       return;    
     end if;    

--搜索会员
	 if  ( ls_temp_session = 'START1' ) and
         ( ls_out_act_code = '2' ) and--按性别
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START12'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '按性别查询，请发送：
1搜索男会员
2搜索女会员
3所有会员
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     if  ( (ls_temp_session = 'START12' and--按性别搜会员,下一页,其他会员
           ls_out_act_code in ('1','2','3')) or 
           (ls_temp_session like 'START12_' and
           ls_out_act_code  = '5') or               
           (ls_temp_session like 'START12__' and
           ls_out_act_code = '3') or               
           (ls_temp_session like 'START12__1' and
           ls_out_act_code = '3')                
         ) 
         and
         ( ls_dst_no in ('095800','801800') ) then
         
         if ls_temp_session = 'START12' then
           update mlogic_log_v_nomen set cust_session_status = 'START12'||ls_out_act_code WHERE gsm_no = ls_gsm_no;         
           if ls_out_act_code = '1' then
              ls_temp := '男';
           elsif ls_out_act_code = '2' then
              ls_temp := '女';
           elsif ls_out_act_code = '3' then
              ls_temp := '0';
           end if;
         else
           update mlogic_log_v_nomen set cust_session_status = substr(cust_session_status,1,8) WHERE gsm_no = ls_gsm_no;                  
           if substr(ls_temp_session,8,1) = '1' then
              ls_temp := '男';
           elsif substr(ls_temp_session,8,1) = '2' then
              ls_temp := '女';
           elsif substr(ls_temp_session,8,1) = '3' then
              ls_temp := '0';
           end if;
         end if;  
         select nvl(count(*),0) into ln_temp_rand_max1 from mlogic_log_v_nomen;
         delete from mlogic_search_temp where port_id = ls_integral;
              ln_temp := 1;
              <<look_for_cust>>
              begin
                   select * into m_cust
                   from mlogic_log_v_nomen
                   where (ls_temp = '0' or cust_sex = ls_temp)
                   and sn = trunc(dbms_random.value(1,ln_temp_rand_max1)) and status='A' ;
              exception when others then
                   goto look_for_cust;
              end;
              insert into mlogic_search_temp values(ls_integral,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp);
              ln_temp := ln_temp + 1;
              if ln_temp = 5 then
                 commit;
              else
                 goto look_for_cust;
              end if;
           ls_temp_str := null;
           open c_search(ls_integral);
           loop
           fetch c_search into m_search;
           exit when c_search%notfound;
              ls_temp := to_char(m_search.seq_no) ||'.'||m_search.search_id||' '||m_search.cust_nickname||'
';
              ls_temp_str := ls_temp_str||ls_temp;
           end loop;
           close c_search;

         ls_out_content := '找到会员:
'||ls_temp_str||'5.下一页
9返回
0.主页';
        
           Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
           Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
           0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
           commit;
           out_resp_code	 :=	'0';
           return;
     end if;
     
     if  ( ls_temp_session = 'START1' ) and
         ( ls_out_act_code = '1' ) and--按城市
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START11'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '按城市搜索会员，请发送您所要搜索的城市区号，如深圳，即发送"0755"
9返回
0主页
';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( (ls_temp_session = 'START11' and--按城市搜会员,下一页,其他会员
           ls_out_act_code like '0%') or 
           (ls_temp_session like 'START11_' and
           ls_out_act_code  = '5') or         
           (ls_temp_session like 'START11__' and
           ls_out_act_code  = '3') or                           
           (ls_temp_session like 'START11__1' and
           ls_out_act_code = '3')                
         ) 
         and
         ( ls_dst_no in ('095800','801800') ) then
         
         if ls_temp_session = 'START11' then
           update mlogic_log_v_nomen set 
           cust_session_status = 'START111',page = 0 WHERE gsm_no = ls_gsm_no;
           ls_temp_city := ls_out_act_code;
           delete from mlogic_search_temp2 where port_id = ls_integral;
           insert into mlogic_search_temp2 values(ls_integral,ls_temp_city,1);
           ln_temp := 0;  
         else
           update mlogic_log_v_nomen set 
           cust_session_status = 'START111' WHERE gsm_no = ls_gsm_no;         
           select search_str into ls_temp_city from mlogic_search_temp2 
             where port_id = ls_integral;
           select page into ln_temp from mlogic_log_v_nomen where gsm_no = ls_gsm_no;                       
         end if;  

         delete from mlogic_search_temp where port_id = ls_integral;
         ls_temp_str := '';
         ln_temp1 := 1;
         ln_temp_num :=0;
         open c_cust_city(ls_temp_city);
         loop
           fetch c_cust_city into m_cust;
           ln_temp2 := c_cust_city%rowcount;                               
           exit when c_cust_city%notfound;
           if (ln_temp1 > ln_temp*4) and (ln_temp1 <= (ln_temp + 1)*4) then 

             ln_temp_num := ln_temp_num + 1;
             ls_temp := to_char(ln_temp_num) ||'.'||m_cust.integral||' '||m_cust.cust_nickname||'
';
             insert into mlogic_search_temp values(ls_integral,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp_num);

             ls_temp_str := ls_temp_str ||ls_temp;
           end if;  
           if ln_temp1 > (ln_temp + 1)*4 then
             exit;
           end if;  
           ln_temp1 := ln_temp1 +1;
         end loop;
         close c_cust_city;
         
         update mlogic_log_v_nomen set page = ln_temp + 1 where gsm_no = ls_gsm_no;
        if ln_temp2 <= (ln_temp +1)*4 then          
          update mlogic_log_v_nomen set page = 0 where gsm_no = ls_gsm_no;        
        end if; 
        ls_out_content := '找到会员:
'||ls_temp_str||'5.下一页
9返回
0.主页';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         commit;
         return;
     end if;

     if  ( ls_temp_session = 'START1' ) and
         ( ls_out_act_code = '3' ) and--按昵称
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START13'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '按昵称查找会员，请回复会员昵称，如对方昵称为"小明"，直接回复"小明"。
1返回
2主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( (ls_temp_session = 'START13' and--按昵称搜会员,下一页,其他会员
           ls_out_act_code is not null) or 
           (ls_temp_session like 'START13_' and
           ls_out_act_code  = '5') or               
           (ls_temp_session like 'START13__' and
           ls_out_act_code  = '3') or                
           (ls_temp_session like 'START13__1' and
           ls_out_act_code  = '3')                
         ) 
         and
         ( ls_dst_no in ('095800','801800') ) then
         
         if ls_temp_session = 'START13' then
           update mlogic_log_v_nomen set 
           cust_session_status = 'START131',page = 0 WHERE gsm_no = ls_gsm_no;
           ls_temp_nickname := ls_out_act_code;
           delete from mlogic_search_temp2 where port_id = ls_integral;
           insert into mlogic_search_temp2 values(ls_integral,ls_temp_nickname,3);
           ln_temp := 0;  
         else
           update mlogic_log_v_nomen set 
           cust_session_status = 'START131' WHERE gsm_no = ls_gsm_no;         
           select search_str into ls_temp_nickname from mlogic_search_temp2 
             where port_id = ls_integral;
           select page into ln_temp from mlogic_log_v_nomen where gsm_no = ls_gsm_no;                       
         end if;  

         delete from mlogic_search_temp where port_id = ls_integral;
         ls_temp_str := '';
         ln_temp1 := 1;
         ln_temp_num :=0;
         open c_cust_name(ls_temp_nickname);
         loop
           fetch c_cust_name into m_cust;
           ln_temp2 := c_cust_name%rowcount;                                          
           exit when c_cust_name%notfound;
           if (ln_temp1 > ln_temp*4) and (ln_temp1 <= (ln_temp + 1)*4) then 

             ln_temp_num := ln_temp_num + 1;
             ls_temp := to_char(ln_temp_num) ||'.'||m_cust.integral||' '||m_cust.cust_nickname||'
';
             insert into mlogic_search_temp values(ls_integral,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp_num);

             ls_temp_str := ls_temp_str ||ls_temp;
           end if;  
           if ln_temp1 > (ln_temp + 1)*4 then
             exit;
           end if;  
           ln_temp1 := ln_temp1 +1;
         end loop;
         close c_cust_name;
     
         update mlogic_log_v_nomen set page = ln_temp + 1 where gsm_no = ls_gsm_no;

        if ln_temp2 <= (ln_temp +1)*4 then          
          update mlogic_log_v_nomen set page = 0 where gsm_no = ls_gsm_no;        
        end if; 
        ls_out_content := '找到会员:
'||ls_temp_str||'5.下一页
9返回
0.主页';
        
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         commit;
         return;
     end if;


     if  ( ls_temp_session = 'START1' ) and
         ( ls_out_act_code = '4' ) and--按编号
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START14'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '按编号查找会员，请回复会员编号，如对方编号为"100007"，直接回复"100007"。
1返回
2主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if   ((ls_temp_session = 'START14') --按编号搜会员,下一页,其他会员
            or 
           (ls_temp_session like 'START14_' and
           ls_out_act_code  = '5') or               
           (ls_temp_session like 'START14__' and
           ls_out_act_code  = '3') or                
           (ls_temp_session like 'START14__1' and
           ls_out_act_code  = '3')                
         ) 
         and
         ( ls_dst_no in ('095800','801800') ) then
         
         if ls_temp_session = 'START14' then
           update mlogic_log_v_nomen set 
           cust_session_status = 'START141',page = 0 WHERE gsm_no = ls_gsm_no;
           ls_temp_integral := ls_out_act_code;
           delete from mlogic_search_temp2 where port_id = ls_integral;
           insert into mlogic_search_temp2 values(ls_integral,ls_temp_integral,4);
           ln_temp := 0;  
         else
           update mlogic_log_v_nomen set 
           cust_session_status = 'START141' WHERE gsm_no = ls_gsm_no;         
           select search_str into ls_temp_integral from mlogic_search_temp2 
             where port_id = ls_integral;
           select page into ln_temp from mlogic_log_v_nomen where gsm_no = ls_gsm_no;                       
         end if;  

         delete from mlogic_search_temp where port_id = ls_integral;
         ls_temp_str := '';
         ln_temp1 := 1;
         ln_temp_num :=0;
         open c_cust_id(ls_temp_integral);
         loop
           fetch c_cust_id into m_cust;
           ln_temp2 := c_cust_id%rowcount;                                          
           exit when c_cust_id%notfound;
           if (ln_temp1 > ln_temp*4) and (ln_temp1 <= (ln_temp + 1)*4) then 

             ln_temp_num := ln_temp_num + 1;
             ls_temp := to_char(ln_temp_num) ||'.'||m_cust.integral||' '||m_cust.cust_nickname||'
';
             insert into mlogic_search_temp values(ls_integral,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp_num);

             ls_temp_str := ls_temp_str ||ls_temp;
           end if;  
           if ln_temp1 > (ln_temp + 1)*4 then
             exit;
           end if;  
           ln_temp1 := ln_temp1 +1;
         end loop;
         close c_cust_id;
     
         update mlogic_log_v_nomen set page = ln_temp + 1 where gsm_no = ls_gsm_no;
        if ( ls_temp_str = '' ) or ( ls_temp_str is null ) then        
         ls_out_content := '没有找到。
9返回'||'
0主页';
        else        
         ls_out_content := '找到会员:
'||ls_temp_str||'9返回'||'
0主页';
        end if; 
        
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         commit;
         return;
     end if;


     if   (ls_temp_session like 'START1__')  and
          (ls_out_act_code in ('1','2','3','4')) and--搜会员
         ( ls_dst_no in ('095800','801800') ) then
         
        update mlogic_log_v_nomen set cust_session_status = ls_temp_session||ls_out_act_code WHERE gsm_no = ls_gsm_no;         

        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = ls_out_act_code;
        if sql%notfound then
          ls_out_content :='数字输入无相应朋友,请输入正确的数字编号.';
        else
          select cust_nickname,cust_sex,cust_city,integral 
            into ls_cust_nickname,ls_cust_sex,ls_cust_city,ls_integral 
            from   mlogic_log_v_nomen where integral = m_search.search_id;
            open c_city(ls_cust_city);
            fetch c_city into ls_temp;
            if c_city%notfound then
              ls_temp := ls_cust_city;
            end if;  
            close c_city;
          ls_out_content := '编号：
'||ls_integral||'
性别:'||ls_cust_sex||'
城市:'||ls_temp||'
1个人表白
2对话
3其他会员
9返回
0主页';
        end if;

        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;
     
     if  ( ls_temp_session like 'START1___') and
         ( ls_out_act_code = '1') and--个人表白
         ( ls_dst_no in ('095800','801800') ) then
         
        update mlogic_log_v_nomen set cust_session_status = ls_temp_session||ls_out_act_code WHERE gsm_no = ls_gsm_no;         
        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = substr(ls_temp_session,9,1);
        select memo into ls_temp from mlogic_log_v_nomen 
          where integral = m_search.search_id;
        if ( ls_temp_session like 'START14__')  then
        ls_out_content := m_search.cust_nickname||'的表白：
'||ls_temp||'
1 对话
9返回
0主页';
        else
        ls_out_content := m_search.cust_nickname||'的表白：
'||ls_temp||'
1 对话
3其他会员
9返回
0主页';
       end if;
        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;

     if  ( ((ls_temp_session like 'START1___') and
           ls_out_act_code = '2') or 
         ( (ls_temp_session like 'START1___1') and
           ls_out_act_code = '1'))--对话
         and
         ( ls_dst_no in ('095800','801800') ) then
/*        update mlogic_log_v_nomen set cust_session_status = ls_temp_session||ls_out_act_code WHERE gsm_no = ls_gsm_no;         */
        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = substr(ls_temp_session,9,1);
        ls_dst_no := ls_access_no ||m_search.search_id;
        ls_out_content := '你可以回复信息与'||m_search.cust_nickname||'(ID:'||m_search.search_id||')聊天了，与其他会员聊天请发送3到095800';
        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;
     
     if  ( ls_temp_session like 'START1%' ) and--返回或错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'1',ls_resp_code);
         return;
     end if;    

--娱乐之城
 --点歌
     if  ( ls_temp_session = 'START2' ) and
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START21'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '点歌请发送DG*歌曲编号*座机或对方手机到'||ls_smscenterid||'3。（3元/首，发送不成功不收费）
1查询歌曲
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START21' or ls_temp_session = 'START211' ) and
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START211'
           WHERE gsm_no = ls_gsm_no;
         select count(*) into ln_temp from mlogic_dg_song;
         ln_temp_num := trunc(dbms_random.value(1,ln_temp-3));  
         ln_temp := 0;
         ls_temp_str := '';
         open c_song;
           loop
             fetch c_song into m_song;
             exit when c_song%notfound;
             ln_temp := ln_temp +1;
             if ln_temp > ln_temp_num + 3 then
               exit;
             end if;
             if ln_temp >= ln_temp_num then
                ls_temp := m_song.songcode||m_song.songname||';';
                ls_temp_str := ls_temp_str||ls_temp;
             end if;
           end loop;
         close c_song;
         ls_out_content := '查询歌曲：
         '||ls_temp_str||'
1下一页
9返回
0主页';
                
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START21') and--错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START2'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'1',ls_resp_code);
         return;
      end if;   
     if  ( ls_temp_session = 'START211' ) and--错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START21'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'1',ls_resp_code);
         return;
      end if;   
--点歌完成

--性趣笑话
     if  ( ls_temp_session = 'START2' ) and
         ( ls_out_act_code = '2' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START22'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '性趣笑话，搞笑非常，每天1－2条，每条0.5元
1定制
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START22') and--订制
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START221'
           WHERE gsm_no = ls_gsm_no;
         commit;
         ls_dst_no_temp := ls_smscenterid ||'501';  
         sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);  
         if ls_resp_code = 'OK' then
           ls_out_content := '您已经成功定制了性趣笑话，
9返回
0主页';
         else
           ls_out_content := '您定制性趣笑话不成功，
9返回
0主页';
         end if;           
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START22' ) and--错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START2'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'2',ls_resp_code);
         return;
      end if;   

     if  ( ls_temp_session = 'START221') and--错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START2'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'2',ls_resp_code);
         return;
      end if;   
--性趣笑话完成      

--心理测试
     if  ( ls_temp_session = 'START2' ) and
         ( ls_out_act_code = '3' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START23'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '了解自我，保持自信，欢迎参加心理测试。每条0.5元
1开始测试
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START23') and--开始测试
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then
         
         ls_dst_no_temp := ls_smscenterid ||'55';  
         sp_xl(ls_gsm_no,ls_dst_no_temp,'XL',ls_resp_code);  
         return;    
     end if;
      
     if  ( ls_temp_session = 'START23' ) and--错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START2'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'3',ls_resp_code);
         return;
     end if;   
      
--心理测试完成      

--淑女屋

     if  (( ls_temp_session = 'START2'  and 
            ls_out_act_code = '4' ) or 
           (ls_temp_session = 'START24' and
           ls_out_act_code  = '4') or               
           (ls_temp_session like 'START24_' and
           ls_out_act_code  = '3') or                
           (ls_temp_session like 'START24_1' and
           ls_out_act_code  = '3')                
         ) 
         and
         ( ls_dst_no in ('095800','801800') ) then
         
         if ls_temp_session = 'START2' then
           update mlogic_log_v_nomen set 
           cust_session_status = 'START24',page = 0 WHERE gsm_no = ls_gsm_no;
           ln_temp := 0;  
         else
           update mlogic_log_v_nomen set 
           cust_session_status = 'START24' WHERE gsm_no = ls_gsm_no;         
           select page into ln_temp from mlogic_log_v_nomen where gsm_no = ls_gsm_no;                       
         end if;  

         delete from mlogic_search_temp where port_id = ls_integral;
         ls_temp_str := '';
         ln_temp1 := 1;
         ln_temp_num :=0;
         open c_cust_chat;
         loop
           fetch c_cust_chat into m_cust;
           ln_temp2 := c_cust_chat%rowcount;                                          
           exit when c_cust_chat%notfound;
           if (ln_temp1 > ln_temp*3) and (ln_temp1 <= (ln_temp + 1)*3) then 

             ln_temp_num := ln_temp_num + 1;
             ls_temp := to_char(ln_temp_num) ||'.'||m_cust.integral||' '||m_cust.cust_nickname||'
';
             insert into mlogic_search_temp values(ls_integral,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp_num);

             ls_temp_str := ls_temp_str ||ls_temp;
           end if;  
           if ln_temp1 > (ln_temp + 1)*3 then
             exit;
           end if;  
           ln_temp1 := ln_temp1 +1;
         end loop;
         close c_cust_chat;
     
         update mlogic_log_v_nomen set page = ln_temp + 1 where gsm_no = ls_gsm_no;

        if ln_temp2 <= (ln_temp +1)*3 then          
          update mlogic_log_v_nomen set page = 0 where gsm_no = ls_gsm_no;        
        end if; 
 
        select count(*) into ln_temp_count 
        from mlogic_log_v_chat a,t_telephonist_online b 
         where a.integral = b.id and a.status = 'A';        
        if ln_temp_count = 0 then
        ls_out_content := '淑女们刚刚出去逛街了，现正在回家的路上，5分钟后就到，请稍后再来做客。
9返回
0.主页';
        else        
        ls_out_content := '现有'||ln_temp_count||'位淑女等着你哦，请选择：
'||ls_temp_str||'4.下一页
9返回
0.主页';
        end if;
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         commit;
         return;
     end if;

     if   (ls_temp_session = 'START24')  and
          (ls_out_act_code in ('1','2','3')) and--选择淑女
         ( ls_dst_no in ('095800','801800') ) then
         
        update mlogic_log_v_nomen set cust_session_status = ls_temp_session||ls_out_act_code WHERE gsm_no = ls_gsm_no;         

        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = ls_out_act_code;
        if sql%notfound then
          ls_out_content :='数字输入无相应朋友,请输入正确的数字编号.';
        else
          select cust_nickname,cust_sex,cust_city,integral 
            into ls_cust_nickname,ls_cust_sex,ls_cust_city,ls_integral 
            from   mlogic_log_v_chat where integral = m_search.search_id;
            open c_city(ls_cust_city);
            fetch c_city into ls_temp;
            if c_city%notfound then
              ls_temp := ls_cust_city;
            end if;  
            close c_city;
          ls_out_content := '编号：
'||ls_integral||'
性别:'||ls_cust_sex||'
城市:'||ls_temp||'
1个人表白
2对话
3其他会员
9返回
0主页';
        end if;

        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;
     
     if  ( ls_temp_session like 'START24_') and
         ( ls_out_act_code = '1') and--个人表白
         ( ls_dst_no in ('095800','801800') ) then
         
        update mlogic_log_v_nomen set cust_session_status = ls_temp_session||ls_out_act_code WHERE gsm_no = ls_gsm_no;         
        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = substr(ls_temp_session,8,1);
        select memo into ls_temp from mlogic_log_v_chat 
          where integral = m_search.search_id;
        ls_out_content := m_search.cust_nickname||'的表白：
'||ls_temp||'
1 对话
3其他会员
9返回
0主页';
        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;

     if  ( ((ls_temp_session like 'START24_') and
           ls_out_act_code = '2') or 
         ( (ls_temp_session like 'START24_1') and
           ls_out_act_code = '1'))--对话
         and
         ( ls_dst_no in ('095800','801800') ) then

        select * into m_search from mlogic_search_temp where port_id = ls_integral
          and to_char(seq_no) = substr(ls_temp_session,8,1);
        ls_dst_no := ls_access_no ||m_search.search_id;
        ls_out_content := '你可以回复信息与'||m_search.cust_nickname||'(ID:'||m_search.search_id||')聊天了，与淑女聊天信息每条0.1元。想与其他淑女聊天请发3到095800。';
        insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values
        (sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
     end if;
     
    
--淑女屋完成      
     if  ( ls_temp_session like 'START2%' ) and--返回或错误
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START'
           WHERE gsm_no = ls_gsm_no;
         commit;
         sp_saloon(ls_gsm_no,ls_dst_no,'2',ls_resp_code);
         return;
     end if;   




--聊天室
     if   ls_temp_session = 'START4'  and
          ls_out_act_code in('1','2','3' ) and
          ls_dst_no in ('095800','801800')  then
         update mlogic_log_v_nomen  set cust_session_status = 'START4'||ls_out_act_code
           WHERE gsm_no = ls_gsm_no;
         commit;  

            IF ls_out_act_code = '1' THEN
               ls_chat_header_id              := '1';
               ls_chat_header                 := '红男绿女';
               ls_chat_content                := '00';
            ELSIF ls_out_act_code = '2' THEN
                  ls_chat_header_id              := '2';
                  ls_chat_header                 := '成人随想';
                  ls_chat_content                := '00';
            ELSIF ls_out_act_code = '3' THEN
                  ls_chat_header_id              := '3';
                  ls_chat_header                 := '一夜迷情';
                  ls_chat_content                := '00';
            END IF;
            ls_chat_flag                  := '1';
            ls_chat_catalog                := '00';
            ln_chat_length                 := 1;
            ln_chat_max                    := 30;
            
            sp_get_chat_id(ls_chat_flag, --9(1) 1
            ls_chat_catalog,           --01,02(酒吧代码) **
            ln_chat_length,             --1,固定
            ls_chat_header_id,          --91**#$ # 主题编号
            ln_chat_max,                --人数
            ls_chat_header,             --聊天主题,系统聊天
            ls_chat_content,            --欢迎词
            ls_chat_id);                --输出
            
            if substr(ls_chat_id,1,5) = 'ERROR' then
               out_resp_code := 'sp_get_chat_id'||ls_chat_id;
            else
                sp_chat(ls_gsm_no,
                ls_dst_no||ls_chat_id,        --暂时不判断
                'ACCESS_CHAT',
                ls_access_no,
                ls_chat_id,
                ls_resp_code);
                out_resp_code := ls_resp_code;
            end if;
            return;
     end if;
            
     IF  (ls_dst_no like (ls_access_no||'9%')) THEN
       ls_chat_id := substr(ls_dst_no,7);
       sp_chat(ls_gsm_no,ls_dst_no,ls_out_act_code,ls_access_no,ls_chat_id,ls_resp_code);
       out_resp_code := ls_resp_code;
       if ls_resp_code = 'TZ' then
        ls_dst_no := ls_access_no;
        update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;        
        commit ;  
        sp_saloon(ls_gsm_no,ls_dst_no,'4',ls_resp_code);        
        return;
       end if;
       return;  
     END IF;
            
            
     --注册用户点对点聊天
     if ( ls_temp_status = 'OLD') and
           ( ( ls_dst_no like '0958001%') or ( ls_dst_no like '8018001%') ) and
           ( length(ls_dst_no) = 12 )  then
           if ls_status = 'S' then--已注销用户点对点聊天时
             update mlogic_log_v_nomen  set cust_session_status = 'START',status = 'A',
             tran_date = sysdate
             WHERE gsm_no = ls_gsm_no and service_id ='-LTQTXD';
           end if ; 
           
           ls_out_content := ls_out_act_code;
           begin
                select gsm_no
                into ls_gsm_no_temp_dst
                from mlogic_log_v_nomen
                where port_id = ls_dst_no and status ='A';
                Insert into
                p_smsswitch
                (sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
                data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
                Values
                (sid_seq.nextval,'cmims','0',ls_port_id,ls_gsm_no_temp_dst,ls_out_content,ls_smscenterid,
                0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
           exception
                when others then
                ls_out_content := '您输入的ID号('||ls_dst_no||')不存在';
                Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
                data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
                Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
                0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
           end;
           commit;
           return;
     end if;      
     --非注册用户发信息给注册用户
     if ( ls_temp_status = 'NEW' ) and
        ( (ls_dst_no like '0958001%') or (ls_dst_no like '8018001%') ) and
        ( length(ls_dst_no) = 12 )  THEN
        begin
          select gsm_no into ls_gsm_no_temp_dst from mlogic_log_v_nomen 
          where port_id = ls_dst_no and status ='A';
          ls_out_content := ls_out_act_code||'(消息来自'||ls_gsm_no||')';
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
             Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no_temp_dst,ls_out_content,ls_smscenterid,
             0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
 
          ls_out_content := ls_welcome;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
             Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
             0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        exception
          when others then
          ls_out_content := '您输入的ID号('||ls_dst_no||')不存在';
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
             Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
             0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        end;
        commit;
        return;
     end if; 
     
--个性设置
     if  ( ls_temp_session = 'START3' ) and
         ( ls_out_act_code = '1' ) and--修改昵称
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START31'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '修改昵称，请直接回复新昵称（昵称的第一个字不能为数字，且不能超过4个字）。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START31' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_nickname = ls_out_act_code
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '您现在的昵称是'||ls_out_act_code||'。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START3' ) and
         ( ls_out_act_code = '2' ) and--修改性别
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START32'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '修改性别请回复：
1男
2女
';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START32' ) and
         ( ls_dst_no in ('095800','801800') ) then
         if ls_out_act_code = '1' then
           ls_temp := '男';
         else
           ls_temp := '女';
         end if;  
         update mlogic_log_v_nomen  set cust_sex = ls_temp
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '您现在的性别是'||ls_temp||'。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START3' ) and
         ( ls_out_act_code = '3' ) and--修改城市
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START33'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '修改城市，请发送您所在的城市区号，如深圳，即发送"0755"。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START33' ) and
         ( ls_dst_no in ('095800','801800') ) then
            open c_city(ls_out_act_code);
            fetch c_city into ls_temp;
            if c_city%notfound then
              ls_out_content:='区号错误，请从新输入。
9返回
0主页';

            else
              update mlogic_log_v_nomen  set cust_city = ls_out_act_code
                WHERE gsm_no = ls_gsm_no;
              ls_out_content := '你所在的城市是'||ls_temp||'。
9返回
0主页';
            end if;  
            close c_city;
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START3' ) and
         ( ls_out_act_code = '4' ) and--修改表白
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START34'
         WHERE gsm_no = ls_gsm_no;
         ls_out_content := '修改表白：请直接发送你的表白（第一个字不能为数字，且不得超过40个字）。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START34' ) and
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set memo = ls_out_act_code
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '你的表白:
'||ls_out_act_code||'         
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START3' ) and
         ( ls_out_act_code = '5' ) and--查看资料
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START35'
         WHERE gsm_no = ls_gsm_no;
         ls_out_content := '编号：'||ls_integral||'
昵称：'||ls_cust_nickname||'
性别：'||ls_cust_sex||'
城市：'||ls_cust_city||'
1查看表白
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START35' ) and
         ( ls_out_act_code = '1' ) and--查看表白
         ( ls_dst_no in ('095800','801800') ) then
         ls_out_content := '你的表白:
'||ls_memo||'         
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

--帮助
     if  ( ls_temp_session = 'START5' ) and
         ( ls_out_act_code = '1' ) and--功能说明
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START51'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '功能说明：
1搜索会员 
2娱乐之城
3个性设置
4聊天室
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START51' ) and
         ( ls_out_act_code = '1' ) and
         ( ls_dst_no in ('095800','801800') ) then
         ls_out_content := '搜索会员可根据会员的所在的城市、性别、昵称、编号等进行搜索。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START51' ) and
         ( ls_out_act_code = '2' ) and
         ( ls_dst_no in ('095800','801800') ) then
         ls_out_content := '娱乐之城可根据栏目具体内容，按提示进行操作即可。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START51' ) and
         ( ls_out_act_code = '3' ) and
         ( ls_dst_no in ('095800','801800') ) then
         ls_out_content := '会员可根据自己的实际情况设置昵称、性别、城市、自我表白。请按提示设置。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START51' ) and
         ( ls_out_act_code = '4' ) and
         ( ls_dst_no in ('095800','801800') ) then
         ls_out_content := '进入聊天室请按提示操作，离开聊天室请发送"TZ"。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;

     if  ( ls_temp_session = 'START5' ) and
         ( ls_out_act_code = '2' ) and--注册
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START52'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '注册请发送短信100到095800
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START5' ) and
         ( ls_out_act_code = '3' ) and--注销
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START53'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '注销请发送短信0000到095800。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START5' ) and
         ( ls_out_act_code = '4' ) and--资费
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START54'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '包月5元，进入聊天室聊天，每接收一条短信加收0.1元。娱乐之城按具体节目收费。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
     
     if  ( ls_temp_session = 'START5' ) and
         ( ls_out_act_code = '5' ) and--客服
         ( ls_dst_no in ('095800','801800') ) then
         update mlogic_log_v_nomen  set cust_session_status = 'START55'
           WHERE gsm_no = ls_gsm_no;
         ls_out_content := '客服电话95803322（市话收费）。
9返回
0主页';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);         
       commit;
       return;    
     end if;
         

--用户输入错误,作返回处理
      sp_saloon(ls_gsm_no,ls_dst_no,'9',ls_resp_code);           
else
      out_resp_code := 'ERROR';
      ls_out_content := '接入号为'||ls_access_no||'!'||ls_welcome;        
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_access_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit ;
end if;

--其他错误异常处理
exception when others then
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
	    ls_out_content := '用户输入错误s'||sqlcode||sqlerrm;
	    dbms_output.put_line(to_char(sqlcode));
      dbms_output.put_line(sqlerrm);
      rollback;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit ;
      return;
end ;
/
show errors;
