-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_get_data_from_hx('au1389893199',:text);
print resp;
print text;
