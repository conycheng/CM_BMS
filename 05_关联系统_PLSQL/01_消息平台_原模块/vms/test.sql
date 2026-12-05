-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable resp number;
variable ln_1 number;
variable ln_2 number;
variable ln_3 number;
variable ln_4 number;
variable ln_5 number;
variable ln_6 number;
variable ln_7 number;
variable ls_1 varchar2(200);
variable ls_2 varchar2(200);
variable ls_3 varchar2(200);
variable ln_8 number;

variable text varchar2(500);
--exec sp_get_bms_password(:text);
--execute sp_paging_sub_fee_update_szcb('958001234007        R  3  18000',:text)
execute sp_paging_get_sub_fee('SZ1D11509275','R',3,:ln_1,:ln_2,:ln_3,:ln_4,:ln_5,:ln_6,:ln_7,:ls_1,:ls_2,:ls_3,:ln_8);
print resp;
print text;
print ln_1;
print ln_4;
print ln_8;
