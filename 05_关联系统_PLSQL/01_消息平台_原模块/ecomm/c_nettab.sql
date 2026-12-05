-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************************************
*
*		create for e_commerce by Robert 199.09.24
*
****************************************************************/

DROP SEQUENCE cmb_e_commerce_seq;
CREATE SEQUENCE cmb_e_commerce_seq
	START WITH 1
    	INCREMENT BY 1
		MAXVALUE  999999
		CYCLE
		CACHE 5;

DROP TABLE e_commerce_pager_ident;
CREATE TABLE e_commerce_pager_ident (
	e_commerce_id		VARCHAR2(6)			NOT NULL,
	cust_id				VARCHAR2(15)		NOT NULL,
	tran_type			VARCHAR2(3),
	sub_month			NUMBER,
	model_code			VARCHAR2(12),
	net_plan				VARCHAR2(3),
	stn_id				VARCHAR2(6),
	page_no				NUMBER,
	amount				NUMBER,
	tran_date			DATE,
	flag					VARCHAR2(1),
	remote_ip			VARCHAR2(25),
	memo					VARCHAR2(40)
) TABLESPACE PAGING;

DROP TABLE e_commerce_gsm_ident;
CREATE TABLE e_commerce_gsm_ident (
	e_commerce_id		VARCHAR2(6)			NOT NULL,
	cust_id				VARCHAR2(15)		NOT NULL,
	tran_type			VARCHAR2(3),
	amount				NUMBER,
	tran_date			DATE,
	flag					VARCHAR2(1),
	remote_ip			VARCHAR2(25),
	memo					VARCHAR2(40)
) TABLESPACE PAGING;