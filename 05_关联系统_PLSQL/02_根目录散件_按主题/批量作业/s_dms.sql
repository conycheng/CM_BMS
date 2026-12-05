-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/******************************************************
*
*	数据业务管理系统Table  Descript
*	CREATE BY:	Robert	1998.08.05
*	MODIFY BY:	Kevin    1998.08.07
*
*******************************************************/
/*			客户资料			*/
DROP TABLE dms_cust CASCADE CONSTRAINTS;
CREATE TABLE dms_cust
(	cust_id			VARCHAR2(12)		NOT NULL,	//客户编号   PK(用SZ + sequence)
	user_name		VARCHAR2(60)		NOT NULL,	//用户名称
	user_ename		VARCHAR2(60)		NOT NULL,	//用户英文名
	user_account		VARCHAR2(16),				//用户帐号
	password		VARCHAR2(10)		NOT NULL,	//密码
	status			VARCHAR2(1)		NOT NULL,	//状态：A正常 S申停 L欠停 D删除 B黑户
	cust_type		VARCHAR2(1)		NOT NULL,	//单位(1)，个人(2)
	service_type		VARCHAR2(1)		NOT NULL,	//A类、B类
	debit_type		VARCHAR2(1)		NOT NULL,	//D包月客户 I计时段客户
	cert_no			VARCHAR2(18),				//身份证号
	cert_add		VARCHAR2(60),				//身份证地址
	tel_no			VARCHAR2(20),				//电话
	fax_no			VARCHAR2(15),				//传真
	career			VARCHAR2(10),				//职业(data_dict type='INTERNETJ')
   unit_class     VARCHAR2(3) ,           //单位性质 (data_dict type='INTERNETU')         
	contact			VARCHAR2(60),				//联系人
	address			VARCHAR2(60),	        		//联系地址
	zipcode			VARCHAR2(6),				//邮编
	bank			VARCHAR2(3),				//开户银行
	bank_add		VARCHAR2(30),				//开户银行地址
	bank_account		VARCHAR2(25),				//银行帐号
	bank_name		VARCHAR2(30),	        		//开户名称
	dial_type		VARCHAR2(1),				//接入方式 D-拨号 P-专线
	net_machine		VARCHAR2(20),				//入网机器
	buy_modem		VARCHAR2(1),				//购买modem M-购买 B-自备
	buy_software		VARCHAR2(1),				//购买联网软件 Y-需要 N-不需要
	online_help		VARCHAR2(1),				//上门安装 Y-需要 N-不需要
	modern_type		VARCHAR2(15),				//调制解调器型号
	modern_site		VARCHAR2(1),				//调制解调器位置 I-插卡 O-外置
	hight_speed		NUMBER(10,2),				//MODEM最高速率
	is_flag			VARCHAR2(1),				//标志 C-成功 W-待传
	due_date		DATE	,				//月费有效期
	ext_day			NUMBER(3),				//停止服务宽限天数
	stop_date		DATE,					//停止服务日期
	cust_balance		NUMBER(10,2),				//
	tran_site		VARCHAR2(3),
	opr			VARCHAR2(8),
	open_date		DATE,					//开户时间
   join_date	   DATE,					//开通时间
	memo			VARCHAR2(60)           
);
ALTER TABLE DMS_CUST
        ADD (CONSTRAINT dms_cust_pk
                PRIMARY KEY (cust_id) USING INDEX TABLESPACE indexes
             /*         STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0)*/);

DROP TABLE DMS_TMP_ACCOUNT CASCADE CONSTRAINTS;
CREATE TABLE dms_tmp_account
(	cust_id		VARCHAR2(12)		NOT NULL,	//客户编号;
	account1		VARCHAR2(16),				//
	account2		VARCHAR2(16),				//
	account3		VARCHAR2(16)				
);

