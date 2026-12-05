-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable inbuf varchar2(500);
variable outbuf varchar2(500);
exec sp_paging_sub_fee('1234',:outbuf);
print outbuf;
