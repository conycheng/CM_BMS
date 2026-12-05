-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable respcode number;
variable resptext varchar2(500);
rem accept stn_id char prompt 'Please input stn_id: '
rem accept page_no char prompt 'Please input page_no: '
rem accept content char prompt 'Please input paging content: '
rem exec sp_post_page('&&stn_id', '&&page_no', '&&content', 'N', 'N', 'A', 'BMS', :respcode, :resptext);
exec sp_callmsg_pay('M', '','13903021670','99','Y', :resptext);
print respcode;
print resptext;
