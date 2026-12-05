-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*   ******************************************************************************8
     * 该过程被119.237的info_server 8000进程调用
     * 完成多个（100）手机号吗一次性接收处理
     * 格式为info_id#user_id#passwd#flag#user_no1,user_no2,...#msgtype#content
     * modify kevin 2002.3.15  限制可以批量出科的帐号,productor包含bat可以批量发柯
     * modify kevin 2002.5.29  支持福建联通
     * modify kevin 2002.7.18  支持广东CDMA
     * modify kevin 2003.3.29  信息平台改造支持定时发送，修改密码和用户认证
     *       flag='P' + content(new pwd)时为改密码，这时userid,passwd非空
     *       flag='R' + userid(not null)+passwd(not null)时为用户认证
     *       定时：msgtype*time，*号分隔，没有msgtype时也需*
     *       时间格式为 yyyy-mm-dd hh:mi:ss
     * out parm: -1 用户不存在 -2 强制停服务 -3 用户余额不足 -4 用户服务到期
     *           -5 传入信息不合协议 -6 用户帐号非法 -7 欠费停止服务 -9其他错误
     *           -8 端口没定义
     *           00 成功
     * modify kevin 04/4/3  只有需要结算的业务才检查余额问题
     * modify by xu yongzhi 2003-06-25 增加处理多个号码多条信息的情况
     ***************************************************************************** */

create OR replace PROCEDURE sp_cmis_proc_batch
(
     as_input_string     IN   varchar2,
     as_ret_str		 OUT  varchar2
)
IS
     this_string     varchar2(4096);
     posi_1          number(12);
     posi_2          number(12);
     posi_3          number(12);
     posi_4          number(12);
     posi_5          number(12);
     posi_6          number(12);
     postime         number(12);
cursor  get_com_info(cur_com_id varchar2,cur_com_passwd varchar2) is
  	select status,debit_type,info_fee,amount,end_date,productor,mgr_gsmno,agent_id,rowid from m_company
	  where com_id = cur_com_id and passwd = cur_com_passwd;

     this_term_flag  	 m_callmsg.term_flag%TYPE;   --P/M/U/R
     this_stn_id     	 m_callmsg.stn_id%TYPE;  --call machine stnid
     this_user_no    	 m_callmsg.user_no%TYPE;  --call machine pagerno
 --    this_content    	 m_callmsg.content%TYPE;  
     this_content        varchar2(4096);  -- modified by xu yongzhi
     this_user_id    	 varchar2(10);    -- company_id or cust_id
     this_passwd     	 varchar2(6);    -- company passwd or cust passwd
     this_input_str  	 varchar2(4096);  -- stn_id-user_no or mobile number
     this_time		 varchar2(100);
     this_info_str	 varchar2(20);
     v_userno        varchar2(4096);
     this_calltype       varchar2(1) DEFAULT 'S';

     ret_com_status  	 m_company.status%TYPE;
     ret_com_debit_type  m_company.debit_type%TYPE;
     ret_com_end_date	 m_company.end_date%TYPE;
     ret_com_amount	 m_company.amount%TYPE;
     ret_com_info_fee	 m_company.info_fee%TYPE;

     ret_cust_status  	 m_cust.status%TYPE;
     ret_cust_due_date	 m_cust.due_date%TYPE;
     ret_cust_amount	 m_cust.amount%TYPE;

     ret_rowid	     	  varchar2(18);
     flag		  varchar2(2);
     this_time_ymd	    varchar2(20);
     this_time_hms	    varchar2(20);
     require_time	      date;
     as_ret_code	      varchar2(10);
     this_sinprice       varchar2(7);
     this_msgtype        varchar2(35);
     v_count             number;
     v_length            number;
     v_temp              number;
     v_num               number;
     v_checkusernum	 number;
     c_content           varchar2(4096);     --add by xu yongzhi 2003.6.25
     c_content_pos       number(12); --add by xu yongzhi 2003.6.25
     c_divided_sign      char ;      --add by xu yongzhi 2003.6.25
     v_dot               varchar2(10);
     v_user_no           varchar2(4096);
     v_productor         m_company.productor%TYPE;  --add kevin 2002.3.15
     v_conflag           varchar2(10); --add mpsky 2002-04-23
     ls_termflag         varchar2(2);
     ls_mgr_gsmno        varchar2(11);
     ls_agentid          varchar2(6);
     ls_feeobject        varchar2(1);
     ls_repcode          varchar2(4);
     ls_sertype          varchar2(10);
     c_sqlcode           number;
     c_error             varchar2(1024);
 begin
     c_divided_sign     := chr(2); --add by xuyongzhi 2003.6.25
     v_num              := 0;
     this_string	:= rtrim(ltrim(as_input_string));

     posi_1		:= instrb(this_string,'#',1,1);
     posi_2		:= instrb(this_string,'#',1,2);
     posi_3		:= instrb(this_string,'#',1,3);
     posi_4		:= instrb(this_string,'#',1,4);
     posi_5		:= instrb(this_string,'#',1,5);
     posi_6		:= instrb(this_string,'#',1,6);

     this_info_str	:= substrb(this_string,1,posi_1-1);
     this_user_id	:= substrb(this_string,posi_1+1,posi_2-posi_1-1);
     this_passwd  	:= substrb(this_string,posi_2+1,posi_3-posi_2-1);
     this_term_flag	:= substrb(this_string,posi_3+1,posi_4-posi_3-1);
     this_input_str 	:= substrb(this_string,posi_4+1,posi_5-posi_4-1);
     this_msgtype       := substrb(this_string,posi_5+1,posi_6-posi_5-1);
     this_content	:= substrb(this_string,posi_6+1,lengthb(this_string)-posi_6 - 1);
     v_conflag := substrb(this_content,1,3);

