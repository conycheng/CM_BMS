-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set serveroutput on 
set verify OFF
variable code number;
variable text varchar2(500);
exec sp_post_page('A', '989896', '洪开成：祝春节快乐,万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('A', '229902', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('E', '408668', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('A', '248998', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('A', '229138', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '582828', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '889618', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '886689', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '25080', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '51888', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '13579', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '95888', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '99966', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '889866', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);

exec sp_post_page('C', '883138', '067 888', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('A', '886886', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '886856', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('H', '1230334', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '1234', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('9901', '083333', '067 888', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '8934', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '298765', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('C', '80886', '067 888', 'N', 'N', 'A', 'BMS', :code, :text);
exec sp_post_page('A', '968968', '洪开成：祝春节快乐，万事如意!', 'N', 'N', 'A', 'BMS', :code, :text);

print code;
print text;
exit;
