-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable respcode varchar2(10);
variable resptext varchar2(500);
exec sp_get_stnpageno('96553-408668',:respcode, :resptext);
print respcode;
print resptext;
