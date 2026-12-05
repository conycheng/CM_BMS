-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_transmit_data('SMSDU135096881481      1请问贵姓找机主                          您好            ',:text);
--exec sp_sms_transmit_data('SMSDU138022911661      1                                        您好            ',:text);
print text;
