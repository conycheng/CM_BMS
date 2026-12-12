-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable respcode number;
variable respcont varchar2(500);
variable content varchar2(600);
variable ret_cont varchar2(600);
variable ret_respcode number;
exec post_tran('C','L', '1393021670','NOWAIT','ºé°ïÖ÷³ÔÁËÂğ£¿ ', ' ',:respcont,:respcode);

print respcont;
print respcode;

