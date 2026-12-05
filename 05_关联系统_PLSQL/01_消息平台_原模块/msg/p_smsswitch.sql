-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table m_moinfo
(info_id           varchar2(8)   not null,  --pk sequence seq_infoid
 service_type	   varchar2(10) not null,   --业务类型
 content	varchar2(50)    not null,   --上行内容
 source_no	varchar2(20)     ,	--源号码
 dest_no	varchar2(20)     ,      --目的号码
 due_flag	varchar2(1)      ,      --处理标志 N 待处理 Y 成功处理 E 处理错误
 opr_date	date		,       -- 上行填入时间
 memo		varchar2(20)              --备注 or when due_flag=E then write reason
 )TABLESPACE cmis
STORAGE(initial 5M next 500K minextents 1 maxextents 121 pctincrease 0);

ALTER TABLE m_moinfo ADD(CONSTRAINT pk_m_moinfo
PRIMARY KEY (info_id) USING INDEX TABLESPACE index1
STORAGE (INITIAL 500K NEXT 100K MINEXTENTS 1
MAXEXTENTS 121 PCTINCREASE 0));

CREATE SEQUENCE seq_infoid
    START WITH 1
    MAXVALUE 99999999
    INCREMENT BY 1
    CYCLE
CACHE 2;

drop table p_smsswitch;
CREATE TABLE p_SmsSwitch
(sid      	varchar2(10)  not null,
vsp_id      varchar2(10)  not null,  --add kevin 03/5/21 for 前置机
sourceno	varchar2(21)  not null,
targetno	varchar2(21)  not null,
sendcontent	varchar2(4000) not null,
smscenterid	varchar2(10),
data_type	varchar2(12),
ifencode  varchar2(1) default '0',  --kevin+ 03/6/5
service_id varchar2(10),     --kevin+ 03/6/5
mobile_vendor	varchar2(23),
mobile_model	varchar2(16),
servicetype	varchar2(20),
encodetype	varchar2(2),
feeno		varchar2(21),
feetype		varchar2(10),
feevalue	number,
moflag		varchar2(1),
sendflag	varchar2(1),
intime		date default sysdate,
fee_user_type	varchar2(1),
delivery   number  default 0
)STORAGE (INITIAL 10M NEXT 2M  MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0);
ALTER TABLE p_SmsSwitch ADD( CONSTRAINT p_smsswitch_pk PRIMARY KEY (sid) USING INDEX TABLESPACE cmis
                          STORAGE (INITIAL 2M NEXT 500K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

drop table p_smsswitch_log;
CREATE TABLE p_SmsSwitch_log
(sid      	varchar2(10)  not null,
vsp_id      varchar2(10)  not null,
sourceno	varchar2(21)  not null,
targetno	varchar2(21)  not null,
sendcontent	varchar2(4000) not null,
smscenterid	varchar2(10),
data_type	varchar2(12),
ifencode  varchar2(1) default '0',  --kevin+ 03/6/5 是否对smscontent压缩 0-不压缩 1-压缩
service_id varchar2(10),     --kevin+ 03/6/5  对应记费代码
mobile_vendor	varchar2(23),
mobile_model	varchar2(16),
servicetype	varchar2(20),
encodetype	varchar2(2),
feeno		varchar2(21),
feetype		varchar2(10),
feevalue	number,
moflag		varchar2(1),
sendflag	varchar2(1),
intime		date,
fee_user_type	varchar2(1),
delivery   number
)STORAGE (INITIAL 10M NEXT 2M  MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0);
ALTER TABLE p_SmsSwitch_log ADD( CONSTRAINT p_smsswitch_log_pk PRIMARY KEY (sid) USING INDEX TABLESPACE cmis
                          STORAGE (INITIAL 2M NEXT 500K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

drop sequence sid_seq;
CREATE SEQUENCE sid_seq
    START WITH 1
    MAXVALUE 9999999999
    INCREMENT BY 1
    NOCYCLE
CACHE 3;

create table g_service
(service_type  varchar2(10)  not null,
 descript 	varchar2(20) not null,
 mult_flag	varchar2(1),                     --//是否多级交互业务 Y-游戏业务 D-订阅业务 J-交互调查
 memu_flag	varchar2(1),                       --//是否需发送菜单 Y-需要，N-不需要 	S-分类菜单
 split_flag	number(1),                        --//分拆输入的位数，从右边数起
 fee_flag   varchar2(1),                      --//对应记费代码原则 M-对多个记费代码，由g_service_mult来定；S-对一个代码，本表中ser_type
 menu	        varchar2(200),                    --//需发送的菜单
 ser_type	varchar2(10) ,                      --//对应的业务代码,2003/4/14改为代收费代码，意义同service_id
 alias         varchar2(10)                   --//kevin+ 03/4/9
 );
ALTER TABLE g_service ADD(CONSTRAINT pk_g_service
PRIMARY KEY (service_type));

create table g_service_menu
( service_type        varchar2(10)  not null,
  port_id							varchar2(20)  not null,
  menu1								varchar2(140) not null,
  menu2								varchar2(140)
  );
ALTER TABLE g_service_menu add (CONSTRAINT pk_gservicemenu
PRIMARY KEY (service_type,port_id));
alter table g_service_menu add constraint fk_servicetype_servicemenu foreign key(service_type) references g_service(service_type);
alter table g_service_menu add constraint fk_portid_servicemenu foreign key(port_id) references m_port(port_id);

create table g_service_mult
( service_type        varchar2(10)  not null,
  port_id							varchar2(20)  not null,
  service_id								varchar2(10) not null
  );
ALTER TABLE g_service_mult add (CONSTRAINT pk_gservicmult
PRIMARY KEY (service_type,port_id));
alter table g_service_mult add constraint fk_servicetype_servicemult foreign key(service_type) references g_service(service_type);
alter table g_service_mult add constraint fk_portid_servicemult foreign key(port_id) references m_port(port_id);


create table m_servicetype     --代收费业务代码表
(   service_id		varchar2(6)  not null, --代收费业务代码
    descript		varchar2(50) not null,--业务代码描述
    debit_type		varchar2(1)  not null,--收费类型 D--月费 I-次费 F--免费
    fee_object		varchar2(1)  not null,--代收费方 U--联通 M-移动 L--小灵通
    fee			number(7,2)          , --费用以分为单位
    flag     varchar2(1)         ,是否还有详细收费信息Y-有，N-没有 if Y then m_servicetype_det
    memo		varchar2(20)            --备注
);
ALTER TABLE m_servicetype add (CONSTRAINT pk_servicetype
PRIMARY KEY (service_id,fee_object));

create table m_servicetype_det
( service_id   varchar2(6)  not null,
  port_id      varchar2(20) not null,
  debit_type   varchar2(1) not null, --收费类型 D--月费 I-次费 F--免费
  fee						number(7,2)
  );
ALTER TABLE m_servicetype_det add (CONSTRAINT pk_servicetype
PRIMARY KEY (service_id,port_id));
alter table m_servicetype_det add constraint fk_serviceid_servicedet foreign key(service_id) references m_servicetype(service_id);
alter table m_servicetype_det add constraint fk_portid_servicedet foreign key(port_id) references m_port(port_id);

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
  );
 ALTER TABLE m_mot_log
        ADD (CONSTRAINT m_motlog_pk
                PRIMARY KEY (sid) USING INDEX TABLESPACE index1
               STORAGE (INITIAL 30M NEXT 3M
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
CREATE SEQUENCE m_motsid_seq
    START WITH 1
    MAXVALUE 99999999
    INCREMENT BY 1
    NOCYCLE
CACHE 3;


Create table m_action_log    --上行包月业务记录
(
  gsm_no	varchar2(15) ,
  service_type	varchar2(10),   --操作码
  service_id	varchar2(6) ,
  port_id		varchar2(20),
  tran_date	date  default sysdate,
  status    varchar2(1),   --A/S
  modify_date date
  );
 ALTER TABLE m_action_log
        ADD (CONSTRAINT m_action_log_pk
                PRIMARY KEY (gsm_no,service_type) USING INDEX TABLESPACE index1
               STORAGE (INITIAL 5M NEXT 3M
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

Create table m_action_cancel    --上行包月业务取消记录
(
  gsm_no	varchar2(15) ,
  service_type	varchar2(10),   --操作码
  service_id	varchar2(6) ,
  port_id		varchar2(20),
  tran_date	date  default sysdate,
  status    varchar2(1),   --A/S
  modify_date date                   --取消日期
  )TABLESPACE cmis
STORAGE(initial 2M next 500K minextents 1 maxextents 121 pctincrease 0);

create table m_service_port   --某公司对应的包月业务
(service_type      varchar2(10) not null,  --业务操作码
 descript					varchar2(20),
 port_id          varchar2(20),
 s_type						varchar2(2),   --ZZ增值业务，YX 游戏业务
 act_code         varchar2(10)    --取消时的操作码
);
   ALTER TABLE m_service_port
        ADD (CONSTRAINT m_service_port_pk
                PRIMARY KEY (service_type,port_id) USING INDEX TABLESPACE index1 );
drop table m_service_cancel;
create table m_service_cancel
(cancel_id          varchar2(8) not null,
 gsm_no             varchar2(15) not null,
 destno             varchar2(15),
 company_id         varchar2(5),
 content						varchar2(100),
 ipaddress          varchar2(30),
 portid             varchar2(20),
 due_flag						varchar2(1),    --N/Y
 due_date           date
 );
   ALTER TABLE m_service_cancel
        ADD (CONSTRAINT m_service_cancel_pk
                PRIMARY KEY (cancel_id) USING INDEX TABLESPACE index1 );
create sequence seq_cancelid
    START WITH 1
    MAXVALUE 99999999
    INCREMENT BY 1
    NOCYCLE
CACHE 3;
