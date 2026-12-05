-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* **************************************************
 * 该过程完成用户定制了信息后定时发送短信用
 * 每晚6点在time.ini中启动
 * create by :kevin 2003/03/03
 * modify by :kevin 2003/3/25 支持小灵通每条信息45个汉字。
 * modify by :
 * *********************************************** */
create or replace procedure sp_send_ordermsg
(
	as_ret_code	out varchar2
)
is
	-- 得到用户的定制信息
	cursor	get_xmisub is
	select	a.subid,a.user_no, a.ser_type
	from	xmisub a, xmiuser b
	where	upper( b.status ) = 'A'
	and	a.user_no = b.user_no;
	--and a.ser_type not in ('TQFZ','TQXM','TQQZ');


	-- 得到天气预报的内容和ser_type
	cursor	get_xmiinfor(cur_type_id varchar2) IS
    	select	a.inforcontent, b.ser_type
    	from	xmiinfor a, m_sertype b
	where	a.ser_type = cur_type_id
	and	a.ser_type = b.ser_type
        and	a.sendflag = '0' order by intime desc;

	xmisub_rec		get_xmisub%ROWTYPE;	-- 得到用户的定制信息
	xmiinfor_rec		get_xmiinfor%ROWTYPE;	-- 得到天气预报的内容和ser_type
	this_type_id		xmisub.ser_type%TYPE;
	this_user_no		xmisub.user_no%TYPE;  					-- call machine userno

				-- call machine userno
  	this_msg_type		g_service.ser_type%TYPE;                         -- call machine msgtype
  	this_content		p_switch.sendcontent%TYPE;	
  	this_subid              xmisub.subid%TYPE;
  	
  	ls_serviceid         varchar2(6);
  	ls_feetype           varchar2(2);
  	ls_feecode           varchar2(7);
  	ls_moflag            varchar2(2);
  	ls_respcode          varchar2(10);
        ln_reg_delivery number;
        ln_fee_usertype number;
  						

begin
	open get_xmisub;
	loop
		--取用户定制的服务内容
		fetch get_xmisub INTO xmisub_rec;
		exit when get_xmisub%NOTFOUND;
		
		this_user_no := xmisub_rec.user_no;			-- 得到UserID
		this_type_id := ltrim( rtrim( xmisub_rec.ser_type ) );
	        this_subid   :=	xmisub_rec.subid;						-- 得到TypeID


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
	           sp_get_fee_parm(this_msg_type,ls_serviceid,ls_feetype,ls_feecode,ls_moflag,ln_fee_usertype,ln_reg_delivery,ls_respcode); 
	 	         --kevin+ 2003/3/25
                   if ls_respcode='0' then 		         
		         if length(this_content)>45 then       
        			insert into p_smsswitch
        			( sid, sourceno,targetno,sendcontent,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type,data_type)
	        		values 
        			( sid_seq.nextval, 'NULL', this_user_no, substr(this_content,1,45), 
        			this_msg_type, '2',ls_feetype, ls_feecode, ls_moflag,'0',sysdate,'0','0'); 

        			insert into p_smsswitch
        			( sid, sourceno,targetno,sendcontent,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type,data_type)
	        		values 
        			( sid_seq.nextval, 'NULL', this_user_no, substr(this_content,46), 
        			this_msg_type, '2',ls_feetype, ls_feecode, ls_moflag,'0',sysdate,'0','0');
        	          else
        			insert into p_smsswitch
        			( sid, sourceno,targetno,sendcontent,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type,data_type)
	        		values 
        			( sid_seq.nextval, 'NULL', this_user_no, this_content, 
        			this_msg_type, '2',ls_feetype, ls_feecode, ls_moflag,'0',sysdate,'0','0'); 
        	           
                          end if;
                          --end+
                    end if;
		end if;
	end loop;

	close get_xmisub;
        commit;


	-- 将XMIInfor表更新
	update	XMIinfor 
	set	SendFlag = '1' 
	where	SendFlag = '0' ;
	--and ser_type not in ('TQFZ','TQXM','TQQZ');

  	commit;
  	as_ret_code := '0';
  	return;

  	exception when OTHERS then
  		rollback;
     	as_ret_code := '-1';
    return;

end ;
/