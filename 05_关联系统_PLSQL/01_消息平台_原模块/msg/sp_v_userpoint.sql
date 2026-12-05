-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/***************************************************************************
*                                                                          *
*    cmis voice user assigned the information                              *
*    input parameter : as_term_flag  P/M                                   *
*                      as_user_no    mobile number/stnid#pagerid           *
*                      as_type       card number                           *
*                      as_string     card password                         *
*                      as_respcode   return code                           *
*                      as_respstr    return string                         *
* 									   *
*     writer :  wallace wen                                                *
***************************************************************************/
create or replace procedure sp_v_userpoint
( as_term_flag     IN   varchar2,
  as_stn_id	   IN   varchar2,
  as_user_no       IN   varchar2,
  as_type          IN   varchar2,
  as_string        IN   varchar2,
  as_respcode      OUT  number,
  as_respstr       OUT  varchar2
)
IS 

     this_term_flag  m_cust.term_flag%TYPE;
     this_stn_id     m_cust.stn_id%TYPE;
     stn_id          m_cust.stn_id%TYPE;
     this_user_no    m_cust.user_no%TYPE;
     this_card_id    m_card.card_id%TYPE;
     this_password   m_card.password%TYPE;

     ret_amount      m_card.amount%TYPE;
     ret_status      m_card.status%TYPE;
     ret_rowid	     varchar2(18);
     input_string    varchar2(100);

  begin
     this_term_flag :=as_term_flag;

     if this_term_flag = 'P' then
	input_string := stn_id||'-'||as_user_no;   -- 95800->H
        sp_get_stnpageno(input_string,this_stn_id,this_user_no);
        --stn_id     := as_stn_id;
        --select stn_id into this_stn_id from stn where tel_no=stn_id;
     else
	this_stn_id 	:= 'null';
        this_user_no	:= as_user_no;
     end if;

     if as_type = '1' then
        if as_string = '0001' then
	   insert into m_callmsg values ('S','M',this_stn_id,this_user_no,
		'','深发展','N','N',sysdate,'');
	   commit;
	   as_respcode := 1006;
 	   as_respstr  := '深发展';
	   return;
	else
	   insert into m_callmsg values ('S','M',this_stn_id,this_user_no,
	         '','四川长虹','N','N',sysdate,'');
	   commit;
	   as_respcode := 1006;
	   as_respstr  := '四川长虹';
	   return;
	end if;
     elsif as_type = '2' then
	if as_string = '0755' then 
	   insert into m_callmsg values ('S','M',this_stn_id,this_user_no,
	          '','天气晴朗','N','N',sysdate,'');
	   commit;
	   as_respcode := 1006;
	   as_respstr  := '天气晴朗';
	   return;
	else  
	   dbms_output.put_line('step 2 err');
	   as_respcode := 1000;
	   as_respstr  := '输入参数错';
	   return;
	end if;
     end if;
 
  return;

  EXCEPTION WHEN OTHERS THEN
     as_respcode := 1000;
     as_respstr  := '系统错误';
     rollback;     
     return;
  end sp_v_userpoint;
/
show error;
