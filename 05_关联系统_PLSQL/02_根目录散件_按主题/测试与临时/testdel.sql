-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
accept stn prompt 'Enter stn+pageno:';
accept mon prompt 'Enter sub_month:';
accept as_type prompt 'Enter type:';
accept source prompt 'Enter source:';
variable resp number;
variable text varchar2(500);
exec sp_reply_bank_del(&stn,&mon,&as_type,&source,:resp,:text);
print resp;
print text;

