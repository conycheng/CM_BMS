-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable resp varchar2(50);
variable text varchar2(200);
exec sp_smsc_card_open('1901000068','61590241','13903021670','1',:resp,:text);
print resp;
print text;

