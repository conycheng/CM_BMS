-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_check_msgfee
( as_termflag     in   varchar2,
  as_stnid        in   varchar2,
  as_userno       in   varchar2,
  as_respcode     out  varchar2
  )
  is 
     ls_debittype  varchar2(1);
     ld_duedate    date;
     ln_amount     number;
     ls_stnid      varchar2(9);

     
  begin

     begin
     
     if as_termflag='P' then
        select stn_id into ls_stnid from stn where tel_no=as_stnid;
        Select debit_type,amount,due_date  Into ls_debittype,ln_amount
           ,ld_duedate 
        From m_cust Where stn_id=ls_stnid and user_no
        =as_userno;
     elsif as_termflag='M' then
        Select debit_type,due_date,amount  Into ls_debittype,ld_duedate ,ln_amount
        From m_cust Where  user_no=as_userno;
     else
        as_respcode := '-9';  --其他错误
        return;
     end if;
     
     exception WHEN NO_DATA_FOUND THEN
        as_respcode := '-1';  --用户不存在
        return;
     end;

     if ls_debittype='I'  then
        as_respcode := to_char(ln_amount);
        return;
     end if;
     if ls_debittype='D' and (ld_duedate - sysdate)<=0 then
        as_respcode := '-2'; --你的服务期已过
        return;
     else
        as_respcode :='0'; --服务期有效
        return;
     end if;

  EXCEPTION WHEN OTHERS THEN
     as_respcode := '-9';
  end;
/