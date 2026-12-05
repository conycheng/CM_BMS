-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE TRIGGER trg_insert ON ip_phone_list 
FOR INSERT
AS
begin
if exists (select * from ip_phone_list ip inner join inserted i on i.start_time=ip.start_time and i.called_no=ip.called_no and datediff(s,i.start_time,i.end_time)<0)
  update ip set ip.end_time=dateadd(day,1,ip.end_time)  from ip_phone_list ip inner join inserted i on i.start_time=ip.start_time and i.called_no=ip.called_no
update ip set times=datediff(s,ip.start_time,ip.end_time)
from ip_phone_list ip inner join inserted i on i.start_time=ip.start_time and i.called_no=ip.called_no
if exists (select * from area_code_price a inner join inserted i on substring(i.called_no,1,len(a.c_code))=a.c_code) 
   update ip set balance=ceiling(ip.times/60)*(select top 1 ip_price from area_code_price a inner join inserted i on substring(i.called_no,1,len(a.c_code))=a.c_code order by len(a.c_code) desc)
   from ip_phone_list ip inner join inserted i on i.start_time=ip.start_time and i.called_no=ip.called_no
else
   update ip set balance=ceiling(ip.times/60)*0.3
   from ip_phone_list ip inner join inserted i on i.start_time=ip.start_time and i.called_no=ip.called_no
end

