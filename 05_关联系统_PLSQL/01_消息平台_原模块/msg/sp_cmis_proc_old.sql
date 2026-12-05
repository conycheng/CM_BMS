-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 *  sp_cmis_proc 接收从网上传入的信息(sf_server 9910)
 *  经转换后放入m_callmsg或m_ordermsg中(一次性处理单个号码)
 *  输入格式为 info_id#user_id#passwd#flag#user_no#msgtype#content
 *  create by wenyi    2001.05.10
 *  modify by
 ************************************************ */

create or replace procedure sp_cmis_proc
(
     as_input_string     IN   varchar2,
     as_ret_str		 OUT  varchar2
)
IS
     this_string     varchar2(250);
     posi_1          number(2);
     posi_2          number(2);
     posi_3          number(2);
     posi_4          number(2);
     posi_5          number(2);
     posi_6          number(2);

     cursor  get_com_info(cur_com_id varchar2,cur_com_passwd varchar2) is
	select status,debit_type,info_fee,amount,end_date,rowid from m_company
	  where com_id = cur_com_id and passwd = cur_com_passwd;

     cursor get_cust_info(cur_cust_id varchar2,cur_cust_passwd varchar2 ) is
	select status,due_date,amount,rowid  from m_cust
	  where cust_id = cur_cust_id and passwd = cur_cust_passwd;

     this_term_flag  	 m_callmsg.term_flag%TYPE;   --P/M/U (U ADDED BY KLW)
     this_stn_id     	 m_callmsg.stn_id%TYPE;  --call machine stnid
     this_user_no    	 m_callmsg.user_no%TYPE; --call machine pagerno
     this_content    	 m_callmsg.content%TYPE;
     this_user_id    	 varchar2(10);    -- company_id or cust_id
     this_passwd     	 varchar2(6);    -- company passwd or cust passwd
     this_input_str  	 varchar2(100);  -- stn_id-user_no or mobile number
     this_time		 varchar2(100);
     this_info_str	 varchar2(20);

     ret_com_status  	 m_company.status%TYPE;
     ret_com_debit_type  m_company.debit_type%TYPE;
     ret_com_end_date	 m_company.end_date%TYPE;
     ret_com_amount	 m_company.amount%TYPE;
     ret_com_info_fee	 m_company.info_fee%TYPE;

     ret_cust_status  	 m_cust.status%TYPE;
     ret_cust_due_date	 m_cust.due_date%TYPE;
     ret_cust_amount	 m_cust.amount%TYPE;
     this_calltype	 m_callmsg.call_type%TYPE DEFAULT 'S';

     ret_rowid	     	 varchar2(18);
     flag		 varchar2(10);
     this_time_ymd	 varchar2(20);
     this_time_hms	 varchar2(20);
     this_msgtype        varchar2(6);
     require_time	 date;
     as_ret_code	 varchar2(10);

  begin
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
     this_time    	:= substrb(this_string,posi_5+1,posi_6-posi_5-1);
     --this_msgtype    	:= substrb(this_string,posi_5+1,posi_6-posi_5-1);
     this_content	:= substrb(this_string,posi_6+1,lengthb(this_string)-posi_6 - 1);

