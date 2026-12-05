-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE trigger tr_m_callmsg1_afterstatement
 AFTER UPDATE OF due_flag ON m_callmsg1
DECLARE
  v_CallmsgData m_callmsg1%ROWTYPE;
  CURSOR c_Statistics IS
    SELECT *
      FROM m_callmsg1
      WHERE due_flag<>'N';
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
    END IF;
    FETCH c_Statistics INTO v_CallmsgData;
  END LOOP;
  CLOSE c_Statistics;
  DELETE FROM m_callmsg1 WHERE due_flag<>'N';
EXCEPTION
  WHEN OTHERS THEN
    raise_application_error(-20007, 'error happen!');
END tr_m_callmsg1_afterstatement;

