-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/***************************************************************************
*                                                                          *
*    cmis voice user open                                                  *
*    input parameter : as_term_flag  P/M                                   *
*                      as_user_no    mobile number/stnid#pagerid           *
*                      as_card_id    card number                           *
*                      as_password   card password                         *
*                      as_respcode   return code                           *
*                                                                          *
* 									   *
*     writer :  wallace wen                                                *
***************************************************************************/
create or replace procedure sp_v_custopen
( as_term_flag     IN   varchar2,
  as_stn_id        IN   varchar2,
  as_user_no       IN   varchar2,
  as_card_id       IN   varchar2,
  as_password      IN   varchar2,
  as_respcode      OUT  number
)
IS 
     cursor Get_Card(cur_card_id varchar2,cur_password varchar2) is
	select status,amount,rowid from m_card 
	  where card_id = cur_card_id and password = cur_password;

     cursor Get_User(cur_stn_id varchar2,cur_user_no varchar2) is
	select rowid  from m_cust
	  where stn_id = cur_stn_id and user_no = cur_user_no;

     this_term_flag  m_cust.term_flag%TYPE;
     this_stn_id     m_cust.stn_id%TYPE;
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
	input_string    := as_stn_id||'-'||as_user_no;
	sp_get_stnpageno(input_string,this_stn_id,this_user_no);
        --this_stn_id     := as_stn_id;
        --this_user_no    := as_user_no;
     else
	this_stn_id 	:= 'null';
	this_user_no	:= as_user_no;
     end if;

     this_card_id   := as_card_id;
     this_password  := as_password;

     open Get_Card(this_card_id,this_password);
     loop 
	fetch Get_Card into ret_status,ret_amount,ret_rowid;
	if Get_Card%NOTFOUND = TRUE then
	   as_respcode := 1007 ;
	   close Get_Card;
	   return;
	else
	   if ret_status = 'E' then 
		as_respcode := 1002;
		close Get_Card;
		return;
	    else
		update m_card set status = 'E' where rowid = ret_rowid;
		close Get_Card;
		exit;
	    end if;
        end if;
     end loop;

     open Get_User(this_stn_id,this_user_no);
     fetch Get_User into ret_rowid;
     if Get_User%FOUND = TRUE then
	as_respcode := 1011;
	close Get_User;
	return;
     else
	insert into m_cust values (m_msg_id.nextval,this_stn_id,this_user_no,
		   'I',this_term_flag,sysdate,'A','',ret_amount,'');
	commit;
	close Get_User;
	as_respcode := 1001;
	return;
     end if;

  close Get_Card;
  close Get_User;
  return;

  EXCEPTION WHEN OTHERS THEN
     as_respcode := 1000;
     rollback;     
     return;
  end sp_v_custopen;
/
show error;
