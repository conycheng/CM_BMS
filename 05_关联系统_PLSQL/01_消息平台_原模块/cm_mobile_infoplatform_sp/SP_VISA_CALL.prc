-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE "SP_VISA_CALL"
IS
	v_gsmno		varchar2(11);
	v_groupno	varchar2(13);
	v_result	varchar2(20);
	v_rowid		varchar2(20);
	v_content	varchar2(60);
	v_passwd	varchar2(20);
	i					number;
	v_count		number;

	-- the error code
 	n_sqlcode      number(10);
 	v_errtext	     varchar2(200);

CURSOR msg_cursor IS
  SELECT rowid,group_no,due_result
  FROM m_visa_info
  WHERE dflag='N';
CURSOR gsm_cursor IS
  SELECT gsm_no
  FROM m_visa
  WHERE group_no = v_groupno;
BEGIN
  OPEN msg_cursor;
  LOOP
    FETCH msg_cursor INTO v_rowid,v_groupno,v_result;
    EXIT WHEN msg_cursor%NOTFOUND;
    v_content := v_groupno+': '+v_result;
    OPEN gsm_cursor;
    LOOP
      i := 0;
      SELECT count(*) INTO v_count
      FROM m_visa WHERE group_no=v_groupno;
      FETCH gsm_cursor INTO v_gsmno;
      EXIT WHEN gsm_cursor%NOTFOUND;
      BEGIN
      	select passwd into v_passwd from m_company where com_id = '80000089';

        INSERT INTO m_callmsg(call_id,com_id,passwd,
        call_type,term_flag,user_no,msg_type,content,due_flag,pay_flag)
        VALUES(m_call_id.nextval,'80000089',v_passwd,'S','M',v_gsmno,
             'A00',v_content,'N','N');
        i := i + 1;
      EXCEPTION
        WHEN others THEN
          rollback;
      END;
    END LOOP;
    CLOSE gsm_cursor;
    if i=v_count then
     UPDATE m_visa_info SET dflag='Y',ddate=sysdate
     WHERE rowid=v_rowid;
    END IF;
  END LOOP;
  CLOSE msg_cursor;
    COMMIT;

EXCEPTION
  WHEN others THEN
	  n_sqlcode := sqlcode;
    v_errtext := sqlerrm;
    ROLLBACK;

END;
/