--kevin + 2002-7-19
     if (substr(v_conflag,3,1) = '#' ) then
        this_content	:= substrb(this_string,posi_6+1+3,lengthb(this_string)-posi_6 - 1);
     end if;
 --end+
     --kevin+03/3/29 for 定时处理
     postime   := instrb(this_msgtype,'*',1,1);
     If postime > 0 Then    --有时间参数
        this_time      := substrb(this_msgtype ,postime + 1);
        this_msgtype   := substrb(this_msgtype ,1,postime - 1);
     Else
        this_time      := '';

     End if;
     --end+

     If this_term_flag = 'P' Then   --用户修改密码 kevin+03/3/29
        open get_com_info(this_user_id,this_passwd);
        fetch get_com_info into ret_com_status,ret_com_debit_type,
			       ret_com_info_fee,ret_com_amount,
		    ret_com_end_date,v_productor,ls_mgr_gsmno,ls_agentid,ret_rowid;
        if get_com_info%NOTFOUND = TRUE then
        	as_ret_code := '-1';
        	as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
        	close get_com_info;
        	return ;
        end if;
        close get_com_info;
        update m_company set passwd=ltrim(rtrim(this_content)) where com_id=this_user_id;
        commit;
        as_ret_code :='00';
       	as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	Return;

     Elsif this_term_flag = 'R' Then  --用户认证kevin+03/3/29
        open get_com_info(this_user_id,this_passwd);
        fetch get_com_info into ret_com_status,ret_com_debit_type,
			       ret_com_info_fee,ret_com_amount,
				     ret_com_end_date,v_productor,ls_mgr_gsmno,ls_agentid,ret_rowid;
        if get_com_info%NOTFOUND = TRUE then
        	as_ret_code := '-1';
        	as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
        	close get_com_info;
        	return ;
        end if;
        close get_com_info;

        if ls_agentid<>'' or ls_agentid is not null then
          begin
            Select status,debit_type,info_fee,amount,end_date Into  ret_com_status,ret_com_debit_type,ret_com_info_fee,ret_com_amount,ret_com_end_date
            From m_agent Where agent_id = ls_agentid;
          exception when NO_DATA_FOUND then   --agent not found
	        as_ret_code := '-9';
                as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
                return;

          end;
        end if;

        Select count(*) Into v_count From m_comport Where com_id=this_user_id;
        if v_count =0 then
	         as_ret_code := '-8';    --没有端口信息
      	   as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
      	   return;        end if;
        if ret_com_status = 'S' then
	        as_ret_code := '-2';
      	   as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
      	   return;
        end if;
        if ret_com_status = 'L' then
	        as_ret_code := '-7';
      	   as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
      	   return;
        end if;
        if ret_com_debit_type = 'I' and  ret_com_amount < ret_com_info_fee  then
	        as_ret_code := '-3';   --amount is not enough;
       	  as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
        end if;
        if (ret_com_end_date='') or (ret_com_end_date is null) then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
        end if;
        if ret_com_end_date < sysdate then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
        end if;
       if flag != '8' and flag != '1'  then -- not cust or company
	      as_ret_code := '-6';   -- information is not correct.
	      as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	      return;
       end if;
       as_ret_code := '00';   -- correct.
       as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       return;

     Else      --发送信息

       this_stn_id	:= 'null';
       v_userno := rtrim(ltrim(this_input_str));
       v_length     := length(v_userno);
       v_count      := 1;
       v_temp       := 0;
       c_content    := rtrim(ltrim(this_content));    -- add by xu yongzhi 2003.6.25
       while v_count <= v_length loop
	       v_dot := substr(v_userno,v_count,1);
	       if v_dot = ',' then
	          v_temp := v_temp +1;
	       end if;
	       v_count :=v_count +1;
       end loop;
       
      if v_temp >0 then    -- add by xu yongzhi 2003.06.25 处理当有多个号码的时候是否同时发送多的信息
        c_content_pos := instrb(this_content,c_divided_sign,1,1);
      end if;
      
