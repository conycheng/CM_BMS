-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_insert_to_m_visa_info
(
    p_inContent                IN VARCHAR2
    --p_outResult				   OUT VARCHAR2
)
IS
    v_Group_no                 VARCHAR2(13);
    v_Visa_type                VARCHAR2(10);
    v_Visa_info                VARCHAR2(20);
    v_Tran_date                DATE;
    v_Due_result               VARCHAR(40);
    v_Position1				   NUMBER(2);
    v_Position2				   NUMBER(2);
    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);
BEGIN
	v_Position1:=INSTR(p_inContent,',',1,1);
    v_Position2:=INSTR(p_inContent,',',1,2);
	v_Group_no:=SUBSTR(p_inContent,0,v_Position1-1);
    v_Visa_type:=SUBSTR(p_inContent,v_Position1+1,v_Position2-v_Position1-1);
    v_Position1:=INSTR(p_inContent,',',1,3);
    v_Visa_info:=SUBSTR(p_inContent,v_Position2+1,v_Position1-v_Position2-1);
    v_Position2:=INSTR(p_inContent,',',1,4);
    v_Tran_date:=TO_DATE(SUBSTR(p_inContent,v_Position1+1,v_Position2-v_Position1-1)
    			,'YYYY-MM-DD HH24:MI:SS');
    v_Due_result:=SUBSTR(p_inContent,v_Position2+1);
    INSERT INTO m_visa_info(group_no,visa_type,visa_info,tran_date,due_result)
    VALUES(v_Group_no,v_Visa_type,v_Visa_info,v_Tran_date,v_Due_result);
    --就算重复了，出错了，也不管。
    COMMIT;
    --p_outResult:='0';
EXCEPTION
	WHEN OTHERS THEN
			n_sqlcode := sqlcode;
  		v_errtext := sqlerrm;
    	ROLLBACK;
    	insert into prog_error
    	(PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  		values
    	('sp_insert_to_m_visa_info',n_sqlcode,v_errtext,sysdate);
  		commit;
 		  return;
END sp_insert_to_m_visa_info;
/