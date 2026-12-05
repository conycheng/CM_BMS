-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_get_chat_id
(
 in_chat_flag in varchar2,--聊天室标志编号
 in_chat_catalog in varchar2,--聊天室分类编号
 in_chat_length in number,--聊天室编号长度(暂时固定为1）
 in_chat_header_id in varchar2,--聊天室主题编号
 in_chat_max in number,--一个聊天室最多人数
 in_chat_header in varchar2,--聊天室主题
 in_chat_content in varchar2,--聊天室主题内容,'00'代表NULL
 out_chat_id out varchar2)
is

--聊天室编号规则为：总长度为6位
--第1位固定为'9'
--第2位为聊天室标志编号(1,3-系统聊天室,2,4-自建聊天室)
--第3,4位为聊天室分类编号,第5位为聊天室主题编号(系统聊天室时)
--第3,4,5位为聊天室编号(自建聊天室时,由chat_catalog传入)
--第6位为聊天室主题下的各个聊天室编号
--如'910111'

  t_chat_id_temp varchar2(8);
  t_num number(2);
  t_chat_num number;


  t_chat_maxnum number := 1;
  t_chat_temp number := 1;

  begin
  --计算位数所对应的最大聊天室数量，如2位最多代表99个聊天室
    loop
      if t_chat_temp > in_chat_length then
        exit;
      end if;
      t_chat_maxnum := t_chat_maxnum * 10;
      t_chat_temp := t_chat_temp + 1;
    end loop;
    t_chat_maxnum := t_chat_maxnum - 1;

  --计算应进入哪个聊天室。若超过聊天室的最大容量，则进入下一个聊天室
    t_num := 1;
    loop
      if in_chat_flag in ('1','3') then
        t_chat_id_temp := '9'||in_chat_flag||in_chat_catalog||in_chat_header_id||lpad(to_char(t_num),in_chat_length ,'0');
      else
        t_chat_id_temp := '9'||in_chat_flag||in_chat_catalog||lpad(to_char(t_num),in_chat_length ,'0');
      end if;
      select count(*) into t_chat_num from mlogic_chat_temp where chat_id = t_chat_id_temp;
      if t_chat_num < in_chat_max then
        out_chat_id := t_chat_id_temp;
        begin
          delete from mlogic_chat_id where chat_id = out_chat_id;
          insert into mlogic_chat_id values(out_chat_id,in_chat_header,in_chat_content);
          commit;
        exception
          when others then
          null;
        end;
        return;
      else
        t_num := t_num + 1;
      end if;
      if t_num > t_chat_maxnum then
        out_chat_id := 'ERROR2';
        return;
      end if;
    end loop;
    return;
  exception
    when others then
    out_chat_id :='ERROR';
    return;
  end;
/