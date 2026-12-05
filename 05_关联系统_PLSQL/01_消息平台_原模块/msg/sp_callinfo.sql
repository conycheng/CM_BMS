-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 *  sp_call_info 接收从呼叫中心传入的信息
 *  完成用户登录验证和数据存储
 *  type + content 
 * if type = 'L' then   --login
 *    content = "loginid#passwd#"            
 * else type ='S' Then  --save info
 *    content = "loginid#user_id#calling_no#called_no#content#
 * end if          
 *  create by kevin    2002.02.04
 *  modify by 
 ************************************************ */

create or replace procedure sp_call_info
(    as_inputtype        IN   varchar2,
     as_input_string     IN   varchar2,
     as_ret_str		 OUT  varchar2
)
IS
     this_string     varchar2(400);
     posi_1          number(3);
     posi_2          number(3);
     posi_3          number(3);
     posi_4          number(3);
     posi_5          number(3);
     posi_6          number(3);
     this_loginid     	 varchar2(10);
     this_passwd    	 varchar2(10);
     this_content    	 varchar2(250);
     this_user_id    	 varchar2(10);    -- company_id or cust_id
     this_callingno      	 varchar2(20);
     this_calledno  	 varchar2(20);
     ls_userid      varchar2(10);
     ls_passwd      varchar2(10);
     as_ret_code	 varchar2(10);
  begin
     this_string	:= rtrim(ltrim(as_input_string));
     posi_1		:= instrb(this_string,'#',1,1);
     posi_2		:= instrb(this_string,'#',1,2);
     posi_3		:= instrb(this_string,'#',1,3);
     posi_4		:= instrb(this_string,'#',1,4);
     posi_5		:= instrb(this_string,'#',1,5);
     posi_6		:= instrb(this_string,'#',1,6);
     if as_inputtype ='L' then   --login
        this_loginid	:= substrb(this_string,1,posi_1-1);
        this_passwd	:= substrb(this_string,posi_1+1,posi_2-posi_1-1);
        begin
        select user_id,password into ls_userid,ls_passwd from bms_user
          where user_id=this_loginid and password=this_passwd;
          as_ret_str :='0';
        exception when NO_DATA_FOUND then
          as_ret_str:='-1';
        end;
     elsif as_inputtype='S' then
        this_loginid	:= substrb(this_string,1,posi_1-1);
        this_user_id	:= substrb(this_string,posi_1+1,posi_2-posi_1-1);
        this_callingno 	:= substrb(this_string,posi_2+1,posi_3-posi_2-1);
        this_calledno	:= substrb(this_string,posi_3+1,posi_4-posi_3-1);
        this_content 	:= substrb(this_string,posi_4+1,lengthb(this_string)-posi_4 - 1);
        --this_content	:= substrb(this_string,posi_6+1,lengthb(this_string)-posi_6 - 1);
        insert into m_calllog(call_id,login_id,user_id,calling_no,called_no,call_date,content)
        values(m_callid_seq.nextval,this_loginid,this_user_id,this_callingno,this_calledno,sysdate,this_content);
        commit;
        as_ret_str :='0';
     end if;
  EXCEPTION WHEN OTHERS THEN
     rollback;
     as_ret_code := '-1';
     as_ret_str  := '-1';
     return ;
end sp_call_info;
/