-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table pager_report tablespace paging as (select * from pay where pay_tran_id is null);

alter table pager_report add (constraint pager_report_pk primary key
(pay_tran_id));

create table gsm_report tablespace paging as (select * from receipt where receipt_no is null);

alter table gsm_report add (constraint gsm_report_pk primary key
(receipt_no));

create table acc_report tablespace paging as (select * from acc_pay where acc_pay_id is null);

alter table acc_report add (constraint acc_report_pk primary key
(acc_pay_id));

create table report_date tablespace paging as (select * from report_date@gz_link where report_date is null);

CREATE INDEX report_date_idx1 ON report_date(report_date) TABLESPACE indexes ;

CREATE INDEX report_date_idx2 ON report_date(tran_site) TABLESPACE indexes ;

create table report_date_company tablespace paging as (select * from report_date_company@gz_link where report_date is null);

CREATE INDEX report_date_company_idx1 ON report_date_company(report_date) TABLESPACE indexes ;

CREATE INDEX report_date_company_idx2 ON 
report_date_company(company) TABLESPACE indexes ;

create table report_data_dict as (select * from report_data_dict@gz_link);

alter table report_data_dict add (constraint report_data_dict_uk
unique (model_fee,flag));

create table report_acc_product as (select * from report_acc_product@gz_link);

alter table report_acc_product add (constraint report_acc_product_pk primary key(prod_id));

create table zyd as (select * from zyd@gz_link where tran_site is null);

alter table zyd add (constraint zyd_pk primary key(tran_site));

create table dxd as (select * from dxd@gz_link where tran_site is null);

alter table dxd add (constraint dxd_pk primary key(tran_site));
