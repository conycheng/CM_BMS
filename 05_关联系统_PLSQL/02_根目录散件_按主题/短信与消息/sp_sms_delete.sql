-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_sms_delete
(
 as_gsm_no in  varchar2,
 as_com_id in  varchar2,
 as_open_date in sms_cust.open_date%type,
 as_code   out number,
 as_text   out varchar2
)
is
ld_open_date  date;
ld_sysdate    date;
ld_startdate_1  date;
ld_startdate_2  date;
ln_days       number;
ln_count      number;
ld_feemonth       date;
begin
 --if length(as_gsm_no) <> 11 then
 -- as_code := -3 ;
 -- as_text := 'Gsm no error';
 -- return;
 --end if;
 select (ADD_MONTHS(TRUNC(SYSDATE,'MON'),-1) + 10),
  trunc(sysdate,'MON')+10 ,
  trunc(sysdate,'MON') + 20 ,
  sysdate
 into  ld_startdate_1,
  ld_startdate_2,
  ld_feemonth,
  ld_sysdate
 from dual;
 if  ld_sysdate < ld_feemonth then
  if as_open_date < ld_startdate_1 then
   ld_open_date := ld_startdate_1;
  else
   ld_open_date := as_open_date;
  end if;
 else
         if as_open_date < ld_startdate_2 then
         ld_open_date := ld_startdate_2;
        else
        ld_open_date := as_open_date;
        end if;
 end if;
 select trunc(ld_sysdate,'DD') - trunc(ld_open_date,'DD') + 1
 into   ln_days
 from   dual;
 dbms_output.put_line('all:'||to_char(ld_open_date,'YYYYMMDD')||' ' || to_char(ln_days)||' '||as_com_id||' '||as_gsm_no);
 select count(*)
 into   ln_count
 from sms_cust_cancel
 where gsm_no = as_gsm_no;
 if ln_count > 0 then
  begin
  update sms_cust_cancel
  set start_date = ld_open_date,
      end_date = sysdate,
      sms_days = sms_days + ln_days,
      com_id = as_com_id
  where gsm_no = as_gsm_no;
  exception
   when others then
    as_code := -2;
    as_text := 'Update Failure';
    return;
  end;
 elsif ln_count = 0 then
  begin
   insert into sms_cust_cancel(gsm_no,start_date,end_date,sms_days,com_id)
            values (as_gsm_no,ld_open_date,sysdate,ln_days,as_com_id);
  exception
   when others then
    as_code := -1;
    as_text := 'Insert Failure';
    return;
         end;
    end if;
 as_code := 0;
 as_text := 'OK';
 commit;
--exception
 --when others then
  --as_code := -9;
  --as_text := 'Others Failure';
  --return;
end;
