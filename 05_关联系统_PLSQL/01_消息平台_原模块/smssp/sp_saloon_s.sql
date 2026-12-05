-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_saloon_s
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

is
  ls_gsm_no        	varchar2(21);
  ls_gsm_no_temp   	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);
  ls_temp_content	  varchar2(140);
  ls_out_response  	varchar2(10);
  ls_dst_no        	varchar2(21);
  
  ls_temp			      varchar2(140);
  ls_temp_str	      varchar2(140);
  ls_temp_status    varchar2(10);
  ls_fee_type       varchar2(2);
  ls_fee_code       varchar2(2);
  ls_temp_rand      varchar2(21);
  
   
  ls_port_id_095800              varchar2(21);
  ls_temp_status_095800          varchar2(140);
  ls_cust_nickname_095800        varchar2(140);
  ls_cust_sex_095800             varchar2(2);
  ls_integral_095800             varchar2(21);
  
  cust_session_status_095800     varchar2(140);
    
  ln_temp_num       number(8);
  ls_temp_sn        number(8);
  ln_temp_rand_max  number(8);
  ln_temp_i         number(8);
  
  ln_temp           number(8);
  ln_temp1          number(8);
  
  ln_temp_num_swap  varchar2(21);
  ls_temp_session   varchar2(140);
  
  ls_recp_code_other varchar2(140);
  
  ls_gsm_no_temp_dst varchar2(21);
  ls_port_id_temp_sou varchar2(21);
  
  ls_resp_code varchar2(200);
  
  m_cust   mlogic_log_v_nomen%rowtype;
  m_search     mlogic_search_temp%rowtype;  
  
  ls_smscenterid varchar2(21);
    
--  ls_access_no  varchar2(20):= '095800';--初始接入聊天室号码
  ls_access_no  varchar2(20);--初始接入聊天室号码
  ls_chat_flag varchar2(1) := '1';--聊天室标志编号(1,3系统聊天室,2,4自建聊天室)
  ls_chat_catalog varchar2(2) := '99';--聊天室分类编号
  ln_chat_length number := 1;--聊天室编号长度
  ls_chat_header_id varchar2(10) := '0';--聊天室主题编号
  ls_chat_header varchar2(50) := '根据地会员';--聊天室主题
--  ls_chat_content varchar2(300):= '00';--聊天室主题内容,'00'代表没有
  ls_chat_content varchar2(300):='为什么幸福总是别人手里的花朵,而你的爱情总是不发芽?没事,聊天室里有许多等爱的人.你随便挑一个吧.';
  ln_chat_max number := 30;--一个聊天室的最多人数
  
  ln_access_length number(2);
  ls_chat_id varchar2(8);
    
   cursor c_cust(v1 varchar2) is
      select * from mlogic_log_v_nomen where status = 'A' and cust_sex = v1 
      order by integral;   

   cursor c_search(v1 varchar2) is
      select * from mlogic_search_temp where port_id = v1 order by seq_no;   

      
