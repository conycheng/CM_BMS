-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
alter table bms_vms_call modify gsm_no varchar2(15) ;
alter table gmcc_tran modify gsm_no varchar2(15) ;
alter table gsm modify gsm_no number(15,0) ;
alter table gsm_agent_cust modify gsm_no varchar2(15) ;
alter table gsm_base_fee modify gsm_no varchar2(15) ;
alter table gsm_chk_book modify gsm_no varchar2(15) ;
alter table gsm_cust modify gsm_no varchar2(15) ;
alter table gsm_free_fee modify gsm_no varchar2(15) ;
alter table gsm_late_fee_report modify gsm_no varchar2(15) ;
alter table gsm_late_fee_report_9802 modify gsm_no varchar2(15) ;
alter table gsm_late_fee_report_9812 modify gsm_no varchar2(15) ;
alter table gsm_late_fee_report_9901 modify gsm_no varchar2(15) ;
alter table gsm_limit modify gsm_no varchar2(15) ;
alter table gsm_num modify gsm_no varchar2(15) ;
alter table gsm_num_del modify gsm_no varchar2(15) ;
alter table gsm_num_sim modify gsm_no varchar2(15) ;
alter table gsm_old_cust modify gsm_no varchar2(15) ;
alter table gsm_scan_data modify gsm_no varchar2(15) ;
alter table gsm_vip_temp1 modify gsm_no varchar2(15) ;
alter table gsm_vip_temp2 modify gsm_no varchar2(15) ;
alter table gz_gsm_agent_num modify gsm_no varchar2(15) ;
alter table shortnews_log modify gsm_no varchar2(15) ;
alter table simu_to_gsm_cust modify gsm_no varchar2(15) ;
alter table sms_cust modify gsm_no varchar2(15) ;
alter table sms_log modify gsm_no varchar2(15) ;
alter table sub_cust_stopfee modify gsm_no varchar2(15) ;
alter table temp_gsm_print modify gsm_no varchar2(15) ;
alter table temp_larfee modify gsm_no varchar2(15) ;
alter table tmp_gsm_cust modify gsm_no varchar2(15) ;
alter table tmp_ricssom modify new_gsm_no varchar2(15) ;
alter table tmp_ricssom modify old_gsm_no varchar2(15) ;
alter table vms_log modify gsm_no varchar2(15) ;
alter table gmcc_data modify call_no varchar2(15) ;
alter table gmcc_high_comm_fee modify call_no varchar2(15) ;
alter table gmcc_post_log modify call_no varchar2(15) ;



