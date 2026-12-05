-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_get_chat_id_self
(
 in_gsm_no   in	 varchar2,--客户终端号码
 in_dst_no   in	 varchar2,--客户接入号码
 in_act_code in  varchar2,--客户输入操作码
 in_access_no in varchar2,--初始接入聊天室号码
 in_chat_flag in varchar2,--聊天室标志编号(1,3系统,2,4自建)
 in_chat_catalog in varchar2,--聊天室分类编号
 out_chat_id out varchar2
)
is

--自建聊天室编号规则为：总长度为6位
--第1位固定为'9'
--第2位为聊天室标志编号(2,4-自建聊天室)
--第3,4,5位为聊天室编号
--第5位为聊天室主题下的各个聊天室编号
--如'920011'


  ls_temp varchar2(200);
  ls_temp_str varchar2(200);

  ln_temp_page number;
  ln_temp number;

  ls_chat_flag varchar2(1);
  ls_chat_cata varchar2(3);
  ln_chat_length number ;
  ls_chat_header_id varchar2(10);
  ln_chat_max number ;
  ls_chat_header varchar2(20);
  ls_chat_content varchar2(200);
  ls_chat_id varchar2(8);
  ls_gsm_no  varchar2(21);
  ls_out_act_code varchar2(140);
  ls_dst_no varchar2(21);
  ls_smscenterid varchar2(21);
  ls_out_content varchar2(140);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);
  ls_feeno varchar2(21);
  
  cursor c_chat(v1 varchar2) is
  select a.chat_id,b.chat_header from mlogic_chat_self a,mlogic_chat_id b
    where a.chat_id = b.chat_id  and a.chat_catalog = v1 order by a.chat_id;

  m_chat c_chat%rowtype;

  cursor c_search(v1 varchar2,v2 number) is
    select * from mlogic_chat_self_temp where gsm_no = v1 and chat_page = v2
    order by chat_letter;

  m_search c_search%rowtype;


procedure to_letter
(in_num in number,
 out_letter out varchar2)
is
begin
  if in_num = 1 then
    out_letter := 'A';
    return;
  end if;
  if in_num = 2 then
    out_letter := 'B';
    return;
  end if;
  if in_num = 3 then
    out_letter := 'C';
    return;
  end if;
  if in_num = 4 then
    out_letter := 'D';
    return;
  end if;
  if in_num = 5 then
    out_letter := 'E';
    return;
  end if;
  out_letter := 'Z';
end;

