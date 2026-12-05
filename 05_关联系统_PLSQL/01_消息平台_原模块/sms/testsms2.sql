-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_sms_get_data_from_hx('qu00000000SZ0000000004561389887630                       C A                                                                                        19990517122916                    ',:text);
print resp;
print text;
