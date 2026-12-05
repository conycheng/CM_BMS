-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable code number;
variable text varchar2(500);
exec sp_post_page('E', '408668', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '16988', '洪开成：祝一路顺风,春节快乐,万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('9901', '083333', '067 888', 'N', 'N', 'A', 'BMS', :code, :text);
