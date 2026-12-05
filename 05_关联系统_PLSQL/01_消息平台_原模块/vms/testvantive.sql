-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_vantive_trans_data;
print resp;
print text;
