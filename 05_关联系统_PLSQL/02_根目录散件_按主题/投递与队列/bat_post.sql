-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_bat_post

is 
  ls_stnid   varchar2(7);
  ls_pageno  varchar2(9);
  ln_code  number;
  ls_text  varchar2(100);
  i   number :=1;
 
  cursor c_stnid is
  select stn_id ,page_no from bat_temp;
begin
   Open c_stnid;
   Loop
   Fetch c_stnid into ls_stnid,ls_pageno;
   EXIT WHEN c_stnid%NOTFOUND;
   begin
      sp_post_write_silent(ls_stnid,ls_pageno,'BMS',ln_code,ls_text);
      delete from bat_temp where stn_id=ls_stnid and page_no = ls_pageno;
      commit;
   EXCEPTION WHEN OTHERS THEN
      i := i+1;
      
   end;
   End loop;
   Close c_stnid;
EXCEPTION WHEN OTHERS THEN
   i := -1;
end;
/