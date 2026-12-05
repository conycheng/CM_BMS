-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('880005026    212000779            PG   9902989456                       10PA0000001293                                    19981016            907360                 6                                                                                                                                               ',:text);
print text;