/*			客户交易资料			*/
DROP TABLE dms_tran CASCADE CONSTRAINTS;
CREATE TABLE dms_tran
(	dms_tran_id		VARCHAR2(10)		NOT NULL,		//交易序列号
	cust_id			VARCHAR2(12)		NOT NULL,		//客户编号;
	tran_type		VARCHAR2(2)		NOT NULL,		//交易类型
	flag			VARCHAR2(1)		NOT NULL,		//标志 Y有效 N无效 E未传输
	descript		VARCHAR2(30)		NOT NULL,		//描述
	tran_site		VARCHAR2(3)		NOT NULL,		//交易点
	opr			VARCHAR2(8)		NOT NULL,		//
	tran_date		DATE			NOT NULL,		//
	dms_debit_id		VARCHAR2(10),					//refer to dms_debit_note
	dms_receipt_id	VARCHAR2(10)						//refer to dms_receipt
);
ALTER TABLE DMS_TRAN
        ADD (CONSTRAINT dms_tran_pk
                PRIMARY KEY (dms_tran_id) USING INDEX TABLESPACE indexes);

DROP TABLE dms_tran_value CASCADE CONSTRAINTS;
CREATE TABLE dms_tran_value
(	dms_tran_id		VARCHAR2(10)		NOT NULL,		//FK, refer to dms_tran
	table_name		VARCHAR2(20)		NOT NULL,
	field_name		VARCHAR2(20)		NOT NULL,
	old_value		VARCHAR2(40),
	new_value		VARCHAR2(40)	
);
ALTER TABLE dms_tran_value
        ADD (CONSTRAINT dms_dms_tran_value_fk
                FOREIGN KEY (dms_tran_id) REFERENCES dms_tran);


DROP TABLE dms_tran_type CASCADE CONSTRAINTS;
CREATE TABLE dms_tran_type
(	dms_tran_type	VARCHAR2(2)		NOT NULL,	//PK
	descript			VARCHAR2(30)		NOT NULL
);
ALTER TABLE DMS_TRAN_TYPE
        ADD (CONSTRAINT dms_tran_type_pk
                PRIMARY KEY (dms_tran_type) USING INDEX TABLESPACE indexes);
INSERT INTO dms_tran_type VALUES ('01', '开户');
INSERT INTO dms_tran_type VALUES ('11', '修改用户信息');
INSERT INTO dms_tran_type VALUES ('12', '修改密码');
INSERT INTO dms_tran_type VALUES ('13', '销户');
INSERT INTO dms_tran_type VALUES ('21', '收费');
Commit;

/*			客户费用资料			*/
DROP TABLE dms_debit_note CASCADE CONSTRAINTS;
CREATE TABLE dms_debit_note
(	dms_debit_id		VARCHAR2(10)		NOT NULL,	//序列号 sequence
	cust_id			VARCHAR2(12)		NOT NULL,	//客户编号;
	debit_type		VARCHAR2(1)		NOT NULL,	//用	D, I
	settle_flag		VARCHAR2(1)		NOT NULL,
	settle_date		DATE,
	amount			NUMBER(10,2),
	debit_date		DATE,
	opr			VARCHAR2(8),
	tran_site		VARCHAR2(3),
	tran_date		DATE,
	memo			VARCHAR2(40)
);
ALTER TABLE DMS_DEBIT_NOTE
        ADD (CONSTRAINT dms_debit_note_pk
                PRIMARY KEY (dms_debit_id) USING INDEX TABLESPACE indexes);

DROP TABLE dms_debit_note_det CASCADE CONSTRAINTS;
CREATE TABLE dms_debit_note_det
(	dms_debit_id		VARCHAR2(10)		NOT NULL,	//FK refer dms_debit_note;
	fee_type		VARCHAR2(2)		NOT NULL,	//
	unit_fee		NUMBER(10,2),				//
	unit			VARCHAR2(4),					//
	qty			NUMBER(4),
	fee			NUMBER(10,2),
	disc_fee		NUMBER(10,2),
	disc_man		VARCHAR2(8),
	memo			VARCHAR2(40)
);
ALTER TABLE dms_debit_note_det
        ADD (CONSTRAINT dms_debit_note_det_fk
                FOREIGN KEY (dms_debit_id) REFERENCES dms_debit_note);

DROP TABLE dms_receipt CASCADE CONSTRAINTS;
CREATE TABLE dms_receipt
(	dms_receipt_id		VARCHAR2(10)		NOT NULL,	//交易号	sequence
	cust_id			VARCHAR2(12)		NOT NULL,	//客户编号;
	pay_type		VARCHAR2(1)		NOT NULL,
	amount			NUMBER(10,2),
	pay_no			VARCHAR2(20),
	bank			VARCHAR2(3),
	bank_account		VARCHAR2(25),
	flag			VARCHAR2(1),
	tran_site		VARCHAR2(3),
	tran_date		DATE,
	opr			VARCHAR2(8),
	memo			VARCHAR2(40)
);
ALTER TABLE DMS_RECEIPT
        ADD (CONSTRAINT dms_receipt_pk
                PRIMARY KEY (dms_receipt_id) USING INDEX TABLESPACE indexes);

