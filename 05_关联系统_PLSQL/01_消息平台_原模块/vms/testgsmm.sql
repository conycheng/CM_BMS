-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('880005029                         TL01 9902989456          000000000000010ST0000000001012345678901234                     19981016      888888123456                                                                                                                                                                 ',:text);
print text;
