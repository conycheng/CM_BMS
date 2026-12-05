-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger tr_m_intimemsg_afterrow
  AFTER INSERT ON m_intimemsg
  FOR EACH ROW
DECLARE
  v_CustData m_cust%ROWTYPE;
  CURSOR c_Statistics IS
    SELECT * 
      FROM m_cust
      WHERE com_id IN (SELECT com_id FROM m_company WHERE memo='webinfo');
BEGIN
  OPEN c_Statistics;
  FETCH c_Statistics INTO v_CustData;

  WHILE c_Statistics%FOUND LOOP
    IF LENGTH(LTRIM(v_CustData.stn_id))>0 AND LENGTH(LTRIM(v_CustData.user_no))>0 THEN
      INSERT INTO m_callmsg
        VALUES (m_call_id.nextval,v_CustData.com_id,v_CustData.passwd,'S',v_CustData.term_flag,v_CustData.stn_id,v_CustData.user_no,'IT',:new.title,'N','N',sysdate,'intime');
    END IF;
    FETCH c_Statistics INTO v_CustData;
  END LOOP;

  CLOSE c_Statistics;
EXCEPTION
  WHEN OTHERS THEN
    raise_application_error(-20007, 'error happen!');
END tr_m_intimemsg_afterrow;