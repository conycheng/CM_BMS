-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
drop table gsm_report_daily;
CREATE TABLE gsm_report_daily (
item         VARCHAR2(30)   NOT NULL,
unit_fee     NUMBER(10,2),
qty          NUMBER(5),
amount       NUMBER(12,2),
sub_qty      NUMBER(5),
sub_fee      NUMBER(12,2),
free_qty     NUMBER(5),
free_fee     NUMBER(12,2),
flag         VARCHAR2(2),
tran_site    VARCHAR2(3),
item_no      NUMBER(3),
report_date  VARCHAR2(25)
)TABLESPACE gsm;
ALTER TABLE gsm_report_daily
        ADD (CONSTRAINT gsm_report_daily_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);

DROP TABLE debit_note_report;
CREATE TABLE debit_note_report(
report_date   VARCHAR2(10)    NOT NULL,
amount1       NUMBER(12,2),
amount2       NUMBER(12,2),
amount3       NUMBER(12,2),
amount4       NUMBER(12,2),
num_l         NUMBER(6,0),
num_s         NUMBER(6,0),
num_f         NUMBER(6,0)
)TABLESPACE gsm;
ALTER TABLE debit_note_report
        ADD (CONSTRAINT debit_note_report_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);
DROP TABLE debit_temp;
CREATE TABLE debit_temp(
report_date      VARCHAR2(10)  NOT NULL,
y_amount         NUMBER(12,2),
s_amount         NUMBER(12,2),
q_amount         NUMBER(12,2)
);

DROP TABLE gsm_report_temp;
CREATE TABLE gsm_report_temp(
receipt_no       VARCHAR2(8)     NOT NULL,
cust_id          VARCHAR2(15),
amount           NUMBER(10,2),
tran_date        DATE,
tran_site        VARCHAR2(3)
)TABLESPACE gsm;
ALTER TABLE gsm_report_temp
        ADD (CONSTRAINT gsm_report_temp_pk
                PRIMARY KEY (RECEIPT_NO) USING INDEX TABLESPACE gsm);

//drop table gz_gsm_report_daily;
CREATE TABLE gz_gsm_report_daily (
item         VARCHAR2(30)   NOT NULL,
unit_fee     NUMBER(10,2),
qty          NUMBER(5),
amount       NUMBER(12,2),
sub_qty      NUMBER(5),
sub_fee      NUMBER(12,2),
free_qty     NUMBER(5),
free_fee     NUMBER(12,2),
flag         VARCHAR2(2),
tran_site    VARCHAR2(3),
item_no      NUMBER(3),
report_date  VARCHAR2(25)
)TABLESPACE gsm;
ALTER TABLE gz_gsm_report_daily
        ADD (CONSTRAINT gz_gsm_report_daily_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);

//drop TABLE gz_debit_note_report;
CREATE TABLE gz_debit_note_report(
report_date   VARCHAR2(10)    NOT NULL,
amount1       NUMBER(12,2),
amount2       NUMBER(12,2),
amount3       NUMBER(12,2),
amount4       NUMBER(12,2),
num_l         NUMBER(6,0),
num_s         NUMBER(6,0),
num_f         NUMBER(6,0)
)TABLESPACE gsm;
ALTER TABLE gz_debit_note_report
        ADD (CONSTRAINT gz_debit_note_report_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);
//drop TABLE gz_debit_temp;
CREATE TABLE gz_debit_temp(
report_date      VARCHAR2(10)  NOT NULL,
y_amount         NUMBER(12,2),
s_amount         NUMBER(12,2),
q_amount         NUMBER(12,2)
);

//drop TABLE gz_gsm_report_temp;
CREATE TABLE gz_gsm_report_temp(
receipt_no       VARCHAR2(8)     NOT NULL,
cust_id          VARCHAR2(15),
amount           NUMBER(10,2),
tran_date        DATE,
tran_site        VARCHAR2(3)
)TABLESPACE gsm;
ALTER TABLE gz_gsm_report_temp
        ADD (CONSTRAINT gz_gsm_report_temp_pk
                PRIMARY KEY (RECEIPT_NO) USING INDEX TABLESPACE gsm);

//drop table hz_gsm_report_daily;
CREATE TABLE hz_gsm_report_daily (
item         VARCHAR2(30)   NOT NULL,
unit_fee     NUMBER(10,2),
qty          NUMBER(5),
amount       NUMBER(12,2),
sub_qty      NUMBER(5),
sub_fee      NUMBER(12,2),
free_qty     NUMBER(5),
free_fee     NUMBER(12,2),
flag         VARCHAR2(2),
tran_site    VARCHAR2(3),
item_no      NUMBER(3),
report_date  VARCHAR2(25)
)TABLESPACE gsm;
ALTER TABLE hz_gsm_report_daily
        ADD (CONSTRAINT hz_gsm_report_daily_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);

//drop TABLE hz_debit_note_report;
CREATE TABLE hz_debit_note_report(
report_date   VARCHAR2(10)    NOT NULL,
amount1       NUMBER(12,2),
amount2       NUMBER(12,2),
amount3       NUMBER(12,2),
amount4       NUMBER(12,2),
num_l         NUMBER(6,0),
num_s         NUMBER(6,0),
num_f         NUMBER(6,0)
)TABLESPACE gsm;
ALTER TABLE hz_debit_note_report
        ADD (CONSTRAINT hz_debit_note_report_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);