begin
  out_chat_id := 'OK';

  ls_gsm_no   := ltrim(rtrim(in_gsm_no));

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_dst_no   :=ltrim(rtrim(in_dst_no));

  ls_smscenterid := in_access_no;
  
  ls_fee_type := '02';
  ln_fee_code := 10;
  ls_servicetype := 'ZXDX';
  ls_fee_user_type := '3';
  ls_feeno := ls_gsm_no;

  if ls_out_act_code = 'R' then
    delete from mlogic_chat_self_temp where gsm_no = ls_gsm_no;
    commit;
    ln_temp_page := 1;
    ln_temp := 1;
    open c_chat(in_chat_catalog);
      loop
        fetch c_chat into m_chat;
        exit when c_chat%notfound;
        to_letter(ln_temp,ls_temp);
        insert into mlogic_chat_self_temp values(ls_gsm_no,m_chat.chat_id,
          m_chat.chat_header,ln_temp_page,ls_temp);
        ln_temp := ln_temp + 1;
        if ln_temp > 5 then
          ln_temp_page := ln_temp_page + 1;
          ln_temp := 1;
        end if;
      end loop;
      commit;
    close c_chat;
  end if;

  if ls_out_act_code in ('R','N') then
     if ls_out_act_code = 'R' then
       ln_temp_page := 1;
     elsif ls_out_act_code = 'N' then
       select page into ln_temp_page from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
     end if;
     ls_temp_str := '';

     open c_search(ls_gsm_no,ln_temp_page);
     loop
       fetch c_search into m_search;
       exit when c_search%notfound;
       ls_temp := m_search.chat_letter||' '||m_search.chat_header||';';
       ls_temp_str := ls_temp_str ||ls_temp;
     end loop;
     close c_search;

     update mlogic_log_v_nomen set page = ln_temp_page where gsm_no = ls_gsm_no;

     ls_out_content := '欢迎进入自建聊天室,直接回复字母选项进入:'||ls_temp_str||'N更多;J进入我的聊天室';

     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
     commit;
     return;
   end if;

   if ls_out_act_code in ('A','B','C','D','E') then
     select page into ln_temp_page from mlogic_log_v_nomen where gsm_no = ls_gsm_no;
     select chat_id,chat_header into ls_chat_id,ls_chat_header from mlogic_chat_self_temp
       where gsm_no = ls_gsm_no and chat_page = ln_temp_page and chat_letter = ls_out_act_code;
       ls_chat_flag := in_chat_flag;
       ls_chat_cata := substr(ls_chat_id,3,3);
       ln_chat_length := 1;
       ls_chat_header_id := '00';--无用
       ln_chat_max := 20;
       ls_chat_content := '00';
       sp_get_chat_id(ls_chat_flag,ls_chat_cata,ln_chat_length,ls_chat_header_id,ln_chat_max,ls_chat_header,ls_chat_content,out_chat_id);
     return;
   end if;

   if ls_out_act_code = 'J' then
     begin
       select chat_id into out_chat_id from mlogic_chat_self
         where gsm_no = ls_gsm_no and chat_catalog = in_chat_catalog;
       return;
     exception
       when no_data_found then
         ls_out_content := '你的聊天室还没有建立,先给聊天室取一个有个性的名字吧,直接回复A*聊天室名称即可(名称限5字内)';

         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
         commit;
         return;
     end;
   end if;

   if ls_out_act_code like 'A*%' then
       ls_chat_header := ltrim(rtrim(substrb(ls_out_act_code,3,10)));
       select count(a.chat_id) into ln_temp from mlogic_chat_self a,mlogic_chat_id b
         where a.chat_id = b.chat_id and a.chat_catalog = in_chat_catalog
         and b.chat_header = ls_chat_header;
       if ln_temp > 0 then
         ls_out_content := '世界真小,你的这个名字已经有人在用了.换个名字吧.直接回复A*聊天室名称即可(名称限5字内)';

         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
           Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
           0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
         commit;
         return;
       end if ;

       select to_number(nvl(max(substr(chat_id,3,3)),'000'))+ 1 into ln_temp
         from mlogic_chat_self;
       ls_temp := lpad(to_char(ln_temp),3,'0');
       ls_chat_flag := in_chat_flag;
       ls_chat_cata := ls_temp;
       ln_chat_length := 1;
       ls_chat_header_id := '00';--无用
       ln_chat_max := 20;
       ls_chat_content := '00';

       sp_get_chat_id(ls_chat_flag,ls_chat_cata,ln_chat_length,ls_chat_header_id,ln_chat_max,ls_chat_header,ls_chat_content,out_chat_id);
       insert into mlogic_chat_self values(out_chat_id,ls_gsm_no,in_chat_catalog,'',0);
/*       delete from mlogic_chat_id where chat_id = out_chat_id;
       insert into mlogic_chat_id values(out_chat_id,ls_chat_header,'00');*/
       ls_out_content := ls_chat_header||'聊天室挂牌了!';

       ls_dst_no := in_access_no ||out_chat_id;
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
       commit;
       return;
   end if;

--如果用户的回答不明确则重发主菜单
   ls_out_act_code := 'R';
   sp_get_chat_id_self(in_gsm_no,in_dst_no,ls_out_act_code,in_access_no,in_chat_flag,
     in_chat_catalog,ls_chat_id);

/*   out_chat_id :='ERROR';
   ls_out_content := '输入错误';
   ls_fee_type := '01';ls_fee_code := '00';
   Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
     data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
     Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
     0,'PSW',2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
   commit;
   return;*/

  exception
    when others then
    rollback;
    out_chat_id :='ERROR';
    return;
  end;
/