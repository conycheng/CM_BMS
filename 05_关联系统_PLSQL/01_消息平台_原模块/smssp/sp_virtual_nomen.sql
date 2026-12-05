-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_virtual_nomen
(
 --客户终端号码
 in_gsm_no          in		varchar2,
 --客户接入号码
 in_dst_no          in		varchar2,
 --客户输入操作码
 in_act_code        in		varchar2,
 --客户输出操作码
 out_act_code		    out		varchar2,
 --输出服务号码
 out_servicenum		  out		varchar2,
 --输出计费代码
 out_serviceid		  out		varchar2,
 out_fee_type		    out		varchar2,
 out_fee_code       out		varchar2,
 --输出提示客户信息
 out_content		    out		varchar2,
 out_gsm_no      	  out		varchar2,
 --输出消息内容条数
 out_msg_no         out		varchar2
)
--第二身份业务实现
is
  ls_gsm_no        	varchar2(21);
  ls_gsm_no_temp   	varchar2(21);
  ls_out_act_code  	varchar2(150);
  ls_act_code		    varchar2(150);
  ls_out_content	  varchar2(200);
  ls_temp_content	  varchar2(200);
  ls_out_response  	varchar2(10);
  ls_dst_no        	varchar2(21);
  ls_dst_no_temp   	varchar2(21);
  ls_temp			      varchar2(200);
  ls_temp_str	      varchar2(200);
  ls_temp_status    varchar2(20);
  ls_temp_rand      varchar2(10);
  ln_temp_num       number(8);
  ln_temp_num_swap  varchar2(21);
  ls_temp_sn        varchar2(21);
  
  ls_session_temp   varchar2(20);
  ln_num            number(8);
  ls_temp_act_code  varchar2(50);
  ls_temp_name      varchar2(50);
  ls_chat_gsm_no    varchar2(15);
  ls_chat_port_id   varchar2(21);
  ls_chat_cust_nickname          varchar2(50);
  
  ls_temp_status_095800          varchar2(50);
  ls_cust_nickname_095800        varchar2(50);
  ls_cust_sex_095800             varchar2(50);
  ls_port_id_095800              varchar2(21);
  ls_integral_095800             varchar2(21);
  cust_session_status_095800     varchar2(50);
  
  ls_port_id_temp_sou             varchar2(21);
  ls_integral_sou                 varchar2(50);
  ls_cust_nickname_sou            varchar2(50);
  ls_gsm_no_temp_dst              varchar2(21);
  ls_chat_id     varchar2(8);
  ls_chat_item   varchar2(50);
  ln_temp   number(3);
  ln_temp1  number(3);
  ln_temp2  number(3);
  m_chat mlogic_chat_temp%rowtype;
  ls_temp_flag   varchar2(10);
  ls_dst_no_sou  varchar2(21);
  
  
  ls_out1 varchar2(100);
  ls_out2 varchar2(100);
  ls_out3 varchar2(100);
  ls_out4 varchar2(100);
  ls_out5 varchar2(100);
  ls_out6 varchar2(100);
  ls_out7 varchar2(100);
  ls_out8 varchar2(100);
  ls_content varchar2(500);
  
  
    
  cursor c_chat(v1 varchar2) is 
    select * from mlogic_chat_temp where chat_id = v1;   

procedure get_chat_item
(in_chat_id in varchar2,
 out_chat_item out varchar2)
is 
  ls_type varchar2(1);
  begin
    ls_type := substr(in_chat_id,5,1);
    if ls_type ='1' then
      out_chat_item := '邂逅特区'; 
    elsif ls_type ='2' then
      out_chat_item := '男人真命苦';   
    elsif ls_type ='3' then
      out_chat_item := '姐妹们的聚会';   
    elsif ls_type ='4' then
      out_chat_item := '青春年少';   
    elsif ls_type ='5' then  
      out_chat_item := '校园恋歌';   
    elsif ls_type ='6' then
      out_chat_item := '深圳分区聊天室';   
    elsif ls_type ='7' then
      out_chat_item := '自建聊天室';   
    else
      out_chat_item := 'error';
    end if;
    return;
  end;
     
