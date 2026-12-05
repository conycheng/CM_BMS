-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('1200050302   231768202            PG   9901919936                       10PA0000330925                                    19991115            754427                 02                                      Õı¡Î~635840089010562600~1656.70~0.00~0.00~1656.70~0.00~                                                 ',:text);
print text;
