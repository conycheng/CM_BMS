-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 *  sp_msglog_bak 该过程每天22点将m_msglog中的数据移到m_msglog2中备份
 *  
 *  create by kevin    2002.04.12
 *  modify by 
 ************************************************ */

create or replace procedure sp_msglog_bak

IS

CURSOR c_Statistics IS
  SELECT *
  FROM m_msglog
  WHERE due_date<ADD_MONTHS(SYSDATE,-2) and rownum < 20001 For update;

  v_MsglogData m_msglog%ROWTYPE;

  -- the error code
  n_sqlcode      number(10);
  v_errtext	 varchar2(200);

BEGIN
  OPEN c_Statistics;
  FETCH c_Statistics INTO v_MsglogData;
  WHILE c_Statistics%FOUND LOOP
    If LENGTH(LTRIM(V_MsglogData.call_id))>0 Then
    	INSERT INTO m_msglog2 (call_id, com_id,stn_id,
      	user_no, msg_type,sys_id,content, due_flag,
        due_date, memo)
      VALUES (V_MsglogData.call_id,
              V_MsglogData.com_id,
              V_MsglogData.stn_id,
              V_MsglogData.user_no,
              V_MsglogData.msg_type,
              V_MsglogData.sys_id,
              V_MsglogData.content,
              V_MsglogData.due_flag,
              V_MsglogData.due_date,
              V_MsglogData.memo
              );
      DELETE FROM m_msglog WHERE current of c_Statistics;
    END IF;
    FETCH c_Statistics INTO V_MsglogData;
  END LOOP;
  close c_Statistics;
        commit;
  	return;


  EXCEPTION WHEN OTHERS THEN
  	n_sqlcode := sqlcode;
		v_errtext := sqlerrm;
  	ROLLBACK;
  	insert into prog_error
    	(PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  	values
    	('sp_msglog_bak',n_sqlcode,v_errtext,sysdate);
  	commit;

    return ;
end sp_msglog_bak;
/