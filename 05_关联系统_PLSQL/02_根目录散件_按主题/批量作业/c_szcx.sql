-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
//modify table
alter table pay_det modify (pay_disc number(7,2));
alter table open_disc modify (open_disc number(7,2));
alter table open_disc modify (pager_disc number(7,2));
alter table sub_disc add (disc_fee number(7,2));
// new table 
CREATE TABLE OPEN_SET(
set_no        varchar2(3)   not null,  //促销计划序号
open_type     varchar2(1)   not null, //'P' 购机开台 'W' 带机入台 
service_plan  varchar2(20)  ,  //服务计划，规定为第一条件
service_flag  varchar2(10)  ,  //主台 ，规定为第二条件
model_code    varchar2(1)  ,  //机型  
min_month     number(2)     not null, //最少交费月数 列为第一条件
tran_site     varchar2(4)           , //交易点 列为第一条件
start_date    date          not null ,//开始时间
end_date      date                  , //结束时间
sub_fee       number(2)             , //送台费月数
com_disc      number(7,2)           , //台费折扣 <1为实折扣 =1不折扣 >1为本条促销共优惠了多少
                                      //台费
pager_disc    number(7,2)           , //机价折扣 解释类似com_disc
opr           number(8)             //操作员
);
ALTER TABLE open_set
        ADD (CONSTRAINT open_set_pk
                PRIMARY KEY (set_no) USING INDEX TABLESPACE indexes2
                      STORAGE (INITIAL 11016K NEXT 1378K
                         MINEXTENTS 1  MAXEXTENTS 121 PCTINCREASE 0));
//new table 
CREATE TABLE TMP_OPEN_SET(
cust_id   varchar2(15) not null,
set_no    varchar2(3)  not null,
sub_fee   number(2),
com_disc  number(7,2),
pager_disc number(7,2)
);

检索方法：
（1）select count(*) into :ln_count from open_set where 
     open_type='P' and service_plan='A11' and sysdate>=start_date
     and sysdate<=end_date and (tran_site='111' or tran_site='ALL')
     and (model_code='C' OR model_code='A'(all)) and 
     and MIN_MON =(SELECT MAX(MIN_MON) FROM open_set WHERE MIN_MON <= :sub_mon_disc);
（2）if ln_count=0 then
        select count(*) into :ln_count from open_set where 
        open_type='P' and service_flag='A11' and sysdate>=start_date
        and sysdate<=end_date and (tran_site='111' or tran_site='ALL')
        and (model_code='C' OR model_code='A'(all)) and 
        and MIN_MON =(SELECT MAX(MIN_MON) FROM open_set WHERE MIN_MON <= :sub_mon_disc);
        if ln_count>0 then
           insert into tmp_open_set
           (select cust_id,set_no,sub_fee,com_disc,pager_disc from open_set where 
            open_type='P' and service_flag='A11' and sysdate>=start_date
            and sysdate<=end_date and (tran_site='111' or tran_site='ALL')
            and (model_code='C' OR model_code='A'(all)) and 
            and MIN_MON =(SELECT MAX(MIN_MON) FROM open_set WHERE MIN_MON <= :sub_mon_disc));
        end if
     else
           insert into tmp_open_set
           (select cust_id,set_no,sub_fee,com_disc,pager_disc from open_set where 
            open_type='P' and service_plan='A11' and sysdate>=start_date
            and sysdate<=end_date and (tran_site='111' or tran_site='ALL')
            and (model_code='C' OR model_code='A'(all)) and 
            and MIN_MON =(SELECT MAX(MIN_MON) FROM open_set WHERE MIN_MON <= :sub_mon_disc));

     end if
     
