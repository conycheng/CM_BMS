-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_cmnet_update_gsmfee('000031','485.2','19990928','CMB',:resp,:text);
print resp;
print text;
