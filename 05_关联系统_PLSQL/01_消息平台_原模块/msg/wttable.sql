-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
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