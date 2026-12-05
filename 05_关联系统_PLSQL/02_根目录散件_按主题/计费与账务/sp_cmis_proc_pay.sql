-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*   ***************************************8
     * 该过程被119.237的sms_server 9000进程调用
     * 完成代收费的信息处理
     * 格式为info_id#user_id#passwd#sourceno#targetno#msgtype#content#data_type#mobile_vendor#mobile_model#encodetype
     * out parm: -1 用户不存在 -2 强制停服务 -3 用户余额不足 -4 用户服务到期
     *           -5 传入信息不合协议 -6 用户帐号非法 -7 欠费停止服务 -9其他错误
     *           -8 端口没定义
     *           00 成功
     * create by kevin 04/4/2
     * modify by kevin 04/4/4 内容》60 分拆
     ****************************************** */

Create Or Replace Procedure sp_cmis_proc_pay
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
     posi_7          number(12);
     posi_8          number(12);
     posi_9          number(12);
     posi_10          number(12);
     i                number;

cursor  get_com_info(cur_com_id varchar2,cur_com_passwd varchar2) is
  	select status,debit_type,info_fee,amount,end_date,rowid from m_company
	  where com_id = cur_com_id and passwd = cur_com_passwd;

     this_user_no    	 m_callmsg.user_no%TYPE;  --call machine pagerno
     this_content    	 m_callmsg.content%TYPE;
     this_user_id    	 varchar2(10);    -- company_id or cust_id
     this_passwd     	 varchar2(6);    -- company passwd or cust passwd
     this_input_str  	 varchar2(4096);  -- stn_id-user_no or mobile number
     ls_serviceid        varchar2(6);
     ls_feetype          varchar2(2);
     ls_feecode          varchar2(7);
     ls_srno             varchar2(15);
     ls_targetno         varchar2(15);
     ls_datatype         varchar2(12);
     ls_mob_vendor       varchar2(23);
     ls_mob_model        varchar2(16);
     ls_encodetype       varchar2(2);
     ln_moflag           number;
     ls_repcode         varchar2(20);
     ln_fee_usertype     number;
     ln_delivery         number;
     this_info_str	 varchar2(20);

     ret_com_status  	 m_company.status%TYPE;
     ret_com_debit_type  m_company.debit_type%TYPE;
     ret_com_end_date	 m_company.end_date%TYPE;
     ret_com_amount	 m_company.amount%TYPE;
     ret_com_info_fee	 m_company.info_fee%TYPE;

     ret_rowid	     	  varchar2(18);
     flag		  varchar2(2);

     as_ret_code	      varchar2(10);
     ls_sendcontent       varchar2(150);
     this_msgtype        varchar2(35);


 begin

     this_string	:= rtrim(ltrim(as_input_string));

     posi_1		:= instrb(this_string,'#',1,1);
     posi_2		:= instrb(this_string,'#',1,2);
     posi_3		:= instrb(this_string,'#',1,3);
     posi_4		:= instrb(this_string,'#',1,4);
     posi_5		:= instrb(this_string,'#',1,5);
     posi_6		:= instrb(this_string,'#',1,6);

     posi_7		:= instrb(this_string,'#',1,7);
     posi_8		:= instrb(this_string,'#',1,8);
     posi_9		:= instrb(this_string,'#',1,9);
     posi_10		:= instrb(this_string,'#',1,10);

     this_info_str	:= substrb(this_string,1,posi_1-1);
     this_user_id	:= substrb(this_string,posi_1+1,posi_2-posi_1-1);
     this_passwd  	:= substrb(this_string,posi_2+1,posi_3-posi_2-1);
     ls_srno  	        := substrb(this_string,posi_3+1,posi_4-posi_3-1);
     ls_targetno 	:= substrb(this_string,posi_4+1,posi_5-posi_4-1);
     this_msgtype       := substrb(this_string,posi_5+1,posi_6-posi_5-1);
     this_content	:= substrb(this_string,posi_6+1,posi_7-posi_6-1);
     ls_datatype	:= substrb(this_string,posi_7+1,posi_8-posi_7-1);
     ls_mob_vendor	:= substrb(this_string,posi_8+1,posi_9-posi_8-1);
     ls_mob_model	:= substrb(this_string,posi_9+1,posi_10-posi_9-1);
     ls_encodetype	:= substrb(this_string,posi_10+1,lengthb(this_string)-posi_10 - 1) ;



     if this_user_id = '' or this_user_id is null or
      	this_passwd = '' or this_passwd is null or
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
		     ret_com_end_date,ret_rowid;
       if get_com_info%NOTFOUND = TRUE then
        	as_ret_code := '-1';
        	as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
        	close get_com_info;
        	return ;
       end if;
       close get_com_info;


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

       if (ret_com_debit_type='D' and ret_com_end_date='') or (ret_com_debit_type='D' and ret_com_end_date is null) then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
       end if;
       if ret_com_debit_type = 'D' and ret_com_end_date < sysdate then
	        as_ret_code := '-4';   --time is over;
	        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	        return;
       end if;
     else   --substr(com_id,1,1)<>'8'
	      as_ret_code := '-6';   -- information is not correct.
	      as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
	      return;

     end if;

     if this_msgtype='' or this_msgtype is null then
         this_msgtype :='A00';
     end if;
     if ls_datatype='' or ls_datatype is null then
        ls_datatype :='0';    --文本
     end if;

     if ls_encodetype='' or ls_encodetype is null then
        ls_encodetype :='2';    --GB码
     end if;
     --取费用信息
     sp_get_fee_parm(this_msgtype,'N','075595800',ls_serviceid,ls_feetype,ls_feecode,ln_moflag,ln_fee_usertype,ln_delivery,ls_repcode);
     if ls_repcode<>'0' then
        as_ret_code := '-9';   -- other error sertype not found.
        as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
        return;

     end if;
     i :=0;
     while i<ceil(length(this_content)/60) loop   --每条短信60字
           ls_sendcontent :=substr(this_content,i*60+1,60);
           insert into p_smsswitch( sid, sourceno,targetno,sendcontent,data_type,mobile_vendor,mobile_model,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type)
       		values ( sid_seq.nextval, ls_srno, ls_targetno, ls_sendcontent, ls_datatype,ls_mob_vendor,ls_mob_model,
        			this_msgtype, ls_encodetype,ls_feetype, ls_feecode, ln_moflag,'0',sysdate,ln_fee_usertype);
           i :=i+1;
     end loop;
     commit;
     as_ret_code :='00';
     as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
     return ;

  EXCEPTION WHEN OTHERS THEN
     rollback;
     as_ret_code := '-9';
     as_ret_str  := this_info_str||'#'||'#'||as_ret_code;
     return ;
end;
/