procedure get_chat_id
(in_type in varchar2,
 out_chat_id out varchar2)
is 
  t_id varchar2(1); 
  t_chat_id_temp varchar2(8);
  t_num number(2);
  t_chat_num number;

  begin
    if in_type = 'A' then
      t_id := '1'; 
    elsif in_type = 'B' then
      t_id := '2';   
    elsif in_type = 'C' then
      t_id := '3';   
    elsif in_type = 'D' then
      t_id := '4';   
    elsif in_type = 'E' then  
      t_id := '5';   
    elsif in_type = 'F' then
      t_id := '6';   
    elsif in_type = 'R' then
      t_id := '7';   
    else
      out_chat_id := 'error1';
      return;  
    end if;
    t_num := 1;
    loop
      t_chat_id_temp := '9000'||t_id||to_char(t_num);
      select count(*) into t_chat_num from mlogic_chat_temp where chat_id = t_chat_id_temp;
      if t_chat_num < 15 then
        out_chat_id := t_chat_id_temp;
        return;
      else  
        t_num := t_num + 1;
      end if;  
      if t_num > 9 then
        out_chat_id := 'error2'; 
        return;
      end if;  
    end loop;
    return;
  end; 
     
begin



out_act_code	:='00';
 
 out_servicenum	:='00'	;
 
 out_serviceid	:='00'	;
 out_fee_type	:='00';
 out_fee_code   :='00';
 
 out_content	:='00';
 out_gsm_no     :='00';
 
 out_msg_no     :='00';

     out_fee_type  := '01';	    
      out_fee_code  := '0';       

  --入参数赋值
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  --针对客户输入内容转换大写
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  --针对接入号的处理
  ls_dst_no   :=ltrim(rtrim(in_dst_no));
  ls_dst_no_temp   := '095800';
  --客户接入号码判断
  if  not ( ls_dst_no like '095800%' )  THEN
  		out_act_code := ls_out_act_code;out_servicenum := ls_dst_no;out_serviceid := 'PSW';
  	  out_fee_type	:= '01';out_fee_code  := '0';       
      out_content	 :=	'你输入的内容接入号码错误!';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,'你输入的内容接入号码错误!',ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ;    
      out_gsm_no   := ls_gsm_no;
  		return;
  end if;
  
  /*--酒吧saloon、等企业应用ID的判断
  begin  
      --客户输入号码为企业应用
      select port_id into ls_temp from mlogic_collaborator where port_id = ls_dst_no;
  exception when no_data_found then
      ls_temp_status := 'NEW';
  when others then
      ls_temp_status := 'ERROR';
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      out_content	 :=	'系统处理错误,mlogic_collaborator error !';  
      out_gsm_no   := ls_gsm_no;
  end;*/
  
  --用户第二身份注册判断
  begin --对于客户而言没有判断标志位
      SELECT STATUS  into ls_temp_status FROM mlogic_log_v_nomen WHERE gsm_no = ls_gsm_no;
      ls_temp_status := 'OLD';
  exception when no_data_found then
      ls_temp_status := 'NEW';
  when others then
      ls_temp_status := 'ERROR';
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      out_content	 :=	'查询客户状态系统处理错误!';  
      out_gsm_no   := ls_gsm_no;
  end;
  --新用户第二身份注册业务处理
  if (( ls_out_act_code = 'XX' ) AND ls_temp_status = 'NEW' and ls_dst_no in('095800'))
    or (( ls_out_act_code <> 'N' ) AND ls_temp_status = 'NEW' and ls_dst_no like ('0958009%')) then
    
  		--计算用户第二身份的昵称--被邀的新用户加入聊天室
      select trunc(dbms_random.value(1,5)) into ls_temp_rand from dual;
      select nickname_desc into ls_temp from mlogic_chat_nickname where nickname_id = ls_temp_rand; 
      select nvl(max(integral),958000)+1 into ln_temp_num from mlogic_log_v_nomen;
      select nvl(max(sn),958000) into ls_temp_sn from mlogic_log_v_nomen;
      ln_temp_num_swap := '095800'||ln_temp_num;
      insert into mlogic_log_v_nomen
      VALUES (ls_gsm_no,'AQD','YXAQAI',ln_temp_num_swap,SYSDATE,'A',SYSDATE,ln_temp_num,NULL,NULL,ls_temp,'START',NULL,'男',null,null,null,null,null,null);
      commit; 
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      ls_content	 := '深南大道欢迎你前来迷路,祝你在大道上找到你的所爱.请回复性别,男士请回复数字1,女士请回复数字0.资费5元/月.咨询95803322';
      out_gsm_no   := ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
  		return;
  --客户注册修改性别
  END IF;
  
   
  begin
    select port_id,integral,status,cust_nickname,cust_sex,cust_session_status 
    into ls_port_id_095800,ls_integral_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
    from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
  exception 
    when others then
    null;
  end;  
  
  
  
  if ( ls_out_act_code = 'XX' ) AND ls_temp_status = 'OLD' AND ls_temp_status_095800 = 'A' and ls_dst_no in('095800') then
     update mlogic_log_v_nomen set CUST_SESSION_STATUS = 'START_10' WHERE gsm_no = ls_gsm_no;
     commit;
    
