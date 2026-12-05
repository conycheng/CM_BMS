-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*********************************************
* 1258客户流失分析
* sp_cust_lost_1258
* Create by : zhy	2000.08.31
*********************************************/

CREATE OR REPLACE PROCEDURE sp_cust_lost_1258 is 
/* 1258客户流失 */ 
  com_descript VARCHAR2(30); 
  lost_com_id   VARCHAR2(10); 
  ad_rep_date   DATE; 
  lost_cust_1   NUMBER(20); 
  lost_cust_3   NUMBER(20); 
  lost_cust_6   NUMBER(20); 
  lost_cust_9   NUMBER(20); 
  lost_cust_12  NUMBER(20); 
  lost_cust_24  NUMBER(20); 
  lost_cust_36  NUMBER(20); 
  lost_cust_48  NUMBER(20); 
  lost_cust     NUMBER(20); 
CURSOR c_company IS 
       SELECT com_id,descript FROM sms_company; 
BEGIN 
 
/* 取出所有的公司代码 */ 
OPEN c_company; 
loop 
FETCH c_company INTO lost_com_id,com_descript; 
EXIT WHEN c_company%NOTFOUND; 
 
/* 取出3个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_1 FROM sms_cust_cancel WHERE (end_date - start_date)<=90  
         AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出3-6个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_3 FROM sms_cust_cancel WHERE (end_date - start_date)>90 
         AND (end_date - start_date)<=180 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出6-9个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_6 FROM sms_cust_cancel WHERE (end_date - start_date)>180 
         AND (end_date - start_date)<=270 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出9-12个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_9 FROM sms_cust_cancel WHERE (end_date - start_date)>270 
         AND (end_date - start_date)<=360 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出12-24个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_12 FROM sms_cust_cancel WHERE (end_date - start_date)>360 
         AND (end_date - start_date)<=720 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出24-36个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_24 FROM sms_cust_cancel WHERE (end_date - start_date)>720 
         AND (end_date - start_date)<=1080 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 取出36-48个月内流失数据 */ 
  SELECT count(*) INTO lost_cust_36 FROM sms_cust_cancel WHERE (end_date - start_date)>1080 
         AND (end_date - start_date)<=1440 AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1);  
 
/* 取出48个月以上流失数据 */ 
  SELECT count(*) into lost_cust_48 FROM sms_cust_cancel WHERE (end_date - start_date)>1440 
         AND com_id=lost_com_id AND trunc(end_date)=trunc(sysdate-1); 
 
/* 计算流失数量总数 */ 
  lost_cust:=lost_cust_1+lost_cust_3+lost_cust_6+lost_cust_9+lost_cust_12+lost_cust_24+lost_cust_36+lost_cust_48; 
 
/* 把结果插入到临时表里面 */ 
  INSERT INTO sms_cust_lost  
         VALUES(trunc(sysdate-1), 
                lost_cust, 
                lost_cust_1, 
                lost_cust_3, 
                lost_cust_6, 
                lost_cust_9, 
                lost_cust_12, 
                lost_cust_24, 
                lost_cust_36, 
                lost_cust_48, 
                com_descript); 
    
  commit; 
end loop; 
close c_company; 
END;
/
show errors
