-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_bms_vms_roam_login('R9902    989896',:text);
print text;