//drop TABLE hz_debit_temp;
CREATE TABLE hz_debit_temp(
report_date      VARCHAR2(10)  NOT NULL,
y_amount         NUMBER(12,2),
s_amount         NUMBER(12,2),
q_amount         NUMBER(12,2)
);

//drop TABLE hz_gsm_report_temp;
CREATE TABLE hz_gsm_report_temp(
receipt_no       VARCHAR2(8)     NOT NULL,
cust_id          VARCHAR2(15),
amount           NUMBER(10,2),
tran_date        DATE,
tran_site        VARCHAR2(3)
)TABLESPACE gsm;
ALTER TABLE hz_gsm_report_temp
        ADD (CONSTRAINT hz_gsm_report_temp_pk
                PRIMARY KEY (RECEIPT_NO) USING INDEX TABLESPACE gsm);


//drop table zs_gsm_report_daily;
CREATE TABLE zs_gsm_report_daily (
item         VARCHAR2(30)   NOT NULL,
unit_fee     NUMBER(10,2),
qty          NUMBER(5),
amount       NUMBER(12,2),
sub_qty      NUMBER(5),
sub_fee      NUMBER(12,2),
free_qty     NUMBER(5),
free_fee     NUMBER(12,2),
flag         VARCHAR2(2),
tran_site    VARCHAR2(3),
item_no      NUMBER(3),
report_date  VARCHAR2(25)
)TABLESPACE gsm;
ALTER TABLE zs_gsm_report_daily
        ADD (CONSTRAINT zs_gsm_report_daily_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);

//drop TABLE zs_debit_note_report;
CREATE TABLE zs_debit_note_report(
report_date   VARCHAR2(10)    NOT NULL,
amount1       NUMBER(12,2),
amount2       NUMBER(12,2),
amount3       NUMBER(12,2),
amount4       NUMBER(12,2),
num_l         NUMBER(6,0),
num_s         NUMBER(6,0),
num_f         NUMBER(6,0)
)TABLESPACE gsm;
ALTER TABLE zs_debit_note_report
        ADD (CONSTRAINT zs_debit_note_report_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);
//drop TABLE zs_debit_temp;
CREATE TABLE zs_debit_temp(
report_date      VARCHAR2(10)  NOT NULL,
y_amount         NUMBER(12,2),
s_amount         NUMBER(12,2),
q_amount         NUMBER(12,2)
);

//drop TABLE zs_gsm_report_temp;
CREATE TABLE zs_gsm_report_temp(
receipt_no       VARCHAR2(8)     NOT NULL,
cust_id          VARCHAR2(15),
amount           NUMBER(10,2),
tran_date        DATE,
tran_site        VARCHAR2(3)
)TABLESPACE gsm;
ALTER TABLE zs_gsm_report_temp
        ADD (CONSTRAINT zs_gsm_report_temp_pk
                PRIMARY KEY (RECEIPT_NO) USING INDEX TABLESPACE gsm);


//drop table dg_gsm_report_daily;
CREATE TABLE dg_gsm_report_daily (
item         VARCHAR2(30)   NOT NULL,
unit_fee     NUMBER(10,2),
qty          NUMBER(5),
amount       NUMBER(12,2),
sub_qty      NUMBER(5),
sub_fee      NUMBER(12,2),
free_qty     NUMBER(5),
free_fee     NUMBER(12,2),
flag         VARCHAR2(2),
tran_site    VARCHAR2(3),
item_no      NUMBER(3),
report_date  VARCHAR2(25)
)TABLESPACE gsm;
ALTER TABLE dg_gsm_report_daily
        ADD (CONSTRAINT dg_gsm_report_daily_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);

//drop TABLE dg_debit_note_report;
CREATE TABLE dg_debit_note_report(
report_date   VARCHAR2(10)    NOT NULL,
amount1       NUMBER(12,2),
amount2       NUMBER(12,2),
amount3       NUMBER(12,2),
amount4       NUMBER(12,2),
num_l         NUMBER(6,0),
num_s         NUMBER(6,0),
num_f         NUMBER(6,0)
)TABLESPACE gsm;
ALTER TABLE dg_debit_note_report
        ADD (CONSTRAINT dg_debit_note_report_pk
                PRIMARY KEY (report_date) USING INDEX TABLESPACE gsm);
//drop TABLE dg_debit_temp;
CREATE TABLE dg_debit_temp(
report_date      VARCHAR2(10)  NOT NULL,
y_amount         NUMBER(12,2),
s_amount         NUMBER(12,2),
q_amount         NUMBER(12,2)
);

//drop TABLE dg_gsm_report_temp;
CREATE TABLE dg_gsm_report_temp(
receipt_no       VARCHAR2(8)     NOT NULL,
cust_id          VARCHAR2(15),
amount           NUMBER(10,2),
tran_date        DATE,
tran_site        VARCHAR2(3)
)TABLESPACE gsm;
ALTER TABLE dg_gsm_report_temp
        ADD (CONSTRAINT dg_gsm_report_temp_pk
                PRIMARY KEY (RECEIPT_NO) USING INDEX TABLESPACE gsm);





