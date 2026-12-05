-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_transmit_data('SMSAU1350967098117910  1ÄúºÃ!ÇëÎÊ¹óĞÕÕÒ¡­Ğ¡½ã?(ÑîÄ¾Áé)          ÄúºÃ            ',:text);
print text;
