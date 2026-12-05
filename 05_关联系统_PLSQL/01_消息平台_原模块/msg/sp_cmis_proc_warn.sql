-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*****************************************
  * 该过程被119.237的timer.ini进程调用；
  * 完成数据库中天气信息未及时更新时的警示；
  * 格式为mobileno 
  * 返回0表示没有更新，返回1表示已经更新，返回NULL表示出错,
  * 返回-1表示手机号码出错。
  * build by sam 2002-5-31；
  ********************************************/

Create Or Replace Procedure sp_cmis_proc_warn
(
	as_in_mobileno		IN	varchar2,
	as_ret_code			OUT	varchar2
)
IS
	this_type_id		xmisub.typeid%TYPE;
	this_com_id	    	m_callmsg.com_id%TYPE;							-- company_id or cust_id
	this_passwd     	m_callmsg.passwd%TYPE;							-- company passwd
	this_call_type		m_callmsg.call_type%TYPE DEFAULT 'S';			-- call machine call_type
	this_term_flag		m_callmsg.term_flag%TYPE DEFAULT 'U'; 			-- P/M/U
	this_stn_id     	m_callmsg.stn_id%TYPE DEFAULT 'NULL';			-- call machine stnid
	this_user_no    	m_callmsg.user_no%TYPE;  						-- call machine userno
  	this_msg_type		m_callmsg.msg_type%TYPE DEFAULT 'FJTQ';          -- call machine msgtype
  	this_content    	m_callmsg.content%TYPE ;						-- call machine content
	this_due_flag		m_callmsg.due_flag%TYPE DEFAULT 'N'; 			-- call machine due_flag
	this_pay_flag		m_callmsg.pay_flag%TYPE DEFAULT 'N';			-- call machine pay_flag
	this_memo           m_callmsg.memo%TYPE DEFAULT '天气预报警示'; 	-- 附注
	infor_count			number;
	
BEGIN
	infor_count := 0;
	SELECT count(*) INTO infor_count FROM XMIInfor 
		WHERE SendFlag='0' AND InTime>trunc(sysdate);
	
	IF infor_count = 0 THEN												-- 无更新记录，通知		
		
		IF as_in_mobileno IS NULL OR LENGTH(as_in_mobileno)<>11 
			OR SUBSTR(as_in_mobileno,1,2)<>'13' THEN
			as_ret_code := -1;
			RETURN;
		END IF;
		
		this_user_no := as_in_mobileno;
		IF to_number(substr(this_user_no,1,3))>=135 AND
			to_number(substr(this_user_no,1,3))<=139 THEN
			this_term_flag := 'M';
			this_call_type := 'S';
			this_msg_type :='A00';
		        this_content := '请注意，今天广东天气预报信息尚未录入，请尽快录入。';
		        this_com_id := '80000134';
                ELSE
                        this_term_flag := 'U';
                        this_call_type := 'F';
                        this_msg_type :='FJTQ';			
		        this_content := '请注意，今天福建天气预报信息尚未录入，请尽快录入。';
		        this_com_id := '80000145';
		END IF;
		
		
		
										-- Com_id和passwd
		SELECT passwd INTO this_passwd FROM m_company WHERE com_id = this_com_id;
				
		INSERT INTO m_callmsg values(m_call_id.nextval,this_com_id,this_passwd,
				this_call_type,this_term_flag,this_stn_id,this_user_no,this_msg_type,
				this_content,this_due_flag,this_pay_flag,sysdate,this_memo);
		COMMIT;
		as_ret_code := 0;
		RETURN;
	ELSE																-- 表数据已经更新
		as_ret_code :=1;
		RETURN;		
	END IF;
	
	EXCEPTION WHEN OTHERS THEN
  		ROLLBACK;
     	as_ret_code := 'NULL';
    RETURN;	
    
END sp_cmis_proc_warn;
/