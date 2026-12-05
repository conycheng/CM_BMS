-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_gsm_late_fee(:resp,:text);
print resp;
print text;
exec sp_post_page('A','989896','Late_fee--'||:text,'N','N','B','BMS',:resp,:text);
exit;