/*      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;*/
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      ls_content	 :=	ls_cust_nickname_095800||',你拿着深圳地图却找不到缘分的地址 J深南大道;X上海宾馆;S同生巴士;P东门;T本色酒吧;G天使之城;Y欢乐谷;L大剧院之声;H市政府!';
      out_gsm_no   := ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      update mlogic_log_v_nomen set CUST_SESSION_STATUS = 'START_101' WHERE gsm_no = ls_gsm_no;
      
      delete from mlogic_chat_temp where gsm_no = ls_gsm_no;      
      commit ; 
  		return;    
 end if; 		
  
  if ls_temp_status = 'OLD' AND ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START'  
    AND (ls_dst_no in('095800') or (ls_dst_no like '0958009%')) then
  
      IF ls_out_act_code = '0' THEN
         update mlogic_log_v_nomen set cust_sex = '女',cust_session_status = 'START_101' WHERE gsm_no = ls_gsm_no;
      ELSIF ls_out_act_code = '1' THEN
          update mlogic_log_v_nomen set cust_sex = '男',cust_session_status = 'START_101' WHERE gsm_no = ls_gsm_no;
      ELSE 
          update mlogic_log_v_nomen set cust_sex = '男',cust_session_status = 'START_101' WHERE gsm_no = ls_gsm_no;
      END IF;
      COMMIT;
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0'; 
      ls_content	 :=	'你的资料:'||ls_cust_nickname_095800||',ID号'||ls_integral_095800||','||ls_cust_sex_095800||'.发Q修改资料.在交友中,把聊天信息发送到095800后跟对方6位ID号即可(如095800999999).'; 
      out_gsm_no   := ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      
      if ls_dst_no = '095800' then
        ls_content	 :=	ls_cust_nickname_095800||',你拿着深圳地图却找不到缘分的地址 J深南大道;X上海宾馆;S同生巴士;P东门;T本色酒吧;G天使之城;Y欢乐谷;L大剧院之声;H市政府!';
        out_gsm_no   := ls_gsm_no;
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_dst_no_temp,
        0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        commit ; 
  	return;
      else--被邀新用户
        update mlogic_log_v_nomen set CUST_SESSION_STATUS = 'CHAT_START' WHERE gsm_no = ls_gsm_no;
        commit;
        sp_virtual_nomen(ls_gsm_no,ls_dst_no,ls_dst_no,ls_out1,ls_out2,ls_out3,ls_out4,ls_out5,ls_out6,ls_out7,ls_out8);
        commit;
        return;
      end if;	
  		
  
  --老用户取消业务处理
  elsif ( ls_out_act_code in ('Q','00000','0000') ) AND ls_temp_status = 'OLD' and ls_dst_no in('095800')  THEN
  		update mlogic_log_v_nomen set STATUS = 'S',CUST_SESSION_STATUS = 'END' WHERE gsm_no = ls_gsm_no;commit;
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      ls_content	 :=	'你已经取消第二身份ID号,欢迎你再次使用!谢谢!';
  	  out_gsm_no   := ls_gsm_no;
  		Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
  		return;
  elsif (( ls_out_act_code in ('Q','00000','0000')) AND ls_temp_status = 'NEW') and ls_dst_no in('095800')  THEN
      out_act_code := ls_out_act_code;
  	  out_servicenum := ls_dst_no;
  	  out_serviceid := 'PSW';
  	  out_fee_type	:= '01';	    
      out_fee_code  := '0';       
      ls_content	 :=	'你没有注册第二身份业务!';
  	  out_gsm_no   := ls_gsm_no;
  		Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
  		return;   
  elsif (( ls_out_act_code in ('J')) AND ls_temp_status = 'OLD') and ls_dst_no in('095800') AND cust_session_status_095800 = 'START_101'  THEN
      select status,cust_nickname,cust_sex,cust_session_status 
      into ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and ls_cust_sex_095800 = '男' AND cust_session_status_095800 = 'START_101' then
      <<look>>
      select trunc(dbms_random.value(1,5)) into ls_temp_rand from dual;
      begin
           select port_id,status,cust_nickname,cust_sex 
           into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800
           from mlogic_log_v_nomen
           where cust_sex = '女' AND 
           sn = ls_temp_rand;
      exception when no_data_found then
           goto look;     
      when others then     
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          ls_content	 :=	'聊天对象系统处理错误!'; 
          out_gsm_no   := ls_gsm_no;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
          commit ; 
          return;
      end;
      ls_content	 :=	'你假装迷路在深南路上漫步,转身发现一个美女,她叫'||ls_cust_nickname_095800||',ID号'||ls_port_id_095800||',直接回复本短信开始接触.发N到095800继续艳遇';
  	  elsif ls_temp_status_095800 = 'A' and ls_cust_sex_095800 = '女' AND cust_session_status_095800 = 'START_101'  then
         <<look_a>>
         select trunc(dbms_random.value(1,5)) into ls_temp_rand from dual;
         begin
           select port_id,status,cust_nickname,cust_sex 
           into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800
           from mlogic_log_v_nomen
           where cust_sex = '男' and
           sn = ls_temp_rand;
         exception when no_data_found then
           goto look_a;     
         when others then     
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          ls_content	 :=	'聊天对象系统处理错误!'; 
          out_gsm_no   := ls_gsm_no;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
          commit ; 
          return;
         end;
         ls_content	 :=	'你假装迷路在深南路上漫步,转身发现一个靓仔,他叫'||ls_cust_nickname_095800||',ID号'||ls_port_id_095800||',直接回复本短信开始接触.发N到095800继续艳遇'; 
      else
         ls_content	 :=	'请发送X到095800';
         out_act_code := ls_out_act_code;
  	     out_servicenum := ls_dst_no;
  	     out_serviceid := 'PSW';
  	     out_fee_type	:= '01';	    
         out_fee_code  := '0';
         update mlogic_log_v_nomen set cust_session_status = 'START_101' WHERE gsm_no = ls_gsm_no;
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
         0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
         commit ; 
         return;  
      end if;
      out_gsm_no   := ls_gsm_no;
      --标志客户的菜单位置
      update mlogic_log_v_nomen set cust_session_status = 'START_10101' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_port_id_095800,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
      return;
  elsif (( ls_out_act_code in ('H')) AND ls_temp_status = 'OLD') and ls_dst_no in('095800')  THEN
      select status,cust_nickname,cust_sex,cust_session_status 
      into ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_10' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          ls_content	 :=	'市政府的布告栏有不少红头文件,告诉你这里的游戏规则:W设置好友;U查询好友资料;B黑名单;H修改资料;TZ退出寻情游;M返回深南大道!'; 
          out_gsm_no   := ls_gsm_no;
      end if;
      out_gsm_no   := ls_gsm_no;
      --标志客户的菜单位置
      update mlogic_log_v_nomen set cust_session_status = 'START_109' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
      return;
  elsif (( ls_out_act_code in ('H')) AND ls_temp_status = 'OLD') and ls_dst_no in('095800')  THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          ls_content	 :=	'你的资料:'||ls_cust_nickname_095800||',ID号:'||ls_integral_095800||','||ls_cust_sex_095800||'.修改资料请发NN*新昵称(不超过5个字)和性别代码(男1女0).修改资料指令.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
      end if;
      out_gsm_no   := ls_gsm_no;
      --标志客户的菜单位置
      update mlogic_log_v_nomen set cust_session_status = 'START_109H1' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
      return; 
  elsif (( ls_out_act_code in ('0','1')) AND ls_temp_status = 'OLD') and ls_dst_no in('095800')  THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109H1' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          ls_content	 :=	'你的资料性别已经成功修改.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
      
      IF ls_out_act_code = '0' THEN
         update mlogic_log_v_nomen set cust_sex = '女' WHERE gsm_no = ls_gsm_no;
      ELSE
          update mlogic_log_v_nomen set cust_sex = '男' WHERE gsm_no = ls_gsm_no;
      END IF;
      
      out_gsm_no   := ls_gsm_no;
      --标志客户的菜单位置
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
      return;
      
      end if;
  elsif ls_out_act_code like 'NN*%' THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109H1' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          update mlogic_log_v_nomen set cust_nickname = SUBSTR(ls_out_act_code,4,LENGTH(ls_out_act_code)-3) WHERE gsm_no = ls_gsm_no;
          ls_content	 :=	'你的资料昵称已经成功修改.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
      
      out_gsm_no   := ls_gsm_no;
      --标志客户的菜单位置
      update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
      return; 
      
      end if;
  elsif ls_out_act_code like 'CITY*%' THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109H1' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          update mlogic_log_v_nomen set cust_city = SUBSTR(ls_out_act_code,6,LENGTH(ls_out_act_code)-5) WHERE gsm_no = ls_gsm_no;
          ls_content	 :=	'你的资料城市已经成功修改.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
          --标志客户的菜单位置
          update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
          commit ; 
          return; 
      end if;
  elsif ls_out_act_code like 'BIRTH*%' THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109H1' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          update mlogic_log_v_nomen set cust_birthday = SUBSTR(ls_out_act_code,7,LENGTH(ls_out_act_code)-6) WHERE gsm_no = ls_gsm_no;
          ls_content	 :=	'你的资料生日已经成功修改.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
          --标志客户的菜单位置
          update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
          commit ; 
          return; 
      end if;
  elsif ls_out_act_code like 'HOME*%' THEN
      select port_id,status,cust_nickname,cust_sex,cust_session_status 
      into ls_port_id_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
      from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
      
      if ls_temp_status_095800 = 'A' and cust_session_status_095800 = 'START_109H1' then
          out_act_code := ls_out_act_code;
  	      out_servicenum := ls_dst_no;
  	      out_serviceid := 'PSW';
  	      out_fee_type	:= '01';	    
          out_fee_code  := '0';       
          update mlogic_log_v_nomen set cust_HOME = SUBSTR(ls_out_act_code,6,LENGTH(ls_out_act_code)-5) WHERE gsm_no = ls_gsm_no;
          ls_content	 :=	'你的资料生日已经成功修改.M返回主菜单!'; 
          out_gsm_no   := ls_gsm_no;
          --标志客户的菜单位置
          update mlogic_log_v_nomen set cust_session_status = 'START' WHERE gsm_no = ls_gsm_no;
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
          commit ; 
          return; 
      end if;                   
  end if;
  
    --已经判断客户的注册过程
  --取出客户的初始状态
  SELECT cust_session_status  INTO ls_temp FROM mlogic_log_v_nomen WHERE gsm_no = ls_gsm_no;
  if ls_temp_status = 'NEW' then 
     out_act_code := ls_out_act_code;
  	 out_servicenum := ls_dst_no;
  	 out_serviceid := 'PSW';
  	 out_fee_type	:= '01';	    
     out_fee_code  := '0';       
     ls_content	 :=	'请发X到095800注册第二身份业务!'; 
     out_gsm_no   := ls_gsm_no;
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
     data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
     Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
     0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
     commit ; 
  	 return;
  end if;
  if ls_temp = 'START_101' AND ls_out_act_code = 'T' then
     --标志客户为聊天室状态开始
     update mlogic_log_v_nomen set cust_session_status = 'CHAT_START' WHERE gsm_no = ls_gsm_no;
     
     out_act_code := ls_out_act_code;
  	 out_servicenum := ls_dst_no;
  	 out_serviceid := 'PSW';
  	 out_fee_type	:= '01';	    
     out_fee_code  := '0';       
     ls_content :='灯红酒绿的聚会，快找一桌坐下吧:A邂逅特区;B男人真命苦;C姐妹们的聚会;D青春年少;E校园恋歌;F深圳分区聊天室;R自建聊天室;M返回大道'; 
     out_gsm_no   := ls_gsm_no;

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
      0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
     
     COMMIT;     
     return;        
  elsif ls_temp = 'CHAT_START' THEN        
     --标志客户为聊天聊天室中
     if length(ls_out_act_code) = 12 then
       ls_chat_id := substr(ls_out_act_code,7);
     else  
       get_chat_id(ls_out_act_code,ls_chat_id);
       if substr(ls_chat_id,1,5) = 'error' then
         return;
       end if;    
     end if;
       
     update mlogic_log_v_nomen set cust_session_status = 'CHAT_IN' WHERE gsm_no = ls_gsm_no;
     begin
       delete from mlogic_chat_temp where gsm_no = ls_gsm_no;
       insert into mlogic_chat_temp values(ls_chat_id,ls_gsm_no,ls_integral_095800,ls_cust_sex_095800,ls_cust_nickname_095800,0);
     exception 
       when others then
       rollback;
     end;  
     commit;
     ls_dst_no_sou := '095800'||ls_chat_id;
     

     get_chat_item(ls_chat_id,ls_chat_item);
     select count(*) into ln_temp from mlogic_chat_temp where chat_id = ls_chat_id;
     if ln_temp = 1 then
       ls_content := '你是进入'||ls_chat_item||'('||ls_chat_id||')的第一人,一个巴掌拍不响,快发Y*对方ID号或手机号(*号可用空格代替),邀请朋友加入吧!';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_dst_no_temp,
       0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
       
       ls_content := '聊天室内接受信息每条0.15元,发信息到095800加对方ID号和他单聊.发TZ退出聊天室.咨询95803322';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_dst_no_temp,
       0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
       commit;
       return;
     else
       select count(*) into ln_temp1 from mlogic_chat_temp where chat_id = ls_chat_id and cust_sex = '男';     
       select count(*) into ln_temp2 from mlogic_chat_temp where chat_id = ls_chat_id and cust_sex = '女';     
       ls_content := '欢迎进入'||ls_chat_item||'('||ls_chat_id||'),这里共有'||to_char(ln_temp1)||'男'||to_char(ln_temp2)||'女,发言请直接回复短信,发S查看室友名单,发Y*对方ID号或手机号邀请对方加入本室.';

       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_dst_no_temp,
       0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);

       ls_content := '聊天室内接受信息每条0.15元,发信息到095800加对方ID号和他单聊.发TZ退出聊天室.咨询95803322';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_dst_no_temp,
       0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);

       ls_content := '为什么幸福总是别人手里的花朵,而你的爱情总是不发芽?没事,聊天室里有许多等爱的人.你随便挑一个吧.';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_dst_no_temp,
       0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
       commit;
        

      ls_content := '又有一个'||ls_cust_sex_095800||'生('||ls_cust_nickname_095800||',ID号:'||ls_integral_095800||')进入,这里共有'||to_char(ln_temp1)||'男'||to_char(ln_temp2)||'女';       
      open c_chat(ls_chat_id);
      loop
        fetch c_chat into m_chat;
        exit when c_chat%notfound;
        ls_gsm_no_temp_dst := m_chat.gsm_no;
        if ls_gsm_no_temp_dst <> ls_gsm_no then
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no_temp_dst,ls_content,ls_dst_no_temp,
          0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        end if;  
      end loop;
      commit;
      return; 
     end if;  
