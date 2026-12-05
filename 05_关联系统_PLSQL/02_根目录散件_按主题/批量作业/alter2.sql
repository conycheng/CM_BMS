-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
alter table dms_cust modify cert_no varchar2(30) ;
alter table gsm modify cert_no varchar2(30) ;
alter table gsm_cust modify cert_no varchar2(30) ;
alter table gsm_cust modify grt_cert_no varchar2(30) ;
alter table gsm_late_fee_report modify cert_no varchar2(30) ;
alter table gsm_late_fee_report_9802 modify cert_no varchar2(30) ;
alter table gsm_late_fee_report_9812 modify cert_no varchar2(30) ;
alter table gsm_late_fee_report_9901 modify cert_no varchar2(30) ;
alter table gsm_old_cust modify cert_no varchar2(30) ;
alter table gsm_old_cust modify grt_cert_no varchar2(30) ;
alter table tmp_1 modify cert_no varchar2(30) ;
alter table tmp_gsm_cust modify cert_no varchar2(30) ;
alter table tmp_gsm_cust modify grt_cert_no varchar2(30) ;