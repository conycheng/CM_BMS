-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_chinagame
(	in_gsm_no                 IN   VARCHAR2,
  --用户输入移动号码
	in_string                 IN   VARCHAR2,
  --用户操作代码
	out_string		            OUT  VARCHAR2, 
	outstr_service_id	        OUT  VARCHAR2,	
	outstr_data_type	        OUT  VARCHAR2,
	outstr_data_encode	      OUT  VARCHAR2,	
	outstr_fee_user_type	    OUT  VARCHAR2,	
	outstr_fee_type		        OUT  VARCHAR2,
	outstr_fee_code		        OUT  VARCHAR2,
	outstr_mot_flag		        OUT  VARCHAR2,
	res_code		              OUT  VARCHAR2
)
IS
user_status                 varchar2(3);
temp_string                 varchar2(10);
ls_in_string                varchar2(10);
ls_userno                   varchar2(50);
ls_userpw                   varchar2(50);
ls_status                   varchar2(2);
ls_count                    number(8);
ls_temp                     varchar2(2);
ls_status_temp              varchar2(2);

begin
  ls_in_string := upper(ltrim(rtrim(in_string)));
  temp_string  := substrb(ls_in_string,1,2);
  temp_string  := upper(temp_string);
  
  --in_gsm_no := ltrim(rtrim(in_gsm_no));
  --begin	
  --    select status into ls_status_temp from m_action_log 
  --    where gsm_no = in_gsm_no 
  --      and port_id like '09580%' 
  --      and service_type = 'AQD'
        --and (tran_date >= trunc(SYSDATE)) AND (tran_date <= trunc(SYSDATE+1))
  --      and rownum<=1;
  
  --      IF (ls_status_temp <> 'A' ) then 
  --          out_string := '您的输入错误！请发送短信ai到09580进入心动百分百游戏。';
	--		      outstr_service_id := 'YX';
	--		      outstr_data_type := '0';
	--		      outstr_data_encode := '2';
	--		      outstr_fee_user_type := '0';
	--		      outstr_fee_type	:= '02';
	--		      outstr_fee_code	:= '20';
	--		      outstr_mot_flag := '0';
	--		      res_code := '-1';
  --         return;
  --      end if;
  
  --exception WHEN NO_DATA_FOUND THEN
  --      out_string := '您的输入错误！请发送短信ai到09580进入心动百分百游戏。';
	--		  outstr_service_id := 'YX';
	--		  outstr_data_type := '0';
	--		  outstr_data_encode := '2';
	--		  outstr_fee_user_type := '0';
	--		  outstr_fee_type	:= '02';
	--		  outstr_fee_code	:= '20';
	--		  outstr_mot_flag := '0';
	--		  res_code := '-1';
  --      return;
  --WHEN OTHERS THEN
  --      out_string := '系统处理错误！请拨打客户热线（0755）95803322咨询。欢迎您的参与！谢谢！';
	--		  outstr_service_id := 'YX';
	--		  outstr_data_type := '0';
	--		  outstr_data_encode := '2';
	--		  outstr_fee_user_type := '0';
	--		  outstr_fee_type	:= '02';
	--		  outstr_fee_code	:= '20';
	--		  outstr_mot_flag := '0';
	--		  res_code := '-1';
  --     return;
  --end;              
    
    select	status into ls_status from chinagame where gsm_no = ltrim(rtrim(in_gsm_no));
			if  ls_status = 'E' then --用户在系统中点值卡已经正常发放
				out_string := '您的中游点值卡奖品已经发放。请继续心动百分百游戏，这里有众多的GG、MM等待与你相约，祝你成为众人追逐的明星！';
				outstr_service_id := 'YX';
				outstr_data_type := '0';
				outstr_data_encode := '2';
				outstr_fee_user_type := '0';
				outstr_fee_type	:= '02';
				outstr_fee_code	:= '20';
				outstr_mot_flag := '0';
				res_code := '0';
				return;
			
			elsif ls_status = 'A' then --用户已经注册有关信息但是点值卡没有发放
				if LTRIM(RTRIM(in_string)) = 'P' then --用户同意发放，发放用户密码
					select userpw into ls_userpw from chinagame where gsm_no = in_gsm_no for update; 
					update chinagame set status = 'E' where gsm_no = in_gsm_no;
					out_string := '密码：'||ls_userpw||'。在心动百分百的世界里，快快行动吧，这里有众多的GG、MM等待与你相约，祝你成为众人追逐的明星！';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					commit;
					return;
				elsif LTRIM(RTRIM(in_string)) = 'N' then --用户不同意接受没有接受密码
					out_string := '中国游戏中心的10元点值卡可以在购买一个月的会员服务，或每次使用2元清负分和逃跑率。我反悔了，请把奖品发给我吧，回复Y。确实不需要回复BYE。';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					return;
				elsif LTRIM(RTRIM(in_string)) = 'BYE' then --用户离开								
					out_string := '那就快快行动吧，这里有众多的GG、MM等待与你相约，祝你在心动的世界里成为众人追逐的明星！';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					return;
				else	--用户输入错误
					out_string := '您的输入错误！请查阅您的上一条短信内容，回复正确的指令。';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					return;
				end if;
			elsif ls_status = 'O' then --用户状态不明需要检查数据
				out_string := '系统处理错误！请拨打客户热线（0755）95803322咨询。欢迎您的参与！谢谢！';
			  outstr_service_id := 'YX';
			  outstr_data_type := '0';
			  outstr_data_encode := '2';
			  outstr_fee_user_type := '0';
			  outstr_fee_type	:= '02';
			  outstr_fee_code	:= '20';
			  outstr_mot_flag := '0';
			  res_code := '0';
        return;
      else --同理用户状态不明需要检查数据
				out_string := '系统处理错误！请拨打客户热线（0755）95803322咨询。欢迎您的参与！谢谢！';
			  outstr_service_id := 'YX';
			  outstr_data_type := '0';
			  outstr_data_encode := '2';
			  outstr_fee_user_type := '0';
			  outstr_fee_type	:= '02';
			  outstr_fee_code	:= '20';
			  outstr_mot_flag := '0';
			  res_code := '0';
        return;
      end if;
			exception WHEN NO_DATA_FOUND THEN --用户没有注册信息
				--select status into ls_status_temp from m_action_log where gsm_no = in_gsm_no  and port_id like '09580%' and service_type = 'AQD' and tran_date <= to_date('2003-09-04','YYYY-MM-DD');
        --if (ls_status_temp = 'A' OR ) then 
        --  out_string := '您的输入错误！请发送短信ai到09580进入心动百分百游戏。';
			  --  outstr_service_id := 'YX';
			  --  outstr_data_type := '0';
			  --  outstr_data_encode := '2';
			  --  outstr_fee_user_type := '0';
			  --  outstr_fee_type	:= '02';
			  --  outstr_fee_code	:= '20';
			  --  outstr_mot_flag := '0';
			  --  res_code := '-1';
        --return;
        --end if;
               
        if LTRIM(RTRIM(in_string)) = 'Y' then --用户同意发放需要新注册数据
					--判断系统中是否还有电子点值卡发送
          select count(*) into ls_count from chinagame where ( status is null or status = '' );
          if ls_count <= 0 then
             out_string := '中国游戏中心电子点值卡已经发放完毕，感谢您的参与！谢谢！';
					   outstr_service_id := 'YX';
					   outstr_data_type := '0';
					   outstr_data_encode := '2';
					   outstr_fee_user_type := '0';
					   outstr_fee_type	:= '02';
					   outstr_fee_code	:= '20';
					   outstr_mot_flag := '0';
					   res_code := '0';
             return;
          end if;
             
          select userno into ls_userno from chinagame where ( status is null or status = '' )  AND ROWNUM <= 1 for update; 
					update chinagame set status = 'A' ,gsm_no = in_gsm_no where userno = ls_userno;
					out_string := '电子点值卡只需要在中国游戏中心的游戏便利店中，按照提示将帐号和密码输入即可。帐号：'||ls_userno||'。提取密码请回复P。';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					commit;
					return;
				elsif LTRIM(RTRIM(in_string)) = 'N' then --用户不同意接受
					out_string := '中国游戏中心的10元点值卡可以购买一个月的会员服务，或每次使用2元清负分和逃跑率。我反悔了，请把奖品发给我吧，回复Y。确实不需要回复BYE。';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					return;
				elsif LTRIM(RTRIM(in_string)) = 'BYE' then --用户离开
					out_string := '那就快快行动吧，这里有众多的GG、MM等待与你相约，祝你在心动的世界里成为众人追逐的明星！';
					outstr_service_id := 'YX';
					outstr_data_type := '0';
					outstr_data_encode := '2';
					outstr_fee_user_type := '0';
					outstr_fee_type	:= '02';
					outstr_fee_code	:= '20';
					outstr_mot_flag := '0';
					res_code := '0';
					return;
				else  --用户输入错误
					out_string := '您的输入错误！请查阅您的上一条短信内容，回复正确的指令。';
			    outstr_service_id := 'YX';
			    outstr_data_type := '0';
			    outstr_data_encode := '2';
			    outstr_fee_user_type := '0';
			    outstr_fee_type	:= '02';
			    outstr_fee_code	:= '20';
			    outstr_mot_flag := '0';
			    res_code := '-1';
        return;
      end if;				
			WHEN OTHERS THEN
        out_string := '系统处理错误！请拨打客户热线（0755）95803322咨询。欢迎您的参与！谢谢！';
			  outstr_service_id := 'YX';
			  outstr_data_type := '0';
			  outstr_data_encode := '2';
			  outstr_fee_user_type := '0';
			  outstr_fee_type	:= '02';
			  outstr_fee_code	:= '20';
			  outstr_mot_flag := '0';
			  res_code := '-1';
        return;
      end;
/