/*     commit;
     return;*/
   end if;
      
   if ( ls_dst_no like ('095800%')  and (ls_dst_no <> '095800' )) then
      --判断源终端的合法性
      

    if substr(ls_dst_no,7,1) <> '9' then--发信息给单个用户         
      begin
           SELECT gsm_no into ls_gsm_no_temp_dst FROM mlogic_log_v_nomen
                  WHERE STATUS = 'A' and port_id = ls_dst_no;
                  out_serviceid := 'PSW';
  	              out_fee_type	:= '01';	    
                  out_fee_code  := '0';
                  ls_content	 :=	'你的消息已经送给你的聊天对象.!'; 
                  out_gsm_no   := ls_gsm_no_temp;
           exception when no_data_found then
                  out_serviceid := 'PSW';
  	              out_fee_type	:= '01';	    
                  out_fee_code  := '0';
                  ls_content	 :=	'聊天对象不存在!'; 
                  out_gsm_no   := ls_gsm_no;
                  Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
                  data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
                  Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
                  0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
                  commit ; 
  		            return;
           when others then
                  out_serviceid := 'PSW';
  	              out_fee_type	:= '01';	    
                  out_fee_code  := '0';
                  ls_content	 :=	'聊天程序处理错误!';  
                  out_gsm_no   := ls_gsm_no;
                  Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
                  data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
                  Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
                  0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
                  commit ; 
  		            return;
      end;

    ls_content := ls_cust_nickname_095800||'('||ls_integral_095800||'):'||ls_out_act_code;    
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_port_id_temp_sou,ls_gsm_no_temp_dst,ls_content,ls_dst_no_temp,
      0,'PSW',2,ls_gsm_no,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
      commit ; 
    		return;
    end if;
    
    if substr(ls_dst_no,7,1) = '9' then--发信息给聊天室
      select count(*) into ln_temp from mlogic_chat_temp where gsm_no = ls_gsm_no and chat_id = substr(ls_dst_no,7);
      if ln_temp = 0 then--为被邀请方（且为老用户，新用户已在前面处理）发的消息
        if ls_out_act_code = 'N' then--被邀方不加入
          return;
        end if;
        update mlogic_log_v_nomen set CUST_SESSION_STATUS = 'CHAT_START' WHERE gsm_no = ls_gsm_no;
        commit;
        sp_virtual_nomen(ls_gsm_no,ls_dst_no,ls_dst_no,ls_out1,ls_out2,ls_out3,ls_out4,ls_out5,ls_out6,ls_out7,ls_out8);
        commit;
        return;
       
      end if ; 
        
        
      
    
      if ls_out_act_code = 'TZ' then--退出聊天室
        update mlogic_log_v_nomen set cust_session_status = 'START_101' WHERE gsm_no = ls_gsm_no;           
        delete from mlogic_chat_temp where gsm_no = ls_gsm_no;
        commit;
        ls_content:=ls_cust_nickname_095800||',你拿着深圳地图却找不到缘分的地址 J深南大道;X上海宾馆;S同生巴士;P东门;T本色酒吧;G天使之城;Y欢乐谷;L大剧院之声;H市政府!';        
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_content,ls_dst_no_temp,
        0,'PSW',2,ls_gsm_no,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        commit ; 
        return;
      end if;  
      
      if substr(ls_out_act_code,1,2) in ('Y*','Y ') then--邀请朋友加入
        if length(substr(ls_out_act_code,3)) = 11 then
          begin
            select integral into ls_integral_sou from mlogic_log_v_nomen where gsm_no = substr(ls_out_act_code,3);
            ls_temp_flag := 'OLD_GSM';
          exception 
            when others then
            ls_temp_flag := 'NEW';
          end;    
          ls_gsm_no_temp_dst := substr(ls_out_act_code,3);
        else
          begin
            select gsm_no into ls_gsm_no_temp_dst from mlogic_log_v_nomen where integral=substr(ls_out_act_code,3);
            ls_temp_flag := 'OLD_ID';
          exception 
            when others then
            ls_temp_flag := 'ERROR';  
          end;  
        end if;  
        if ls_temp_flag = 'ERROR' then
          return;
        end if;
        ls_content :='你的邀请已成功发送,你的朋友已经在赶来的路上了,很快就到!发S查室友资料;发Y*对方ID号或手机号邀朋友加入;发TZ退出聊天室'; 
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_dst_no_temp,
        0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        commit;
        
        if ls_temp_flag = 'NEW' then --被邀的为新用户
          ls_content :='有人想你了,'||ls_cust_nickname_095800||'(手机号'||ls_gsm_no||',ID号'||ls_integral_095800||')邀请你去他的"等爱的候鸟"聊天室坐坐.回复字母Y立即加入'; 
        elsif substr(ls_temp_flag,1,3) = 'OLD' then --被邀的为老用户          
          ls_content :='有人想你了,'||ls_cust_nickname_095800||'(ID号'||ls_integral_095800||')邀请你去他的"等爱的候鸟"聊天室坐坐.回复字母Y立即加入';
        end if;  
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no_temp_dst,ls_content,ls_dst_no_temp,
        0,'PSW',2,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        commit;
        return;
      end if;      

      --以下为正常聊天部分  
      
    ls_content := ls_cust_nickname_095800||'('||ls_integral_095800||'):'||ls_out_act_code;          
      ls_chat_id := substr(ls_dst_no,7);
      open c_chat(ls_chat_id);
      loop
        fetch c_chat into m_chat;
        exit when c_chat%notfound;
        ls_gsm_no_temp_dst := m_chat.gsm_no;
        if ls_gsm_no_temp_dst <> ls_gsm_no then
        dbms_output.put_line(ls_gsm_no_temp_dst);
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no_temp_dst,ls_content,ls_dst_no_temp,
          0,'PSW',2,ls_gsm_no_temp_dst,out_fee_type,out_fee_code,2,'N',sysdate,0,0);
        end if;  
      end loop;
      commit;
    end if;    		
  end if;
  
       
          
  
  --系统其他错误异常处理
  exception when others then
	    ls_out_content := '系统处理错误';
	       dbms_output.put_line(to_char(sqlcode));
       dbms_output.put_line(sqlerrm);	    
      out_servicenum := '095800';
  		out_serviceid := 'PSW';
  		out_fee_type	:= '01';	    
      out_fee_code  := '0';
  		out_act_code := ls_out_act_code;
  		out_content	 :=	ls_out_content;
  		out_gsm_no   := ls_gsm_no;
  		rollback;
		  return;
end sp_virtual_nomen;
/
show errors;
