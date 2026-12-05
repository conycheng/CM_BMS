-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
drop table commission cascade constraints;
create table commission(
model_fee varchar2(15) not null,
flag      varchar2(1)  not null,
percent   number(9,2)  not null,
min_qty   number(12,2) not null,
max_qty   number(12,2) not null,
memo      varchar2(100)
)tablespace paging;

alter table commission
add (constraint commission_uk
unique (model_fee,flag,min_qty) using index tablespace indexes);


drop table brokerage_acc_report_temp cascade constraints;
create table brokerage_acc_report_temp(
acc_pay_id varchar2(15) not null,
code       varchar2(15) not null,
code_type  varchar2(1)  not null,
qty        number(7)    not null,
fee        number(12,2)  not null,
opr        varchar2(8)  not null,
tran_site  varchar2(4)  not null)
tablespace paging;

--alter table brokerage_acc_report_temp
--add (constraint brokerage_acc_report_temp_uk
--unique (acc_pay_id,code) using index tablespace indexes);

drop table acc_report_temp;
create table acc_report_temp(
model_code varchar2(15) not null,
model_type varchar2(1)  not null,
tran_site  varchar2(4)  not null,
total      number(7)    not null)
tablespace paging;

drop table acc_report_sales_temp;
create table acc_report_sales_temp(
model_code varchar2(15) not null,
model_type varchar2(1)  not null,
tran_site  varchar2(4)  not null,
sin_price number(9,2)   not null,
total number(7)         not null)
tablespace paging;


drop table amount_graphics_report_temp cascade constraints;
create table amount_graphics_report_temp(
tran_date        date         not null,
acc_pay_id       varchar2(15) not null,
amount           number(12,2) not null,
opr              varchar2(8)  not null,
tran_site        varchar2(4)  not null
)tablespace paging;

alter table amount_graphics_report_temp
add (constraint amount_graphics_report_temp_uk
unique (acc_pay_id,opr,tran_site) using index tablespace indexes);

drop table acc_graphics_report_temp cascade constraints;
create table acc_graphics_report_temp(
tran_date  date         not null,
acc_pay_id varchar2(15) not null,
code       varchar2(15) not null,
code_type  varchar2(1)  not null,
qty        number(7)    not null,
fee        number(9,2)  not null,
opr        varchar2(8)  not null,
tran_site  varchar2(4)  not null)
tablespace paging;

--alter table acc_graphics_report_temp
--add (constraint acc_graphics_report_temp_uk
--unique (acc_pay_id,code,code_type) using index tablespace indexes);

drop table acc_graphics_report_final cascade constraints;
create table acc_graphics_report_final(
tran_date  date         not null,
amount     number(12,2) not null,
opr        varchar2(8)  not null,
tran_site  varchar2(4)  not null)
tablespace paging;

alter table acc_graphics_report_final
add (constraint acc_graphics_report_final_uk
unique (tran_date,opr,tran_site) using index tablespace indexes);

--代收省移动话费
--drop table gsm_agent_receipt cascade constraints;
create table gsm_agent_receipt(
receipt_id varchar2(10) not null,
gsm_no    varchar2(15) not null,
amount    number(12,2) not null,
inv_no    varchar2(12),
tran_date date,
tran_site varchar2(4),
opr       varchar2(8)
)tablespace gsm
STORAGE (INITIAL 10M NEXT 10M
         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0);

create index gsm_agent_receipt_gsmno
on gsm_agent_receipt (gsm_no)
tablespace indexes
STORAGE (INITIAL 1M  NEXT 1M
         MINEXTENTS 1   MAXEXTENTS 121 PCTINCREASE 0);
         
alter table gsm_agent_receipt
add (constraint gsm_agent_receipt_uk
     unique (receipt_id) using index tablespace indexes);
         
create index gsm_agent_receipt_inv
on gsm_agent_receipt (inv_no)
tablespace indexes
STORAGE (INITIAL 1M  NEXT 1M
         MINEXTENTS 1   MAXEXTENTS 121 PCTINCREASE 0); 
         
--DROP SEQUENCE gsm_agent_receipt_seq;
CREATE SEQUENCE gsm_agent_receipt_seq
		START WITH 1000000000
		INCREMENT BY 1
		MAXVALUE 9999999999
		NOCYCLE
		CACHE 5;                 
		
drop table commission_date;
create table commission_date
(commission_date date not null,
code varchar2(15) not null,
code_type varchar2(1) not null,
qty   number(5),
amount number(9,2),
percent number(9,5) not null,
commission_amount number(7,2) not null,
tran_site  varchar2(3) not null
)tablespace paging;		

create table report_date (
report_date  date not null,
code         varchar2(15) not null,
code_type    varchar2(1)  not null,
qty          number(7),
amount       number(9,2),
sale_way     varchar2(2),
tran_site    varchar2(3)  not null
)tablespace paging;

create table report_date_company (
report_date  date not null,
code         varchar2(15) not null,
code_type    varchar2(1)  not null,
qty          number(7),
amount       number(9,2),
sale_way     varchar2(2),
company      varchar2(2)  not null
)tablespace paging;
