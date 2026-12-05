-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_transmit_data('SMSAU1380229116617811  1您好!请问贵姓找机主?                    您好            ',:text);
print text;