begin

  out_resp_code := 'OK';
  --入参数赋值
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  --针对客户输入内容转换大写
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  --针对接入号的处理
  ls_dst_no   :=ltrim(rtrim(in_dst_no));
  
  ls_access_no := substr(ls_dst_no,1,6);
  
  ln_access_length := length(ls_access_no);
  
  ls_smscenterid := substr(ls_dst_no,1,6);
     
  --客户接入号码判断
  
  --判断用户第二身份注册
  begin 
      select port_id,integral,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_integral_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,ls_temp_session
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      ls_temp_status := 'OLD';
  exception when no_data_found then
      ls_temp_status := 'NEW';
  when others then
      ls_temp_status := 'ERROR';
      out_resp_code	 :=	'-1查询客户状态系统处理错误!';
  end;
  
  --新用户第二身份注册业务处理
  if ls_temp_status = 'NEW' and ( ls_out_act_code = 'X' ) and ls_dst_no = '095800' THEN
      select trunc(dbms_random.value(1,5)) into ls_temp_rand from dual;
      select nickname_desc into ls_temp from mlogic_chat_nickname where nickname_id = ls_temp_rand;
      select nvl(max(integral),958000)+1 into ln_temp_num from mlogic_log_v_nomen;
      select nvl(max(sn),958000) into ls_temp_sn from mlogic_log_v_nomen;
      ln_temp_num_swap := '095800'||ln_temp_num;
      insert into mlogic_log_v_nomen
      VALUES (ls_gsm_no,'AQD','YXAQAI',ln_temp_num_swap,SYSDATE,'A',SYSDATE,ln_temp_num,NULL,NULL,ls_temp,'START',NULL,'男',null,null,null,null,null,null,0,'N');
      commit;

      ls_out_content := '你的第二身份号是:'||ln_temp_num||'(最后6位是你的ID号)';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit ;
      ls_out_content := 'S搜索会员Q修改会员资料L聊天室R自建聊天室H客户帮助';
      ls_fee_type := '01';
      ls_fee_code := '00';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit ;  
      return;
  END IF;    
  IF ls_temp_status = 'OLD' and ( ls_out_act_code = 'X' ) and ls_dst_no = '095800' THEN
      ls_out_content := 'S搜索会员Q修改会员资料L聊天室R自建聊天室H客户帮助';
      ls_fee_type := '01';
      ls_fee_code := '00';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      commit ;   
      return;
  END IF;
      
  IF ls_temp_status = 'OLD' and ls_out_act_code = 'S' 
      and ls_temp_session = 'START' and ls_dst_no = '095800' THEN
      ls_out_content := 'A男会员 B女会员';
      ls_fee_type := '01';
      ls_fee_code := '00';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);

      commit ;   
      return;
  END IF;
      
  IF ls_temp_status = 'OLD' and ls_out_act_code in('A','B','N')
      and ls_temp_session = 'START' and ls_dst_no = '095800' THEN
      if ls_out_act_code in('A','B') then
        if ls_out_act_code = 'A' then
           ls_temp := '男';
        else
           ls_temp := '女';
        end if;
        --update mlogic_log_v_nomen set cust_session_status = 'START_SEARCH' WHERE gsm_no = ls_gsm_no;     
        delete from mlogic_search_temp where port_id = ls_integral_095800;
        ln_temp := 1;
        open c_cust(ls_temp);
          loop
            fetch c_cust into m_cust;
            exit when c_cust%notfound;
              insert into mlogic_search_temp values(ls_integral_095800,m_cust.integral,
              m_cust.cust_sex,m_cust.cust_nickname,ln_temp); 
              ln_temp := ln_temp + 1;
          end loop;
        close c_cust;
        commit;
      end if ; 

     if ls_out_act_code in('A','B') then
       ln_temp := 0;
     else
       select page into ln_temp from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
     end if;    
     ls_temp_str := '';
     ln_temp1 := 1;
     open c_search(ls_integral_095800);
     loop
       fetch c_search into m_search;
       exit when c_search%notfound;
       if (ln_temp1 > ln_temp*4) and (ln_temp1 <= (ln_temp + 1)*4) then  
         ls_temp := to_char(m_search.seq_no) ||'.'||m_search.search_id||' '||m_search.cust_nickname;
         ls_temp_str := ls_temp_str ||ls_temp;
       end if;  
       ln_temp1 := ln_temp1 + 1;
     end loop;
     close c_search;
     
     update mlogic_log_v_nomen set page = ln_temp + 1 where gsm_no = ls_gsm_no;
   
     ls_out_content := '会员名单:'||ls_temp_str||' N下一页';
     ls_fee_type := '01';ls_fee_code := '00';
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
     commit;
     return;
  END IF;   
     

  IF ls_temp_status = 'OLD' and ( ls_out_act_code = 'Q' ) 
    and ls_temp_session = 'START' and  ls_dst_no = '095800'  THEN
      ls_fee_type := '01';
      ls_fee_code := '00';
      ls_out_content := '你的资料:'||ls_cust_nickname_095800||',会员号'||ls_integral_095800||','||ls_cust_sex_095800||'.修改资料请发Q*新昵称(不超过5个字)和性别代码(男1女0);如Q*好男人1.发X返回主菜单';
      update mlogic_log_v_nomen set cust_session_status = 'START_Q' WHERE gsm_no = ls_gsm_no;
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit;
      return;
  END IF;
        
  IF ls_temp_status = 'OLD' and ( ls_out_act_code like 'Q%' ) 
    and ls_temp_session = 'START_Q' and ls_dst_no = '095800' THEN
      UPDATE mlogic_log_v_nomen SET cust_nickname = SUBSTR(ls_out_act_code,3,length(ls_out_act_code)-3)
      where gsm_no = ls_gsm_no;
      commit;
      if substr(ls_out_act_code,-1) = 1 then
         UPDATE mlogic_log_v_nomen SET cust_sex = '男' where gsm_no = ls_gsm_no;
         commit;
      elsif substr(ls_out_act_code,-1) = 0 then
         UPDATE mlogic_log_v_nomen SET cust_sex = '女' where gsm_no = ls_gsm_no;
         commit; 
      end if;
      begin
           select port_id,integral,status,cust_nickname,cust_sex,cust_session_status
           into ls_port_id_095800,ls_integral_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
           from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      exception
           when others then
           null;
      end;
      ls_fee_type := '01';
      ls_fee_code := '00';
      ls_out_content := '你的资料:'||ls_cust_nickname_095800||',会员号'||ls_integral_095800||','||ls_cust_sex_095800||'.修改资料请发Q*新昵称(不超过5个字)和性别代码(男1女0);如Q*好男人1.发X返回主菜单';
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      commit ;
      return;  
  END IF;
      
  --客户帮助信息处理
  IF ls_temp_status = 'OLD' and ( ls_out_act_code = 'H' ) 
    and ls_temp_session = 'START' and ls_dst_no = '095800' THEN
      ls_fee_type := '01';
      ls_fee_code := '00';
      ls_out_content := '帮助信息';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      commit ;
      return;  
  END IF;
  
  IF ls_temp_status = 'OLD' and ( ls_out_act_code = 'L' ) 
      and (ls_dst_no = '095800' or ls_dst_no = '801800') THEN--申请进入聊天室
      ls_chat_flag := '1';
      sp_get_chat_id(ls_chat_flag,ls_chat_catalog,ln_chat_length,ls_chat_header_id,ln_chat_max,ls_chat_header,ls_chat_content,ls_chat_id);      
      if substr(ls_chat_id,1,5) = 'ERROR' then
        out_resp_code := 'sp_get_chat_id'||ls_chat_id;
      else  
        sp_chat(ls_gsm_no,ls_dst_no,'ACCESS_CHAT',ls_access_no,ls_chat_id,ls_resp_code);
        out_resp_code := ls_resp_code;
      end if;  
      return;  
  END IF; 
     
  IF ls_temp_status = 'OLD' and ( ls_out_act_code = 'R' ) 
      and (ls_dst_no = '095800' or ls_dst_no = '801800') THEN--申请进入自建聊天室

      update mlogic_log_v_nomen set cust_session_status = 'CHAT_SELF' WHERE gsm_no = ls_gsm_no;              
      ls_temp_session := 'CHAT_SELF';
      commit;