/*
     if this_msgtype='' or this_msgtype is null then
            this_msgtype :='A00';
     end if;
*/
     if this_user_id = '' or this_user_id is null or
      	this_passwd = '' or this_passwd is null or
	      this_term_flag = '' or this_term_flag is null  or
        this_stn_id = '' or this_stn_id is null or
        v_userno = '' or v_userno is null or
        this_content = '' or this_content is null then
  	      as_ret_code := '-5';
	      as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	      return;
     end if ;

     flag := substrb(this_user_id,1,1);

     if flag = '8' then --company info
       open get_com_info(this_user_id,this_passwd);
       fetch get_com_info into ret_com_status,ret_com_debit_type,
			       ret_com_info_fee,ret_com_amount,
		     ret_com_end_date,v_productor,ls_mgr_gsmno,ls_agentid,ret_rowid;
       if get_com_info%NOTFOUND = TRUE then
        	as_ret_code := '-1';
        	as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
        	close get_com_info;
        	return ;
       end if;
       close get_com_info;
       if ls_agentid<>'' or ls_agentid is not null then
          begin
            Select status,debit_type,info_fee,amount,end_date Into ret_com_status,ret_com_debit_type,ret_com_info_fee,ret_com_amount,ret_com_end_date
            From m_agent Where agent_id = ls_agentid;
          exception when NO_DATA_FOUND then   --agent not found
	        as_ret_code := '-9';
                as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
                return;

          end;
       end if;
/*
       --add mpsky 2002-04-23
       if instr(v_productor, 'bat')<=0 then    -- is bat allow send batch msg
	        as_ret_code := '-2';
          as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	  return;
       end if;
       if substr(v_conflag,1) = 'MW#' and instr(v_productor, 'mw')<=0 then    -- is mw allow send msg to mw gateway
	        as_ret_code := '-2';
          as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	  return;
       end if;
       --kevin add 2002.5.29 for fujian BBQ
       if substr(v_conflag,1) = 'FU#' and instr(v_productor, 'fu')<=0 then    -- is fu allow send msg to fu gateway
	  as_ret_code := '-2';
          as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	  return;
       end if;
       if substr(v_conflag,1) = 'CU#' and instr(v_productor, 'cu')<=0 then    -- is fu allow send msg to fu gateway
	  as_ret_code := '-2';
          as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	  return;
       end if;

       --kevin end
       if substr(v_conflag,1) = 'SL#' and instr(v_productor, 'sl')<=0 then    -- is mw allow send msg to sl gateway
	        as_ret_code := '-2';
          as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
       	  return;
       end if;
       --end mpsky
*/
       if ret_com_status = 'S' then
	        as_ret_code := '-2';
      	  as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
      	  return;
       end if;
       if ret_com_status = 'L' then
	        as_ret_code := '-7';
      	  as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
      	  return;
       end if;
