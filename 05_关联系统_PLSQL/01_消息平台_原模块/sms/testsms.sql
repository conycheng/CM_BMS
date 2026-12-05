-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec post_sms_cust_add(:resp,:text);
print resp;
print text;
