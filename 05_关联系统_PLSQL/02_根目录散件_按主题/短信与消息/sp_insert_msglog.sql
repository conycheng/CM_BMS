-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 *  sp_insert_msglog 该过程隔15分钟
 *  将119.237的m_msglog中的数据移到
 *  119.227的m_msglog中备份。
 *  create by Sam 2002.04.12
 *  modify by
 ************************************************ */

create or replace procedure sp_insert_msglog is

  v_callid      varchar2(10);

  -- the error code
  n_sqlcode      number(10);
  v_errtext      varchar2(200);

begin

  select max(maxid) into v_callid from maxcall@msgdb;

  insert into m_msglog
    select * from m_msglog@msgdb
    where call_id > v_callid
    and rownum <= 10000;

  select max(to_number(call_id)) into v_callid from m_msglog;
  update maxcall@msgdb set maxid = v_callid;
  commit;
  return;

  exception when others then
    n_sqlcode := sqlcode;
    v_errtext := sqlerrm;
    rollback;
    insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
    values
    ('sp_insert_msglog',n_sqlcode,v_errtext,sysdate);
    commit;
    return;
end sp_insert_msglog;
/