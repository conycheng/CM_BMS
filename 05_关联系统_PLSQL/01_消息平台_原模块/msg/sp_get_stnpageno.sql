-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_get_stnpageno
(as_str     IN varchar2,
 as_stnid   out varchar2,
 as_pageno  out varchar2
 ) is
     ls_stnid  varchar2(5);
     ls_telno  varchar2(10);
     ls_string  varchar2(30);
 begin
     ls_string :=LTRIM(RTRIM(as_str));
     SELECT STN_ID, TEL_NO Into ls_stnid,ls_telno FROM STN
		 WHERE INSTR(ls_string, LTRIM(RTRIM(TEL_NO))) = 1;
     as_stnid :=ls_stnid;
     as_pageno :=substr(ls_string,instr(ls_string,'-')+1);		 
 end;
/
