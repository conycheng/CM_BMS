-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
DROP TABLE request_internet;
CREATE TABLE request_internet (
request_id         VARCHAR2(10)    NOT NULL,       //申请编号   PK
user_id            VARCHAR2(10)           ,       //用户编号（档案号）
user_name          VARCHAR2(60)   NOT NULL,       //用户名称
use_type           VARCHAR2(1)    NOT NULL,       //使用类别 1-单位 2-个人
work_unit          VARCHAR2(60)           ,       //工作单位
account_opr        VARCHAR2(8)            ,       //帐号管理人
identify_name      VARCHAR2(10)           ,       //证件名称
identify_no        VARCHAR2(20)           ,       //证件号码
issue_unit         VARCHAR2(30)           ,       //发证机关
telephone          VARCHAR2(20)           ,       //电话
fax                VARCHAR2(15)           ,       //传真
pager              VARCHAR2(20)           ,       //传呼号
contact            VARCHAR2(8)            ,       //联系人
address            VARCHAR2(30)           ,       //联系地址
zipcode            VARCHAR2(6)            ,       //邮编
is_monthly         VARCHAR2(1)    NOT NULL,       //是否包月 Y-包 N-不包
bank_no            VARCHAR2(3)            ,       //银行代码
open_bank          VARCHAR2(30)            ,       //开户银行
bank_account       VARCHAR2(25)           ,       //银行帐号
unit_class         VARCHAR2(2)            ,       //单位性质 data_dict type='INTERNETU'
job                VARCHAR2(2)            ,       //职业 data_dict type='INTERNETJ'
user_account1      VARCHAR2(8)    NOT NULL,       //用户帐号 kevin@pulic.szptt.net.cn
user_account2      VARCHAR2(8)            ,       
user_account3      VARCHAR2(8)            ,
user_password      VARCHAR2(6)            ,       //用户密码
dial_type          VARCHAR2(1)            ,       //接入方式 D-拨号 P-专线
buy_software       VARCHAR2(1)            ,       //购买联网软件 Y-购买 N-不买
online_help        VARCHAR2(1)            ,       //上门安装 Y-需要 N-不需要
modern_type        VARCHAR2(15)           ,       //调制解调器型号
modern_no          VARCHAR2(15)           ,       //调制解调器序号
modern_orig        VARCHAR2(1)            ,       //调制解调器来源   P-购买 M-自备
net_number         VARCHAR2(15)           ,       //调制解调器入网证号
is_flag            VARCHAR2(1)            ,       //标志 S-提交 M-修改 C-成功 V-作废
tran_site          VARCHAR2(3)            ,
opr                VARCHAR2(8)            ,
open_date          DATE                   ,       //开通时间
register_date      DATE                   ,       //登记时间
pay_man            VARCHAR2(60)           ,
memo               VARCHAR2(60)           
);
ALTER TABLE request_internet
        ADD (CONSTRAINT request_internet_pk
                PRIMARY KEY (request_id) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

DROP SEQUENCE request_id_seq;
CREATE SEQUENCE request_id_seq 
		START WITH 00000001
    	INCREMENT BY 1
		MAXVALUE  99999999
		NOCYCLE
		CACHE 5;

DROP TABLE slt_internet;
CREATE TABLE slt_internet (
request_id         VARCHAR2(10)    NOT NULL,       //申请编号   PK(与request_internet公用sequence)
//user_id            VARCHAR2(10)           ,       //用户编号（档案号）
user_name          VARCHAR2(60)   NOT NULL,       //用户名称
english_name       VARCHAR2(60)   NOT NULL,       //用户英文名
use_type           VARCHAR2(1)    NOT NULL,       //使用类别 1-单位 2-个人
ask_type           VARCHAR2(1)    NOT NULL,       //类型 A-类 B-类
identify_no        VARCHAR2(20)           ,       //证件号码
telephone          VARCHAR2(20)           ,       //电话
fax                VARCHAR2(15)           ,       //传真
contact            VARCHAR2(8)            ,       //联系人
address            VARCHAR2(30)           ,       //联系地址
zipcode            VARCHAR2(6)            ,       //邮编
bank_no            VARCHAR2(3)            ,       //银行代码
open_bank          VARCHAR2(30)            ,       //开户银行
bank_account       VARCHAR2(25)           ,       //银行帐号
unit_class         VARCHAR2(2)            ,       //单位性质 data_dict type='INTERNETU'
job                VARCHAR2(2)            ,       //职业 data_dict type='INTERNETJ'
user_account1      VARCHAR2(8)            ,       //用户帐号 kevin@pulic.szptt.net.cn
user_account2      VARCHAR2(8)            ,       
user_account3      VARCHAR2(8)            ,
user_password      VARCHAR2(6)            ,       //用户密码
dial_type          VARCHAR2(1)            ,       //接入方式 D-拨号 P-专线
net_machine        VARCHAR2(20)           ,       //入网机器
buy_modem          VARCHAR2(1)            ,       //购买modem 1-购买 2-自备
buy_software       VARCHAR2(1)            ,       //购买联网软件 Y-需要 N-不需要
online_help        VARCHAR2(1)            ,       //上门安装 Y-需要 N-不需要
modern_type        VARCHAR2(15)           ,       //调制解调器型号
modern_site        VARCHAR2(1)           ,       //调制解调器位置 I-插卡 O-外置
hight_speed        NUMBER(10,2)           ,      //MODEM最高速率
user_card_id       VARCHAR2(25)           ,       //用户卡号
letter_no          VARCHAR2(10)           ,       //信封编号
port_add           VARCHAR2(25)           ,       //专线端口地址
is_flag            VARCHAR2(1)            ,       //标志 S-提交 M-修改 C-成功 V-作废
tran_site          VARCHAR2(3)            ,
opr                VARCHAR2(8)            ,
open_date          DATE                   ,       //开通时间
register_date      DATE                   ,       //登记时间
//pay_man            VARCHAR2(60)           ,
memo               VARCHAR2(60)           
);
ALTER TABLE slt_internet
        ADD (CONSTRAINT slt_internet_pk
                PRIMARY KEY (request_id) USING INDEX TABLESPACE indexes
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));

////DROP SEQUENCE slt_request_id_seq;
//CREATE SEQUENCE slt_request_id_seq 
//		START WITH 00000001
//    	INCREMENT BY 1
//		MAXVALUE  99999999
//		NOCYCLE
//		CACHE 5;