DROP TABLE dms_receipt_det CASCADE CONSTRAINTS; 
CREATE TABLE dms_receipt_det
(	dms_receipt_id		VARCHAR2(10)		NOT NULL,	//FK, refer to dms_receipt;
	fee_type		VARCHAR2(2)		NOT NULL,
	unit_fee		NUMBER(10,2),
	unit			VARCHAR2(4),
	qty			NUMBER(4),
	fee			NUMBER(10,2),
	disc_fee		NUMBER(10,2),
	inv_no			VARCHAR2(12),
	receipt_date		DATE,
	inv_opr			VARCHAR2(8),
	inv_date		DATE,
	memo			VARCHAR2(40)
);
ALTER TABLE dms_receipt_det
        ADD (CONSTRAINT dms_receipt_det_fk
                FOREIGN KEY (dms_receipt_id) REFERENCES dms_receipt);

DROP TABLE dms_debit_receipt_rel CASCADE CONSTRAINTS;
CREATE TABLE dms_debit_receipt_rel
(	dms_debit_id		VARCHAR2(10)	        NOT NULL,
	dms_receipt_id		VARCHAR2(10)		NOT NULL
);

DROP TABLE dms_fee_price CASCADE CONSTRAINTS;
CREATE TABLE dms_fee_price
(	fee_type		VARCHAR2(2)		NOT NULL,	//费用类型;
	descript		VARCHAR2(40)		NOT NULL,	//描述
	price			NUMBER(10,2),				//单价
	memo			VARCHAR2(80)
);
ALTER TABLE DMS_FEE_PRICE
        ADD (CONSTRAINT dms_fee_price_pk
                PRIMARY KEY (fee_type) USING INDEX TABLESPACE indexes);
INSERT INTO dms_fee_price VALUES ('01', '开户费', 50, '' );
INSERT INTO dms_fee_price VALUES ('02', '包月月费', null, '用dms_month_price' );
INSERT INTO dms_fee_price VALUES ('11', '增值服务费', null, '' );
Commit;

DROP TABLE dms_month_price CASCADE CONSTRAINTS;
CREATE TABLE dms_month_price
(	fee_type		VARCHAR2(2)		NOT NULL,	//费用类型;
	service_type		VARCHAR2(8),					//类型，如AB类用户
	price			NUMBER(10,2)					//单价
);
INSERT INTO dms_month_price VALUES ('02', 'A', 50 );
INSERT INTO dms_month_price VALUES ('02', 'B', 150 );
Commit;


/*			SP 用 TEMP table				*/
DROP TABLE dms_tmp_cust CASCADE CONSTRAINTS;
CREATE TABLE dms_tmp_cust
(	cust_id			VARCHAR2(12)		NOT NULL,	//客户编号   PK(用SZ + sequence)
	user_name		VARCHAR2(60),				//用户名称
	user_ename		VARCHAR2(60),				//用户英文名
	password		VARCHAR2(10),				//密码
	cust_type		VARCHAR2(1),					//1单位，2个人
	service_type		VARCHAR2(1),					//A类、B类
	debit_type		VARCHAR2(1),					//D包月客户 I计时段客户
	cert_no			VARCHAR2(18),				//身份证号
	cert_add		VARCHAR2(60),				//身份证地址
	tel_no			VARCHAR2(20),				//电话
	fax_no			VARCHAR2(15),				//传真
	career			VARCHAR2(10),				//职业
   unit_class     VARCHAR2(3) ,           //单位性质          
	contact			VARCHAR2(60),				//联系人
	address			VARCHAR2(60),				//联系地址
	zipcode			VARCHAR2(6),					//邮编
	bank			VARCHAR2(3),					//开户银行
	bank_add		VARCHAR2(30),				//开户银行地址
	bank_account		VARCHAR2(25),				//银行帐号
	bank_name		VARCHAR2(30),				//开户名称
	dial_type		VARCHAR2(1),					//接入方式 D-拨号 P-专线
	net_machine		VARCHAR2(20),				//入网机器
	buy_modem		VARCHAR2(1),					//购买modem 1-购买 2-自备
	buy_software		VARCHAR2(1),					//购买联网软件 Y-需要 N-不需要
	online_help		VARCHAR2(1),					//上门安装 Y-需要 N-不需要
	modern_type		VARCHAR2(15),				//调制解调器型号
	modern_site		VARCHAR2(1),					//调制解调器位置 I-插卡 O-外置
	hight_speed		NUMBER(10,2),				//MODEM最高速率
	account1		VARCHAR2(16),				//帐号1
	account2		VARCHAR2(16),				//帐号2
	account3		VARCHAR2(16),				//帐号3
   is_flag     VARCHAR2(1) ,
	sub_month		NUMBER(3),					//交费月数
	tran_site		VARCHAR2(3),
	opr			VARCHAR2(8),
	open_date		DATE,						//开户时间
	join_date		DATE,						//开通时间
        status                  VARCHAR2(1),
	memo			VARCHAR2(60)           
);
ALTER TABLE DMS_TMP_CUST
        ADD (CONSTRAINT dms_tmp_cust_pk
                PRIMARY KEY (cust_id) USING INDEX TABLESPACE indexes);

