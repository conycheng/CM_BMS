-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *********************************************
 * sp_msg_filter 用于中间件取信息平台数据后过滤
 * 关键字，关键字存于m_filter中
 * create by kevin 02/10/23
 * modify by
 ********************************************* */

 Create Or Replace Procedure sp_msg_filter
 (v_content    IN     varchar2,
  v_respcode   OUT    varchar2)
  Is
    Cursor c_word is
       Select content from m_filter;
    ln_pos         number;
    ls_content     varchar2(50);

    -- the error code
  	n_sqlcode      number(10);
  	v_errtext	     varchar2(200);
  Begin
    ln_pos :=0;
    open c_word;
    loop
       Fetch c_word into ls_content;
       EXIT WHEN c_word%NOTFOUND;

       ln_pos :=instr(v_content,ls_content);
       if ln_pos >0 then
          v_respcode :=to_char(ln_pos) ;
          close c_word;
          return;
       else
          ln_pos :=0;
          v_respcode :='0';
       end if;
    end loop;
    close c_word;
  Exception when others then
    v_respcode :='2';
    n_sqlcode := sqlcode;
  	v_errtext := sqlerrm;
  	insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  	values
    ('sp_msg_filter',n_sqlcode,v_errtext,sysdate);
  	commit;
    return;
  End;
/
