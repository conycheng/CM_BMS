-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/********************************************
 *   该过程将m_callmsg中due_flag<>'N'
 *   的数据移到m_msglog和m_msglog2中
 *   create by kevin  2001.12.25
 *   modified by sam  2003-3-6
 ********************************************/

CREATE OR REPLACE procedure sp_send_callmsg

IS
  v_CallmsgData m_callmsg%ROWTYPE;
  CURSOR c_Statistics IS
    SELECT *
      FROM m_callmsg
      WHERE due_flag<>'N'
      AND rownum <= 10000 For update;

  l_count  number;

  -- the error code
  n_sqlcode      number(10);
  v_errtext      varchar2(200);

BEGIN
  OPEN c_Statistics;
  FETCH c_Statistics INTO v_CallmsgData;
  WHILE c_Statistics%FOUND LOOP
    If LENGTH(LTRIM(v_CallmsgData.call_id))>0 Then
			--插入m_msglog
      INSERT INTO m_msglog (call_id, stn_id, user_no,sys_id, msg_type, content, due_date, due_flag, com_id, memo)
        VALUES (v_CallmsgData.call_id,
          v_CallmsgData.term_flag,
          v_CallmsgData.user_no,
          v_CallmsgData.call_type,
          v_CallmsgData.msg_type,
          v_CallmsgData.content,
          v_CallmsgData.due_date,
          v_CallmsgData.due_flag,
          v_CallmsgData.com_id,
          v_CallmsgData.Memo);
        --插入m_msglog2，供227的sp_insert_msglog调用。add by Sam 2003-3-6
       INSERT INTO m_msglog2 (call_id, stn_id, user_no,sys_id, msg_type, content, due_date, due_flag, com_id, memo)
        VALUES (v_CallmsgData.call_id,
          v_CallmsgData.term_flag,
          v_CallmsgData.user_no,
          v_CallmsgData.call_type,
          v_CallmsgData.msg_type,
          v_CallmsgData.content,
          v_CallmsgData.due_date,
          v_CallmsgData.due_flag,
          v_CallmsgData.com_id,
          v_CallmsgData.Memo);

      --kevin+ 2002.10.29 for fiter msg to display
      if (v_CallmsgData.Memo = '2错误代码 信息被过滤！') or (v_CallmsgData.Memo='有非法字符被过滤') then
        INSERT INTO m_callmsg1 (call_id, com_id,call_type,term_flag,stn_id, user_no,msg_type, content, due_date, due_flag,memo)
          VALUES (v_CallmsgData.call_id,
            v_CallmsgData.com_id,
            v_CallmsgData.call_type,
            v_CallmsgData.term_flag,
            v_CallmsgData.stn_id,
            v_CallmsgData.user_no,
            v_CallmsgData.msg_type,
            v_CallmsgData.content,
            v_CallmsgData.due_date,
            v_CallmsgData.due_flag,
            v_CallmsgData.Memo);
      end if;
      --end+
      DELETE FROM m_callmsg WHERE current of c_Statistics;
    END IF;
    FETCH c_Statistics INTO v_CallmsgData;
  END LOOP;
  CLOSE c_Statistics;
  commit;
  return;

  EXCEPTION WHEN OTHERS THEN
    n_sqlcode := sqlcode;
    v_errtext := sqlerrm;
    rollback;
    insert into prog_error
      (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
    values
      ('sp_send_callmsg',n_sqlcode,v_errtext,sysdate);
    commit;
    return;
END sp_send_callmsg;
/