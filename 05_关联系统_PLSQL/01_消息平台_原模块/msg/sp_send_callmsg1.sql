-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*         ******************************
 *   该过程将m_callmsg1中due_flag<>'N'
 *   的数据移到m_msglog中
 *   create by kevin  2001.12.25
 **********************************8 */

CREATE OR REPLACE procedure sp_send_callmsg1

IS
  v_CallmsgData m_callmsg1%ROWTYPE;
  CURSOR c_Statistics IS
    SELECT *
      FROM m_callmsg1
      WHERE due_flag<>'N' For update;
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
              v_CallmsgData.due_date,
              v_CallmsgData.due_flag,
              v_CallmsgData.com_id,
              v_CallmsgData.Memo);
        DELETE FROM m_callmsg1 WHERE current of c_Statistics;
    END IF;
    FETCH c_Statistics INTO v_CallmsgData;
  END LOOP;
  CLOSE c_Statistics;
   commit;

EXCEPTION
  WHEN OTHERS THEN
    rollback;
    raise_application_error(-20007, 'error happen!');
END sp_send_callmsg1;
/



