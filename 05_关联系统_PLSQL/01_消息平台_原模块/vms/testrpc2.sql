-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('1200050203   212000779            PG   958001234444        000000002400010PA0000001520                                    19981215            948993                 03                                                                                                                                              ',:text);
print text;
