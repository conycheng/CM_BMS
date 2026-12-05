-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************
* 生成手机寻呼数据
* sp_smsc_report
* create by kevin 2001.5.12
* modify by 
*****************************************/

/*
CREATE TABLE smsc_web_report (
 COM_NAME                       VARCHAR2(20)   NOT NULL,
 REPORT_DATE                      DATE    NOT NULL,
 USER_NUM                                 NUMBER(7),
 PAGER_OUT                                NUMBER(7),
 NEW_IN                                   NUMBER(7),
 USER_LOSS                                NUMBER(7),
 NEW_ADD                                  NUMBER(7),
 PROVINCE                                 VARCHAR2(10)
);
*/


CREATE OR REPLACE PROCEDURE sp_smsc_report
(ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))

IS
   ld_sysdate   date;
   
   ln_usernum   number;
   ln_pagerout  number;
   
   ln_userloss  number;
   ln_newadd    number;
   ln_otherin   number;
   ln_realadd     number;
   
BEGIN
   
   SELECT to_date(ls_date,'yyyy.mm.dd') INTO ld_sysdate FROM DUAL;
   Delete from smsc_web_report where report_date=ld_sysdate;
   commit;
   
   Select count(*) Into ln_usernum  From smsc_cust where open_date<ld_sysdate+1 ;
   
   Select count(*) Into ln_newadd From smsc_cust where  trunc(open_date)=trunc(ld_sysdate) ;--新增客户
   Select count(distinct gsm_No) Into ln_pagerout From smsc_tran 
   where tran_type='07' and flag='Y' and trunc(tran_date)=trunc(ld_sysdate) ;   --老客户转手机寻呼
   --Select count(distinct gsm_No) Into ln_userloss From smsc_tran 
   --where tran_type='08' and flag='Y' and trunc(tran_date)=trunc(ld_sysdate);   --流失客户量
   Select count(distinct gsm_No) Into ln_userloss From old_smsc_cust
   where  trunc(stop_date)=trunc(ld_sysdate);   --流失客户量
   
   ln_otherin := ln_newadd - ln_pagerout;
   ln_realadd := ln_newadd - ln_userloss;
   
   
   INSERT INTO smsc_web_report (com_name,report_date,user_num,pager_out,new_in,user_loss,new_add,province)
   Values('江苏',ld_sysdate,ln_usernum,ln_pagerout,ln_otherin,ln_userloss,ln_realadd,'江苏');
   commit;

Exception WHEN OTHERS THEN
   ROLLBACK;   
END;
/
