-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
rem ps -ef|grep LOCAL, and kill -9 all processes those may use post tables.
alter procedure post_tran compile;
alter procedure sp_post_page compile;
alter procedure sp_build_async_data compile;
alter procedure sp_post_modify compile;
alter procedure sp_post_delete_compile;
alter procedure sp_post_write compile;
alter procedure send_all_call compile;
alter procedure reco_pager compile;
alter procedure stop_pager compile;
alter procedure service_stop compile;
alter procedure release_page_no compile;
/
  