DROP TABLE dms_tmp_debit_note_det CASCADE CONSTRAINTS;
CREATE TABLE dms_tmp_debit_note_det
(	dms_debit_id		VARCHAR2(10)		NOT NULL,	//FK refer dms_debit_note;
	fee_type		VARCHAR2(2)		NOT NULL,	//
	unit_fee		NUMBER(10,2),				//
	unit			VARCHAR2(4),					//
	qty			NUMBER(4),
	fee			NUMBER(10,2),
	disc_fee		NUMBER(10,2),
	disc_man		VARCHAR2(8),
	memo			VARCHAR2(40)
);

DROP TABLE dms_tmp_receipt CASCADE CONSTRAINTS;
CREATE TABLE dms_tmp_receipt
(	dms_receipt_id		VARCHAR2(10)		NOT NULL,	//交易号	sequence
	cust_id			VARCHAR2(12)		NOT NULL,	//客户编号;
	pay_type		VARCHAR2(1)		NOT NULL,
	amount			NUMBER(10,2),
	pay_no			VARCHAR2(20),
	bank			VARCHAR2(3),
	bank_account		VARCHAR2(25),
	flag			VARCHAR2(1),
	tran_site		VARCHAR2(3),
	tran_date		DATE,
	opr			VARCHAR2(8),
	memo			VARCHAR2(40)
);
ALTER TABLE DMS_TMP_RECEIPT
        ADD (CONSTRAINT dms_tmp_receipt_pk
                PRIMARY KEY (dms_receipt_id) USING INDEX TABLESPACE indexes);

DROP TABLE dms_tmp_debit_receipt
CREATE TABLE dms_tmp_debit_receipt
(dms_receipt_id     VARCHAR2(10),
 dms_debit_id       VARCHAR2(10)
);


/*			DATA_DICT			*/
DROP TABLE dms_data_dict CASCADE CONSTRAINTS;
CREATE TABLE dms_data_dict
(	type			VARCHAR2(20)		NOT NULL,	//类型;
	code			VARCHAR2(20)		NOT NULL,	//类型，如AB类用户
	descript		VARCHAR2(40)	
);



/*			SEQUENCE			*/
DROP SEQUENCE dms_cust_id_seq;
CREATE SEQUENCE dms_cust_id_seq 
	START WITH 1000000000
    	INCREMENT BY 1
	MAXVALUE  9999999999
	NOCYCLE
	CACHE 5;

DROP SEQUENCE dms_tran_id_seq;
CREATE SEQUENCE dms_tran_id_seq 
	START WITH 1000000000
    	INCREMENT BY 1
	MAXVALUE  9999999999
	NOCYCLE
	CACHE 5;

DROP SEQUENCE dms_debit_id_seq;
CREATE SEQUENCE dms_debit_id_seq 
	START WITH 1000000000
    	INCREMENT BY 1
	MAXVALUE  9999999999
	NOCYCLE
	CACHE 5;

DROP SEQUENCE dms_receipt_id_seq;
CREATE SEQUENCE dms_receipt_id_seq 
	START WITH 1000000000
    	INCREMENT BY 1
	MAXVALUE  9999999999
	NOCYCLE
	CACHE 5;