/*
       --kevin+ 2003/4/3 结算业务才用判断费用
       if this_msgtype='' or this_msgtype is null then
            this_msgtype :='A00';
       end if;
       Select fee_object Into ls_feeobject From m_sertype_parm Where ser_type=this_msgtype;
*/
       if (ret_com_end_date='') or (ret_com_end_date is null) then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
       end if;
       if  ret_com_end_date < sysdate then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
       end if;
     else   --substr(com_id,1,1)<>'8'
	      as_ret_code := '-6';   -- information is not correct.
	      as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	      return;

     end if;


     v_user_no := v_userno;
     if this_time = '' or this_time is null then   --没定时信息
        while v_num <= v_temp loop
           if v_num = v_temp then
              this_user_no := v_user_no;
              if c_content_pos >0 then  --add by xu yongzhi 最后一个号码取出最后一段信息
                this_content :=c_content;
              end if;
           else
              this_user_no := substrb(v_user_no,1,instrb(v_user_no,',',1,1)-1);--modified by cwz 
              if c_content_pos >0 then   --add by xu yongzhi 取出对应号码里的对应信息
                  this_content :=substrb(c_content,1,instrb(c_content,c_divided_sign,1,1)-2);
                  c_content :=substrb(c_content,instrb(c_content,c_divided_sign,1,1)+1);
               end if;
           end if;
           --kevin+ 2002-7.21 限制只能是自营用户
           if instr(v_productor, 'bat')<=0 then
              select NVL(count(gsm_no),0) into v_checkusernum From xmi_userno where
                 gsm_no= substrb(this_user_no,1,7) ;
              if v_checkusernum <1 then
 	         as_ret_code := '-1';   -- user not found.
	         as_ret_str  := this_info_str||'#'||'#'||as_ret_code;

	         return;
              end if;
           end if;
           --end +

           if substr(this_user_no,1,3) < '135' then
             ls_termflag :='U';
           ELSIF substr(this_user_no,1,1)='9' or substr(this_user_no,1,1)='6' THEN
              ls_termflag :='H';  -- kevin+ 02/4/9

           else
             ls_termflag :='M';
           end if;
           begin
             Select p.call_type,p.term_flag,c.ser_type into this_calltype,this_term_flag,ls_sertype
             From m_port p,m_comport c  Where p.port_id=c.port_id and
             c.com_id=this_user_id and c.mo_flag='MT' and c.term_flag=ls_termflag;
           exception WHEN NO_DATA_FOUND then
	           as_ret_code := '-8';   -- 没有定义该用户的端口信息
	           as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	           return;

           end;
           if ((ls_sertype<>'') or (ls_sertype is not null)) and ((this_msgtype='') or (this_msgtype is null)) then
               this_msgtype :=ls_sertype;
           elsif (this_msgtype='') or (this_msgtype is null)  then
               this_msgtype :='A00';
           end if;
           --kevin+ 2003/4/3 结算业务才用判断费用

           Select fee_object Into ls_feeobject From m_sertype_parm Where ser_type=this_msgtype;

           if this_user_no is not null or this_user_no<>'' then
              --add mpsky 2002-04-23
              if this_term_flag ='H' and instr(v_productor, 'hk')<=0 then    -- is mw allow send msg to hk gateway
	               as_ret_code := '-2';
                 as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
                 return;
              end if;

              --kevin+ 2002/9/4区分福建联通和深圳联通
              if (substr(v_conflag,1) = 'SL#') and (this_msgtype = 'mmsq') then
                 this_msgtype :='SLMM';
              end if;
              --end+

             IF ls_feeobject ='N' THEN    --BMS和代收费不需要扣钱
             If ls_agentid='' or ls_agentid is null Then
                If ret_com_amount - ret_com_info_fee>0 then
                   if flag='8' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;
                   else
                     Update m_cust Set amount=amount - ret_com_info_fee
                     Where cust_id=this_user_id ;
                   end if;
                  -- COMMIT;
                Elsif ret_com_amount - ret_com_info_fee=0 Then
                   if flag='8' and ret_com_debit_type='I' then
                      Update m_company Set amount=amount - ret_com_info_fee,status='L'
                      Where com_id=this_user_id ;
                      this_content :='帐号'||this_user_id ||'由于余额不足，暂停使用。';
                      insert into m_callmsg values  (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,ls_mgr_gsmno,this_msgtype,this_content,'N','Y',sysdate,'WEB');
                      commit;
	                    as_ret_code := '-3';   --amount is not enough;
       	              as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	                    return;

                   elsif flag='8' and ret_com_debit_type='D' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;
                   else
                     Update m_cust Set amount=amount - ret_com_info_fee
                     Where cust_id=this_user_id ;
                   end if;
                   --COMMIT;

                Else                      --钱不够 后付费用户可以继续发
                   if flag='8' and ret_com_debit_type='D' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;


                   elsif flag='1' and ret_com_debit_type='D' then
                      Update m_cust Set amount=amount - ret_com_info_fee
                      Where cust_id=this_user_id ;

                   end if;

                   --commit;
                End if;
             Else       --agent_id is not null
                If  (ret_com_amount - ret_com_info_fee)>0 then
                   Update m_agent Set amount=amount - ret_com_info_fee Where agent_id=ls_agentid;
                Elsif  (ret_com_amount - ret_com_info_fee)=0 Then
                   if ret_com_debit_type ='I' then
                      Update m_agent Set amount=amount - ret_com_info_fee,status='L' Where agent_id=ls_agentid;
                      this_content :='代理用户'||ls_agentid ||'由于余额不足，暂停使用。';
                      insert into m_callmsg values  (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,ls_mgr_gsmno,this_msgtype,this_content,'N','Y',sysdate,'WEB');
                      commit;
	                    as_ret_code := '-3';   --amount is not enough;
       	              as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	                    return;

                   else
                      Update m_agent Set amount=amount - ret_com_info_fee Where agent_id=ls_agentid;
                   end if;

                Else                      --钱不够 后付费用户可以继续发
                   if ret_com_debit_type='D' then
                      Update m_agent Set amount=amount - ret_com_info_fee
                      Where agent_id=ls_agentid;

                   end if;
                   --commit;
                End if;
             End if;  --ls_agentid=''
             END IF;  --ls_feeobject='N'

             insert into m_callmsg values (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,this_user_no,this_msgtype,this_content,'N','Y',sysdate,'WEB');

          end if;
     	  v_user_no := substr(v_user_no,instrb(v_user_no,',',1,1)+1);
	      v_num := v_num + 1;
	  end loop;
	  commit;
   	as_ret_code := '00';
	  as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	  Return;
 else               --定时发送
	this_time_ymd := substrb(this_time,1,10);
	this_time_hms := substrb(this_time,12,8);
	while v_num <= v_temp loop
           if v_num = v_temp then
              this_user_no := v_user_no;
              if c_content_pos >0 then   --add by xu yongzhi
                this_content :=c_content;
              end if;
           else
              this_user_no := substr(v_user_no,1,instrb(v_user_no,',',1,1)-1);
              if c_content_pos >0 then   --add by xu yongzhi
                  this_content :=substrb(c_content,1,instrb(c_content,c_divided_sign,1,1)-2); --modified by cwz
                  c_content :=substrb(c_content,instrb(c_content,c_divided_sign,1,1)+1);
               end if;
           end if;

           if substr(this_user_no,1,3) < '135' then
              ls_termflag :='U';
           ELSIF substr(this_user_no,1,1)='9' or substr(this_user_no,1,1)='6' THEN
              ls_termflag :='H';  -- kevin+ 02/4/9

           else
              ls_termflag :='M';
           end if;
           begin
              Select p.call_type,p.term_flag,c.ser_type into this_calltype,this_term_flag,ls_sertype
              From m_port p,m_comport c  Where p.port_id=c.port_id and
              c.com_id=this_user_id and c.mo_flag='MT' and c.term_flag=ls_termflag;
           exception WHEN NO_DATA_FOUND then
	            as_ret_code := '-8';   -- 没有定义该用户的端口信息
	            as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	            return;

           end;
           if ((ls_sertype<>'') or (ls_sertype is not null)) and ((this_msgtype='') or (this_msgtype is null)) then
               this_msgtype :=ls_sertype;
           elsif (this_msgtype='') or (this_msgtype is null)  then
               this_msgtype :='A00';
           end if;
           --kevin+ 2003/4/3 结算业务才用判断费用

           Select fee_object Into ls_feeobject From m_sertype_parm Where ser_type=this_msgtype;


           if this_user_no is not null or this_user_no<>'' then
              --add mpsky 2002-04-23
              if this_term_flag ='H' and instr(v_productor, 'hk')<=0 then    -- is mw allow send msg to hk gateway
	               as_ret_code := '-2';
                 as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
                 return;
              end if;

             IF ls_feeobject ='N' THEN    --BMS和代收费不需要扣钱
             If ls_agentid='' or ls_agentid is null Then
                If ret_com_amount - ret_com_info_fee>0 then
                   if flag='8' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;
                   else
                     Update m_cust Set amount=amount - ret_com_info_fee
                     Where cust_id=this_user_id ;
                   end if;
                  -- COMMIT;
                Elsif ret_com_amount - ret_com_info_fee=0 Then
                   if flag='8' and ret_com_debit_type='I' then
                      Update m_company Set amount=amount - ret_com_info_fee,status='L'
                      Where com_id=this_user_id ;
                      this_content :='帐号'||this_user_id ||'由于余额不足，暂停使用。';
                      insert into m_callmsg values  (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,ls_mgr_gsmno,this_msgtype,this_content,'N','Y',sysdate,'WEB');
                      commit;
	                    as_ret_code := '-3';   --amount is not enough;
       	              as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	                    return;

                   elsif flag='8' and ret_com_debit_type='D' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;
                   else
                     Update m_cust Set amount=amount - ret_com_info_fee
                     Where cust_id=this_user_id ;
                   end if;
                   --COMMIT;

                Else                      --钱不够 后付费用户可以继续发
                   if flag='8' and ret_com_debit_type='D' then
                      Update m_company Set amount=amount - ret_com_info_fee
                      Where com_id=this_user_id ;


                   elsif flag='1' and ret_com_debit_type='D' then
                      Update m_cust Set amount=amount - ret_com_info_fee
                      Where cust_id=this_user_id ;

                   end if;

                   --commit;
                End if;
             Else       --agent_id is not null
                If  (ret_com_amount - ret_com_info_fee)>0 then
                   Update m_agent Set amount=amount - ret_com_info_fee Where agent_id=ls_agentid;
                Elsif  (ret_com_amount - ret_com_info_fee)=0 Then
                   if ret_com_debit_type ='I' then
                      Update m_agent Set amount=amount - ret_com_info_fee,status='L' Where agent_id=ls_agentid;
                      this_content :='代理用户'||ls_agentid ||'由于余额不足，暂停使用。';
                      insert into m_callmsg values  (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,ls_mgr_gsmno,this_msgtype,this_content,'N','Y',sysdate,'WEB');
                      commit;
	                    as_ret_code := '-3';   --amount is not enough;
       	              as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	                    return;

                   else
                      Update m_agent Set amount=amount - ret_com_info_fee Where agent_id=ls_agentid;
                   end if;

                Else                      --钱不够 后付费用户可以继续发
                   if ret_com_debit_type='D' then
                      Update m_agent Set amount=amount - ret_com_info_fee
                      Where agent_id=ls_agentid;

                   end if;
                   --commit;
                End if;
             End if;  --ls_agentid=''
             END IF;  --ls_feeobject='N'

              --insert into m_ordermsg values (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,this_user_no,this_msgtype,this_content,'N','N',sysdate,'WEB');
	      insert into m_ordermsg values (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,this_user_no,this_msgtype,this_content,'N','Y',sysdate,to_date(this_time,'YYYY-MM-DD HH24:MI:SS'),to_date(this_time_ymd,'YYYY-MM-DD'),0,to_date(this_time_ymd,'YYYY-MM-DD'));
           end if;
             v_user_no := substr(v_user_no,instrb(v_user_no,',',1,1)+1);
	     v_num := v_num + 1;
	  end loop;
	  commit;
     	  as_ret_code := '00';
	      as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	      Return;
   end if;  --定时发送end if;
 End if;
  EXCEPTION WHEN OTHERS THEN
     c_sqlcode := sqlcode;
     c_error   := sqlerrm;
     rollback;
     as_ret_code := '-9';
     as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
     return ;
end;
/