--      return;接着执行下一步
  END IF;
   
  IF ls_temp_status = 'OLD' and (ls_dst_no = '095800' or ls_dst_no = '801800')
      and ls_temp_session like 'CHAT_SELF%' THEN
      ls_chat_flag := '2';
      ls_chat_catalog := '00';
      sp_get_chat_id_self(ls_gsm_no,ls_dst_no,ls_out_act_code,ls_access_no,
        ls_chat_flag,ls_chat_catalog,ls_chat_id); 

      if substr(ls_chat_id,1,5) = 'ERROR' then
        out_resp_code := 'sp_get_chat_id_self'||ls_chat_id;
        return;
      end if;
      if ls_chat_id = 'OK' then  
        return;
      end if; 
       
--得到ls_chat_id 

      sp_chat(ls_gsm_no,ls_dst_no,'ACCESS_CHAT',ls_access_no,ls_chat_id,ls_resp_code);

      out_resp_code := ls_resp_code;
      return;
  END IF;
  
  IF  (ls_dst_no like (ls_access_no||'9%')) THEN
      ls_chat_id := substr(ls_dst_no,ln_access_length + 1);
      sp_chat(ls_gsm_no,ls_dst_no,ls_out_act_code,ls_access_no,ls_chat_id,ls_resp_code);
      out_resp_code := ls_resp_code;
      if ls_resp_code = 'NEW' then
        select trunc(dbms_random.value(1,5)) into ls_temp_rand from dual;
        select nickname_desc into ls_temp from mlogic_chat_nickname where nickname_id = ls_temp_rand;
        select nvl(max(integral),958000)+1 into ln_temp_num from mlogic_log_v_nomen;
        select nvl(max(sn),958000) into ls_temp_sn from mlogic_log_v_nomen;
        ln_temp_num_swap := '095800'||ln_temp_num;
        insert into mlogic_log_v_nomen
        VALUES (ls_gsm_no,'AQD','YXAQAI',ln_temp_num_swap,SYSDATE,'A',SYSDATE,ln_temp_num,
          NULL,NULL,ls_temp,'CHAT_TEMP',NULL,'男',null,null,null,null,null,null,0,'N');
        
        ls_out_content := '你的资料:'||ls_temp||',会员号'||to_char(ln_temp_num)||',男.请回复性别,男士请回复数字1,女士请回复数字0';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        
        commit;
        return;
      end if;
      if ls_resp_code = 'TZ' then
        ls_out_content := 'S搜索会员Q修改会员资料L聊天室R自建聊天室H客户帮助';
        ls_fee_type := '01';
        ls_fee_code := '00';
        ls_dst_no := ls_access_no;
        update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;        
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
        commit ;  
        return;
      end if;
    return;  
  END IF;

  IF ls_temp_status = 'OLD' and (ls_dst_no ='095800' or ls_dst_no = '801800') THEN --选用户后下行被选用户的ID号
     select * into m_search from mlogic_search_temp where port_id = ls_integral_095800
       and to_char(seq_no) = ls_out_act_code;
     if sql%notfound then
       return;
     end if;  

     ls_dst_no := ls_dst_no ||m_search.search_id;            
     ls_out_content := '你可以与'||m_search.cust_nickname||'(ID:'||m_search.search_id||')聊天了';
     ls_fee_type := '01';ls_fee_code := '00';
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
     commit;
     return;
  END IF;
     
  if ls_temp_status = 'OLD' then--注册用户点对点聊天
     ls_out_content := ls_out_act_code;

     ls_fee_type := '01';ls_fee_code := '00';
     
     begin
       select gsm_no into ls_gsm_no_temp_dst from mlogic_log_v_nomen where port_id = ls_dst_no;
       
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_port_id_095800,ls_gsm_no_temp_dst,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
 
     exception
       when others then
       ls_out_content := '您输入的ID号('||ls_dst_no||')不存在';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0','095800',ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
     end;    
     
     commit;    
     return;
  end if; 
          
--  else --非注册用户发信息给注册用户

     ls_fee_type := '01';ls_fee_code := '00';
     begin
       select gsm_no into ls_gsm_no_temp_dst from mlogic_log_v_nomen where port_id = ls_dst_no;

       ls_out_content := ls_out_act_code||'(消息来自'||ls_gsm_no||')';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0','095800',ls_gsm_no_temp_dst,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
 
       ls_out_content := '请发X至095800注册';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0','095800',ls_gsm_no,ls_out_content,ls_smscenterid,
       0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);


     exception
       when others then
       ls_out_content := '您输入的ID号('||ls_dst_no||')不存在';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0','095800',ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
     end;    
     
     commit;    
     return;
   
/*      ls_out_content := '用户输入错误(sp_saloon_s):'||ls_out_act_code;
	    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      commit ;
      return;*/
  --END IF;

  --系统其他错误异常处理
exception when others then
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm; 
	    ls_out_content := '系统处理错误'||sqlcode||sqlerrm;
	    dbms_output.put_line(to_char(sqlcode));
      dbms_output.put_line(sqlerrm);
      rollback;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,ls_gsm_no,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
      commit ;
      return;
end ;
/
show errors;

