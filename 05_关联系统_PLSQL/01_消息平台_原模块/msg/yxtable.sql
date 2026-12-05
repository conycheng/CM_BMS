-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table g_receiveinfo
(user_no            	varchar2(11)  not null,
 service_type		varchar2(10)   not null,  --业务类型
 sub_service		varchar2(10),              --子业务类型
 act_code		varchar2(20),               --用户上行操作码
 intime			date                       --写入时间
 )tablespace uas_main STORAGE (INITIAL 30M NEXT 10M  MINEXTENTS 1  MAXEXTENTS 121
 PCTINCREASE 0);

ALTER TABLE g_receiveinfo ADD(CONSTRAINT pk_g_receiveinfo
PRIMARY KEY (user_no) USING INDEX TABLESPACE uas_idx
                          STORAGE (INITIAL 30M NEXT 10M
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

create table g_service
(service_type  varchar2(10)  not null,
 descript 	varchar2(20) not null,
 mult_flag	varchar2(1),                     --是否多级交互业务 Y-多级菜单 D-订阅业务
 memu_flag	varchar2(1),                       --是否需发送菜单
 split_flag	number(1),                        --分拆输入的位数，从右边数起
 menu	        varchar2(200),                    --需发送的菜单
 ser_type	varchar2(6) ,                      --对应的业务代码
 alias         varchar2(10)                   --kevin+ 03/4/9
 );
ALTER TABLE g_service ADD(CONSTRAINT pk_g_service
PRIMARY KEY (service_type) USING INDEX TABLESPACE uas_idx);

--drop table g_subservice;
create table g_subservice
(sub_service  varchar2(10)  not null,
 descript 	varchar2(20) not null,
 service_type   varchar2(10)  not null,                  --所属业务类
 company_id	varchar2(5),                  --子业务所属公司
 ser_type 	varchar2(6),                  --收费的费用类型
 disp_flag	varchar2(1)                   --菜单显示标志
 );
ALTER TABLE g_subservice ADD(CONSTRAINT pk_g_subservice
PRIMARY KEY (sub_service,service_type));

create table g_gamecompany
(company_id 	varchar2(5)  not null,
 descript	varchar2(20)  not null,
 memo		varchar2(20),
 ipaddress  varchar2(30),
 portid   varchar2(10)
 );
ALTER TABLE g_gamecompany add (CONSTRAINT pk_g_gamecompany
PRIMARY KEY (company_id) USING INDEX TABLESPACE uas_idx);

Create table m_mot_log    --交互式业务上下行LOG
( sid		varchar2(8)  not null,
  vsp_id	varchar2(10) ,
  gsm_no	varchar2(15) ,
  mo_flag	varchar2(2) ,
  act_code	varchar2(20),
  ser_type	varchar2(6) ,
  service_id	varchar2(6) ,
  content	varchar2(140),
  port_id		varchar2(20),
  tran_date	date  default sysdate,
  memo		varchar2(20)
  )tablespace uas_main STORAGE (INITIAL 30M NEXT 10M  MINEXTENTS 1  MAXEXTENTS 121
 PCTINCREASE 0);
 ALTER TABLE m_mot_log
        ADD (CONSTRAINT m_motlog_pk
                PRIMARY KEY (sid) USING INDEX TABLESPACE uas_idx
               STORAGE (INITIAL 30M NEXT 3M
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE SEQUENCE m_motsid_seq
    START WITH 1
    MAXVALUE 99999999
    INCREMENT BY 1
    NOCYCLE
CACHE 3;

create table m_servicetype     --代收费业务代码表
(   service_id		varchar2(6)  not null, --代收费业务代码
    descript		varchar2(50) not null,--业务代码描述
    debit_type		varchar2(1)  not null,--收费类型 D--月费 I-次费 F--免费
    fee_object		varchar2(1)  not null,--代收费方 U--联通 M-移动 L--小灵通
    fee			number(7,2)          , --费用以分为单位
    memo		varchar2(20)            --备注
);
ALTER TABLE m_servicetype add (CONSTRAINT pk_servicetype
PRIMARY KEY (service_id,fee_object) USING INDEX TABLESPACE uas_idx);

CREATE TABLE m_sertype  --new
(
    ser_type    VARCHAR2(6)    not null,
    descript        VARCHAR2(50)  not null,
    msg_flag    VARCHAR2(1),
    fee_type		varchar2(3)     //BMS的费用类型
);
ALTER TABLE m_sertype
        ADD (CONSTRAINT m_sertype_pk
                PRIMARY KEY (ser_type) USING INDEX TABLESPACE uas_idx);

create table m_sertype_parm
(ser_type   varchar2(6)   not null,   --业务类型
 fee_type   varchar2(2)   not null,   -- 收费类型
 fee_value  number(7,2),              -- 收费值
 fee_object varchar2(1),              --代收费标志 Y-移动代收费 B-BMS收费 N--后台结算 当为Y时一定要填service_id
 mo_flag    varchar2(1) ,              -- MO 标识
 service_id varchar2(6)                --代收费的业务代码 m_servicetype
 );
 ALTER TABLE m_sertype_parm ADD(CONSTRAINT pk_sertype_parm_pk
PRIMARY KEY (ser_type) USING INDEX TABLESPACE uas_idx);                