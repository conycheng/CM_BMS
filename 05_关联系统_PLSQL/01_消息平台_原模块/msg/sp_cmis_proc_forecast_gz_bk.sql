-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* **************************************************
 * 该过程完成定制广州天气预报后，出柯短信用
 * 每晚6:35点在time.ini中启动
 * create by :zhangjiankun 2002/5/30
 * modify by :Gaozhi 2002/07/03
 * modify by :kevin 2002/10/4 单独发广州的天气预报
 * *********************************************** */
create or replace procedure sp_cmis_proc_forecast_gz
(
	as_ret_code	out varchar2
)
is
	-- 得到用户的定制信息
	cursor	get_xmisub is
	select	a.user_no, a.ser_type
	from	xmisub a, xmiuser b
	where	upper( b.status ) = 'A'
	and	a.user_no = b.user_no
	and a.ser_type ='TQGZ';

	-- 得到用户的ComID和Passwd的cursor
	cursor	get_xmiuser(cur_user_id varchar2) is
	select	c.com_id, b.passwd
	from	xmisub a, m_company b, m_sertype c
	where	a.user_no = cur_user_id
	and	a.ser_type = c.ser_type
	and	c.com_id = b.com_id;

	-- 得到天气预报的内容和ser_type
	cursor	get_xmiinfor(cur_type_id varchar2) IS
    	select	a.inforcontent, b.ser_type
    	from	xmiinfor a, m_sertype b
	where	a.ser_type = cur_type_id
	and	a.ser_type = b.ser_type
        and	a.sendflag = '0' order by intime desc;

	xmisub_rec		get_xmisub%ROWTYPE;	-- 得到用户的定制信息
	xmiuser_rec		get_xmiuser%ROWTYPE;	-- 得到用户的ComID和Passwd的cursor
	xmiinfor_rec		get_xmiinfor%ROWTYPE;	-- 得到天气预报的内容和ser_type

	this_type_id		xmisub.ser_type%TYPE;
	this_com_id		m_callmsg.com_id%TYPE;				-- company_id or cust_id
	this_passwd		m_callmsg.passwd%TYPE;				-- company passwd
	this_call_type		m_callmsg.call_type%TYPE DEFAULT 'F';		-- call machine call_type
	this_term_flag		m_callmsg.term_flag%TYPE DEFAULT 'U'; 		-- P/M/U (U ADDED BY KLW)
	this_stn_id		m_callmsg.stn_id%TYPE DEFAULT 'NULL';		-- call machine stnid
	this_user_no		m_callmsg.user_no%TYPE;  					-- call machine userno
  	this_msg_type		m_callmsg.msg_type%TYPE;                         -- call machine msgtype
  	this_content		m_callmsg.content%TYPE;						-- call machine content
	this_due_flag		m_callmsg.due_flag%TYPE DEFAULT 'N'; 		-- call machine due_flag
	this_pay_flag		m_callmsg.pay_flag%TYPE DEFAULT 'N';		-- call machine pay_flag
	this_memo		m_callmsg.memo%TYPE DEFAULT '天气预报';		-- 附注
	this_num		number;
	this_error		number;
begin
        this_num :=0;
        this_error:=0;

	select	count(a.user_no) into this_num
	from	xmisub a, xmiuser b
	where	upper( b.status ) = 'A'
	and	a.user_no = b.user_no
	and a.ser_type ='TQGZ';
insert into debug values(to_char(this_num),sysdate);
commit;
        this_num :=0;	
	open get_xmisub;
	loop
	   begin
		--取用户定制的服务内容
		fetch get_xmisub INTO xmisub_rec;
		exit when get_xmisub%NOTFOUND;
		
		this_user_no := xmisub_rec.user_no;			-- 得到UserID
		this_type_id := ltrim( rtrim( xmisub_rec.ser_type ) );
									-- 得到TypeID
		if to_number( substr( this_user_no, 1, 3 ) ) >= 135 and
			to_number( substr( this_user_no, 1, 3 ) ) <= 139 then
			this_term_flag := 'M';
			this_call_type := 'S';
		elsif to_number(substr(this_user_no,1,3)) = 133 then
		        this_term_flag :='U';
		        this_call_type :='C';
		else
		        this_term_flag :='U';
		        this_call_type :='F';
		end if;

		--取服务的内容
        	this_content := '';                                     -- 初始化this_content
		open get_xmiinfor( this_type_id );			-- 得到天气预报内容和ser_type
		fetch get_xmiinfor into xmiinfor_rec;
		
		if get_xmiinfor%FOUND then
			this_content := xmiinfor_rec.inforcontent;
                        this_msg_type := xmiinfor_rec.ser_type;
		end if;
		
    		close get_xmiinfor;

		if this_content is not null or this_user_no <> '' then	-- 如果天气预报内容非空
			-- 取用户信息
			open get_xmiuser(this_user_no);
			fetch get_xmiuser into xmiuser_rec;
			
			if get_xmiuser%FOUND then
				this_com_id := xmiuser_rec.com_id;	-- 得到com_id
				this_passwd := xmiuser_rec.passwd;	-- 得到passwd
			
        			insert into m_callmsg
        			( call_id, com_id, passwd, call_type, term_flag, stn_id, user_no,
        			msg_type, content, due_flag, pay_flag, due_date, memo )
	        		values 
        			( m_call_id.nextval, this_com_id, this_passwd, this_call_type, 
        			this_term_flag, this_stn_id, this_user_no, this_msg_type, 
        			this_content, this_due_flag, this_pay_flag, sysdate, this_memo );
                                
                                commit;
                                this_num:=this_num + 1;
			end if;

			close get_xmiuser;
		end if;
	   exception when OTHERS then
	         this_error :=this_error + 1;
	   end;
	end loop;

	close get_xmisub;
	insert into debug values('send'||to_char(this_num),sysdate);
	commit;

	-- 将XMIInfor表更新
	update	XMIinfor 
	set	SendFlag = '1' 
	where	SendFlag = '0' and ser_type ='TQGZ';

  	commit;
  	
         			insert into m_callmsg
        			( call_id, com_id, passwd, call_type, term_flag, stn_id, user_no,
        			msg_type, content, due_flag, pay_flag, due_date, memo )
	        		values 
        			( m_call_id.nextval, '80000013', '8899', 'S', 
        			'M', '', '13903021670', 'A00','正确发送'||to_char(this_num)||'错误'||to_char(this_error), 
        			'N', 'N', sysdate, 'memo' );
                                
                                commit; 	
	insert into debug values('senderror'||to_char(this_error),sysdate);
	commit;

  	as_ret_code := '0';
  	return;

  	exception when OTHERS then
  		rollback;
     	as_ret_code := '-1';
  	
         			insert into m_callmsg
        			( call_id, com_id, passwd, call_type, term_flag, stn_id, user_no,
        			msg_type, content, due_flag, pay_flag, due_date, memo )
	        		values 
        			( m_call_id.nextval, '80000013', '8899', 'S', 
        			'M', '', '13903021670', 'A00','正确发送了'||to_char(this_num)||'错误'||to_char(this_error)||'last gsmno='||this_user_no, 
        			'N', 'N', sysdate, 'memo' );
                                
                                commit; 	     	
    return;

end sp_cmis_proc_forecast_gz;
/