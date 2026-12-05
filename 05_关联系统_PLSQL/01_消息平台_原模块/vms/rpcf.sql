-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_gsm_sub_fee('550005029                         TL01 1389893199          000000000000010ST0000000001012345678901234                     19981016      888888123456                                                                                                                                                                 ',:text);
print text;
