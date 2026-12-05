-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_visa
(in_contents in varchar2,user in varchar2,pass in varchar2,out_ret out varchar2,out_errstr out varchar2)
as
v_gsm_no    varchar(11);
v_group_no  varchar(13);
v_group_no_tmp varchar(14);
v_open_date date;
v_status    char(1);
v_city_id   varchar(7);
v_user_id   varchar(8);
v_flag	char(1);
v_tmp		char(1);
tmps        varchar(40);
v_pos       integer;
v_len		integer;
in_content   varchar2(100);
message      varchar2(150);
v_tlen	integer;
begin
v_pos:=1;
v_len:=0;
v_flag:='N';
v_tlen:=LENGTH(in_content);
if(v_tlen<=2 or v_tlen>2 and (SUBSTR(in_content,1,1)!='#' or SUBSTR(in_content,v_tlen-1,1)!='#')) then

      out_ret:='105';
      out_errstr:='Length very short or format is error';
	return ;
end if;
--in_content:=SUBSTR(in_contents,2,v_tlen-2);
in_content:=in_contents;
v_len:=INSTR(in_content,'*',v_pos);
v_pos:=v_len+1;
v_len:=INSTR(in_content,'*',v_pos);
		if v_len>0	then
			v_user_id:=SUBSTR(in_content,v_pos,v_len-v_pos);
			v_pos:=v_len+1;
		end if;
		insert into debug values (sysdate,v_user_id);
		commit;
		v_len:=INSTR(in_content,'*',v_pos);
		if v_len-v_pos=1 then
			v_tmp:=SUBSTR(in_content,v_pos,v_len-v_pos);
			if v_tmp='1' then
				v_flag:='H';
			elsif v_tmp='2' then
				v_flag:='P';
			end if;
		end if;
                insert into debug values (sysdate,v_flag);
                commit;

		v_pos:=v_len+1;
		v_len:=INSTR(in_content,'*',v_pos);
		if v_len>0	then
			v_gsm_no:=SUBSTR(in_content,v_pos,v_len-v_pos);
			v_pos:=v_len+1;
		end if;
                insert into debug values (sysdate,v_gsm_no); --Ruser_id);
                commit;

		v_group_no_tmp:=SUBSTR(in_content,v_pos);
                insert into debug values (sysdate,v_group_no_tmp);
                commit;
		v_len:=LENGTH(v_group_no_tmp);
		if (v_len>=2) then
		v_group_no:=SUBSTR(v_group_no_tmp,1,v_len-1);
		end if;
		if (v_len>=2) then
		v_group_no:=v_group_no||v_flag;
		else
		v_group_no:=v_flag;
		end if;
	                insert into debug values (sysdate,v_group_no);
                commit;

		v_status:='A';
		insert into m_visa(gsm_no,group_no,open_date,status,city_id,user_id)
		values(v_gsm_no,v_group_no,sysdate,v_status,v_city_id,v_user_id);
	commit;
	out_ret:='100';
	out_errstr:='定制成功';
	tmps:=',您的团组受理号为，';
	message:='尊敬的客户：您已经定制了1258短讯发送签证通知服务，您的手机号码为：';
	message:=message||v_gsm_no;
	message:=message||tmps;
	message:=message||v_group_no;
	message:=message||'';
insert into m_callmsg(call_id,com_id,passwd,call_type,term_flag,stn_id,user_no,msg_type,content,due_flag,pay_flag,due_date,memo) values (m_call_id.nextval,user,pass,'S','M',NULL,v_gsm_no,'A00',message,'N','N',sysdate,'visa');
commit;
exception
	when others then
	out_ret:='101';
	out_errstr:='此信息已定制过';
rollback;
end;
/
