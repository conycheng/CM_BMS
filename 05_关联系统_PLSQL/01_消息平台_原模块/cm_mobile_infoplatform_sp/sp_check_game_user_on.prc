-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_check_game_user_on --用于查找用户上行量，把这段时间有使用的用户名单保存在m_abandoned_gsm_no
(
  in_start_date  in  varchar2,
  in_end_date    in  varchar2
)
is
cursor c_gsm_no(start_date date,end_date date)  is
     select distinct gsm_no from m_mot_log
     where tran_date >= start_date and tran_date < end_date+1;
c_gsm_no_det    c_gsm_no%ROWTYPE;
ls_gsm_no       varchar2(15);
ls_start_date   date;
ls_end_date     date;

begin
   set transaction use rollback segment r_large;
  ls_start_date :=to_date(in_start_date,'yyyymmdd');
  ls_end_date   :=to_date(in_end_date,'yyyymmdd');

  open c_gsm_no(ls_start_date,ls_end_date);
  dbms_output.put_line('begin');
  loop
  fetch c_gsm_no into c_gsm_no_det;
    exit when c_gsm_no%NOTFOUND;
    begin
         ls_gsm_no := c_gsm_no_det.gsm_no;
         insert into m_abandoned_gsm_no values(ls_gsm_no);
    end;
  end loop;
  close c_gsm_no;
dbms_output.put_line('finish');
  commit;
  return;
exception when others then
 rollback;
 dbms_output.put_line('something wrong again');
 return;
end sp_check_game_user_on;
/
