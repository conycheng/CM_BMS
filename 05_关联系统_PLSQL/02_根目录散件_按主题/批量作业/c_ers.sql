-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ***************************************************
 *  设备维修 table  ERS
 *  CREATE BY KEVIN   99.02.02
 *  LAST MODIFY :
 *                                                    */

CREATE TABLE ers_repair
 (work_no            varchar2(10)     not null,  //pk 共单号
  repair_type        varchar2(1)      not null,  //维修类型 M-gsm,P-bp,T-trunk O-others
  repair_style       varchar2(1)      not null,  //方式 3-正常维修4-送修1-初次维修2--外部返修
                                                  //5--上门维修
  repair_status      varchar2(1)      not null,  //状态 R-repairing W-wait pay C-receipt
  serial_no          varchar2(30)     not null,  //机身码
  repair_ensure      varchar2(1)      not null,  //保修申明1-摩保2-润保3-不保
  model_code         varchar2(25)             ,  //机型
  repair_num         number(3)                ,  //维修次数
  cust_name          varchar2(30)             ,  //客户姓名
  repair_class       varchar2(1)              ,  // 1-带机入台2-本台维修3-外台维修
  stn_id             varchar2(4)              ,
  page_no            varchar2(8)              ,
  lid_gsm_no             varchar2(10)             ,  //手机号，用户机号
  imei               varchar2(15)             ,  //gsm imei no
  fault_code1        varchar2(4)              ,  //故障码
  fault_code2        varchar2(4)              ,
  fault_descript     varchar2(30)             ,
  repair_code1	     varchar2(4)              ,   //维修码
  repair_code2       varchar2(4)              ,
  repair_descrit     varchar2(30)             ,
  repair_remain      varchar2(1)              ,  //1-及时维修2-留修
  remain_code1       varchar2(4)              ,  //留修方法
  remain_code2       varchar2(4),
  repair_again       varchar2(1)              ,  //2-正常 3-内部返修
  repair_site        varchar2(4)              ,  //
  orig_site          varchar2(4)              ,  //送修点
  out_site           varchar2(30)             ,  //上门维修点
  receipt_date       date                     ,  //接单日期
  repair_date        date                     ,
  return_date        date                     ,  //交还日期
  out_flag           varchar2(1)              ,  //I-没交 O--已交
  repair_check       varchar2(1)              ,  //品检  1--合格 2--不合格
  repair_result      varchar2(2)              ,  //不合格原因
  receipt_opr        varchar2(8)              ,
  repair_opr         varchar2(8)              ,
  remain_opr         varchar2(8)              ,
  memo               varchar2(30)
);
ALTER TABLE ers_repair
        ADD (CONSTRAINT ers_repair_pk
                PRIMARY KEY (work_no) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE TABLE ers_receipt
(work_no         varchar2(10)        not null,
 pay_type        varchar2(1)         not null, //C-现金 A-托收
 amount          number(7,2)         not null, 
 pay_no          varchar2(20)                ,  //支票号
 flag            varchar2(1)                 ,  //C-成功，V-作废
 tran_date       date          ,
 repair_site     varchar2(4)   ,
 opr             varchar2(8),
 memo            varchar2(30)
);
ALTER TABLE ers_receipt
        ADD (CONSTRAINT ers_receipt_pk
                PRIMARY KEY (work_no) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE TABLE ers_receipt_det
( work_no      varchar2(10)   not null,
  fee_type     varchar2(2)    not null,
  unit_fee     number(5,2)  ,
  unit         varchar2(4)  ,
  qty          number(3)    ,
  fee          number(7,2),
  disc_fee     number(7,2),
  disc_man     varchar2(8),
  inv_no       varchar2(15),
  inv_date     date,
  inv_opr      varchar2(8),
  memo         varchar2(30)
);
alter table ers_receipt_det 
  ADD (CONSTRAINT ers_receipt_det_fk 
           FOREIGN KEY (work_no) REFERENCES ers_receipt(work_no));

// ******* sto
CREATE TABLE ers_sto
(serial_no        varchar2(20)   not null , //货物编号 pk
 descript         varchar2(30)   not null, 
 repair_site      varchar2(4)    not null,
 qty              number(4)     ,
 tran_date        date,
 orig_site        varchar2(4)   ,   //从何处入
 orig_qty         number(4),        //结存
 orig_date        date ); 

ALTER TABLE ers_sto
        ADD (CONSTRAINT ers_sto_pk
                PRIMARY KEY (serial_no) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE TABLE ers_sto_tran
(sto_tran_id        varchar2(10)    not null, //pk
 tran_type          varchar2(1)     not null, //1-入库，2-出库 3-调拨
 serial_no          varchar2(20)    not null,
 work_no            varchar2(10),
 qty                number(3),
 repair_site        varchar2(4),
 tran_date          date,
 opr                varchar2(8)
);
ALTER TABLE ers_sto_tran
        ADD (CONSTRAINT ers_sto_tran_pk
                PRIMARY KEY (sto_tran_id) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
//************ paramer
CREATE TABLE ers_fault_code      //故障码
(code        varchar2(4)       not null ,//pk
 descript    varchar2(30)      not null);
ALTER TABLE ers_fault_code
        ADD (CONSTRAINT ers_fault_code_pk
                PRIMARY KEY (code) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 10K NEXT 10K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE ers_repair_code       //维修码
(code        varchar2(4)       not null ,//pk
 descript    varchar2(30)      not null);
ALTER TABLE ers_repair_code
        ADD (CONSTRAINT ers_repair_code_pk
                PRIMARY KEY (code) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 10K NEXT 10K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE ers_result_code          //品检不合格原因
(code        varchar2(2)       not null ,//pk
 descript    varchar2(30)      not null);
ALTER TABLE ers_result_code
        ADD (CONSTRAINT ers_result_code_pk
                PRIMARY KEY (code) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 10K NEXT 10K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE ers_fee_price
(fee_type       varchar2(2)       not null,
 descript       varchar2(30)      not null,
 fee            number(7,2)
);
ALTER TABLE ers_fee_price
        ADD (CONSTRAINT ers_fee_price_pk
                PRIMARY KEY (fee_type) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 10K NEXT 10K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE TABLE ers_data_dict
(type      varchar2(20)       not null,
 code      varchar2(10)       not null,
 descript  varchar2(60)   );
ALTER TABLE ers_data_dict
        ADD (CONSTRAINT ers_data_dict_pk
                PRIMARY KEY (type,code) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 10K NEXT 10K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

//******** sequence
CREATE SEQUENCE ers_sto_tran_id_seq
    START WITH 1
    MAXVALUE 9999999999
    INCREMENT BY 1
    NOCYCLE
    CACHE 3;












  