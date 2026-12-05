-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 *  定制信息分析处理，到发送时间后将需要发送的信息
 *  由m_ordermsg发送到m_callmsg中等待发柯
 *  
 *  create by kevin 02/08/28
 *  modify by 
 ************************************************ */

create or replace procedure sp_ordermsg_anssay

IS


     cursor  get_sendinfo is
        SELECT call_id,com_id,passwd,call_type,term_flag,stn_id,user_no,msg_type,content,pay_flag
        FROM m_ordermsg
        WHERE (ask_time<SYSDATE AND (TRUNC(start_time)<=TRUNC(SYSDATE) AND TRUNC(SYSDATE)<=TRUNC(end_time))
        AND sendtime=TRUNC(SYSDATE)-TRUNC(start_time));

     this_callid  	 m_callmsg.call_id%TYPE;   
     this_comid     	 m_callmsg.com_id%TYPE;  
     this_passwd    	 m_callmsg.passwd%TYPE; 
     this_calltype    	 m_callmsg.call_type%TYPE;
     this_termflag    	 m_callmsg.term_flag%TYPE;
     this_stnid     	 m_callmsg.stn_id%TYPE;
     this_userno  	 m_callmsg.user_no%TYPE;
     this_msgtype	 m_callmsg.msg_type%TYPE;
     this_content	 m_callmsg.content%TYPE;
     this_payflag	 m_callmsg.pay_flag%TYPE;


begin
     Open get_sendinfo;
     Loop
         Fetch get_sendinfo into this_callid,this_comid,this_passwd,this_calltype,this_termflag,this_stnid,this_userno,this_msgtype,this_content,this_payflag;
         Exit WHEN get_sendinfo%NOTFOUND;
         Insert into m_callmsg(call_id,com_id,passwd,call_type,term_flag,stn_id,user_no,msg_type,content,due_flag,pay_flag,due_date,memo)
         Values(this_callid,
                this_comid,
                this_passwd,
                this_calltype,
                this_termflag,
                this_stnid,
                this_userno,
                this_msgtype,
                this_content,
                'N',
                this_payflag,
                sysdate,
                'ordermsg'
                );

           If sqlcode=0 Then
              update m_ordermsg set sendtime=sendtime+1 where call_id=this_callid;
           End if;
                  
     End loop;
     close get_sendinfo;
     commit; 
end sp_ordermsg_anssay;
/