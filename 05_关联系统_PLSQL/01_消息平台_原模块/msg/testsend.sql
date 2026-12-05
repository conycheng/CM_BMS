-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/*         ******************************
 *   该过程将m_msglog2中的LOG放到m_msglog中
 *   m_msglog2为过期的发送数据
 *   create by kevin  2001.12.25
 **********************************8 */
 
CREATE OR REPLACE procedure sp_send_test

IS
  v_CallmsgData m_msglog2%ROWTYPE;
  CURSOR c_Statistics IS
    SELECT *
      FROM m_msglog2
      WHERE due_date>=to_date('2001.11.01','yyyy.mm.dd') and rownum<=5000;
  l_count  number(4);
BEGIN
  OPEN c_Statistics;
  FETCH c_Statistics INTO v_CallmsgData;
  WHILE c_Statistics%FOUND LOOP
    If LENGTH(LTRIM(v_CallmsgData.call_id))>0 Then
              INSERT INTO m_msglog (call_id, stn_id, user_no, msg_type, content, due_date, due_flag, com_id, memo)
      VALUES (v_CallmsgData.call_id,
              v_CallmsgData.stn_id,
              v_CallmsgData.user_no,
              v_CallmsgData.msg_type,
              v_CallmsgData.content,
              SYSDATE,
              v_CallmsgData.due_flag,
              v_CallmsgData.com_id,
              v_CallmsgData.Memo);
        DELETE FROM m_msglog2 WHERE call_id = v_CallmsgData.call_id;
        commit;
              
    END IF;
    FETCH c_Statistics INTO v_CallmsgData;
  END LOOP;
  CLOSE c_Statistics;
  
EXCEPTION
  WHEN OTHERS THEN
  rollback;
    raise_application_error(-20007, 'error happen!');
END sp_send_test;
/



