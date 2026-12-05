-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
//kevin create in 98.06.28
//目的是BP机营业点每天营业日报表的SP实现时存数据，做完就清空，最后的报表
//数据存在于bp_daily_report中，bp_daily_report1存每行的数据信息
//bp_daily_report2存该表所有的折扣比例，如1,2,0.8等，注意pay_disc=2表示合计信息
//每行可以有多个比例。bp_daily_report3存每行汉字说明，如 一 机费
//这三个表的数据由sp_bp_daily生成，最后由sp_gen_daily_report将该三个表的数据合并
//为最后的报表。

DROP TABLE bp_daily_report1;
CREATE TABLE bp_daily_report1(
unit_fee       NUMBER(10,2) ,
qty            NUMBER(5)    ,
amount         NUMBER(12,2)    ,
col_id         NUMBER(3),         //该行数据对应的比例代码
row_id         NUMBER(3),         //该行数据对应的汉字说明代码
flag           VARCHAR2(2)      , //每大项统计求合计用
item_flag      VARCHAR2(3),       //每小项统计求合计用
currency       VARCHAR2(2),       //币种
tran_site      VARCHAR2(3)   
);

DROP TABLE bp_daily_report2;
CREATE TABLE bp_daily_report2(
col_id        NUMBER(3) ,            //比例代码 如 1  0.8| 2 1.0
pay_disc      NUMBER(3,2) ,          //比例数   如2 | 0.8 ...
flag          VARCHAR2(2) ,          //同flag
item_flag      VARCHAR2(3),          // like item_flag
currency       VARCHAR2(2),
tran_site     VARCHAR2(3) 
);

DROP TABLE bp_daily_report3;
CREATE TABLE bp_daily_report3(
row_id        NUMBER(3),             //汉字说明代码 如 1 一,机费收入
descript      VARCHAR2(60) ,        
flag          VARCHAR2(2) ,
item_flag      VARCHAR2(3),
currency       VARCHAR2(2),
tran_site     VARCHAR2(3),
memo          VARCHAR2(100) 
);

DROP TABLE bp_daily_report;
CREATE TABLE bp_daily_report(
item_no       NUMBER(3),          // =row_id
item          VARCHAR2(60),       // =descript
unit_fee      NUMBER(10,2),
qty           NUMBER(5),
amount        NUMBER(12,2),
qty1          NUMBER(5),
amount1       NUMBER(12,2),
qty2          NUMBER(5),
amount2       NUMBER(12,2),
qty3          NUMBER(5),
amount3       NUMBER(12,2),
qty4          NUMBER(5),
amount4       NUMBER(12,2),
qty5          NUMBER(5),
amount5       NUMBER(12,2),
qty6          NUMBER(5),
amount6       NUMBER(12,2),
qty7          NUMBER(5),
amount7       NUMBER(12,2),
currency       VARCHAR2(2),
tran_site      VARCHAR2(3),
flag           VARCHAR2(2),
item_flag      VARCHAR2(3),
memo          VARCHAR2(100)
);