/*
     begin    --add kevin for log 01/9/6

        insert into m_socketlog values(sysdate,this_string);
        commit;
     EXCEPTION WHEN OTHERS THEN
        ROLLBACK;
        as_ret_code :='-6';
        as_ret_str :=this_info_str||'#'||this_input_str||'#'||as_ret_code;
        return;
     end;
     --close by kevin 2001.12.28
  */
     if this_term_flag = 'P' then
       this_stn_id	:= substrb(this_input_str,1,instrb(this_input_str,'-',1,1)-1);
       this_user_no	:= substrb(this_input_str,instrb(this_input_str,'-',1,1)+1,lengthb(this_input_str)-instrb(this_input_str,'-',1,1));
     else
       this_stn_id	:= 'null';
       this_user_no 	:= this_input_str;

       if (length(this_user_no)<>11) and (length(this_user_no)<>8) then
  	    as_ret_code := '-5';
	    as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	    return;
       end if;  --kevin add 02/01/10

       IF substr(this_input_str,1,3) < '135' THEN -- added by klw
          this_term_flag :='U';
       Else
          this_term_flag :='M';
       END IF;
       --kevin + 02/4/9
       If ((substr(this_input_str,1,1)='9') or (substr(this_input_str,1,1)='6')) and length(this_input_str)=8 Then
          this_term_flag :='H';   --hk user
       End if;
       --end kevin
     end if;

     if this_user_id = '' or this_user_id is null or
	this_passwd = '' or this_passwd is null or
	this_term_flag = '' or this_term_flag is null  or
        this_stn_id = '' or this_stn_id is null or
        this_user_no = '' or this_user_no is null or
        this_content = '' or this_content is null then
  	as_ret_code := '-5';
	as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	return;
     end if ;

     flag := substrb(this_user_id,1,1);

     if flag = '1' then  --cust info
       open get_cust_info(this_user_id,this_passwd);
       fetch get_cust_info into ret_cust_status,ret_cust_due_date,ret_cust_amount,ret_rowid;
       if get_cust_info%NOTFOUND = TRUE then
  	as_ret_code := '-1';
	as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	close get_cust_info;
  	return ;
       end if;
	close get_cust_info;

       if ret_cust_status != 'A' then
	  as_ret_code := '-2';
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;
       --if ret_cust_amount < 0.1 then //modified by klw 12.20
	  --as_ret_code := '-3';   --amount is not enough;
	  --as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  --return;
    --end if;
       if ret_cust_due_date < sysdate then
	  as_ret_code := '-4';   --time is over;
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;
     end if;

     if flag = '8' then --company info
       open get_com_info(this_user_id,this_passwd);
       fetch get_com_info into ret_com_status,ret_com_debit_type,
				ret_com_info_fee,ret_com_amount,
				ret_com_end_date,ret_rowid;
       if get_com_info%NOTFOUND = TRUE then
  	as_ret_code := '-1';
	as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	close get_com_info;
  	return ;
       end if;
       close get_com_info;
       if ret_com_status != 'A' then
	  as_ret_code := '-2';
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;
       if ret_com_debit_type = 'I' and  ret_com_amount < ret_com_info_fee  then
	  as_ret_code := '-3';   --amount is not enough;
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;
       if (ret_com_debit_type = 'D' and ret_com_end_date='') or (ret_com_debit_type = 'D' and ret_com_end_date is null) then
	  as_ret_code := '-4';   --time is over;
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;

       if ret_com_debit_type = 'D' and ret_com_end_date < sysdate then
	  as_ret_code := '-4';   --time is over;
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
       end if;
     end if;

     if flag != '8' and flag != '1'  then -- not cust or company
	  as_ret_code := '-6';   -- information is not correct.
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
	  return;
     end if;

     if substr(this_user_no,1,3)<'135' then
         this_calltype :='S';
     end if;
     if this_time = '' or this_time is null then
     	  insert into m_callmsg values (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,this_user_no,'A00',this_content,'N','N',sysdate,'WEB9910');
     	  commit;
     	  as_ret_code := '00';
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
     else
	  this_time_ymd := substrb(this_time,1,10);
	  this_time_hms := substrb(this_time,12,8);
	  insert into m_ordermsg values (m_call_id.nextval,this_user_id,this_passwd,this_calltype,this_term_flag,this_stn_id,this_user_no,'A00',this_content,'N','N',sysdate,to_date(this_time,'YYYY-MM-DD HH24:MI:SS'),to_date(this_time_ymd,'YYYY-MM-DD'),0,to_date(this_time_ymd,'YYYY-MM-DD'));
  	  commit;
     	  as_ret_code := '00';
	  as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
     end if;

     commit;
     return;

  EXCEPTION WHEN OTHERS THEN
     rollback;
     as_ret_code := '-1';
     as_ret_str  := this_info_str||'#'||this_input_str||'#'||as_ret_code;
     return ;
end sp_cmis_proc;
/