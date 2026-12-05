-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

CREATE TABLE sms_transmit (
	gsm_no 		varchar2(11) not null,
	tran_type 	varchar2(2)  not null,
	content 	varchar2(200),
	tran_date 	date,
	flag 		varchar2(1)
 )TABLESPACE sms
STORAGE (INITIAL 50M NEXT 10M  MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0);

CREATE TABLE sms_transmit_log (
	gsm_no 		varchar2(11) not null,
	tran_type 	varchar2(2)  not null,
	content 	varchar2(200),
	tran_date 	date,
	flag 		varchar2(1)
 )TABLESPACE sms
STORAGE (INITIAL 50M NEXT 10M  MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0);


