-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_gsm_high_fee_stop(:resp,:text);
print resp;
print text;
exec sp_post_page('A','989896','H_Stop--'||:text,'N','N','B','BMS',:resp,:text);
exit;
