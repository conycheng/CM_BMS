-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable respcode number;
variable resptext varchar2(600);
exec sp_bc_post_page_capcode('28063','0122916','B','888','C','BMS',:respcode,:resptext);
print respcode;
print resptext;
