-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('8800050301   249192337            PG   219999981000                     10PA0000174511                                    19990728            486895                 01                                      ³µ½¨~605840511200131895~173.50~0.00~0.00~173.50~0.00~                                                   ',:text);
print text;
