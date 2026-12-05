-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
insert into temp_upgrade_notice
select cust_id,stn_id,page_no from pag_ser_det
where stn_id = '5510' and page_no =8998 
/
