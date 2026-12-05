-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--1258用户量给管理人员
--kevin create 2000.6.7
CREATE OR REPLACE PROCEDURE sp_send1258_tomanager
IS 
  ls_actqty  varchar2(50);
  ls_addqty  varchar2(50);
  ls_lossqty varchar2(50);
  ls_netqty  varchar2(50);
  ls_qty     varchar2(100);
  ls_text varchar2(100);
  ln_code number;
BEGIN
  Select to_char(sum(act_vol),'9999999'),
         to_char(sum(add_vol),'999999'),
         to_char(sum(lost_vol),'99999'),
         to_char(sum(net_vol),'999999')
           Into ls_actqty,ls_addqty,ls_lossqty,ls_netqty
  From sms_all_gather Where trunc(report_date)=trunc(sysdate -1);
  ls_qty :='1258客户量'||ls_actqty||' 新增量'||ls_addqty||' 流失量'||ls_lossqty||' 净增量'||ls_netqty;
  post_tran('C','L','1393021670','NOWAIT',ls_qty,' ',ls_text,ln_code);
  post_tran('C','L','1362610123','NOWAIT',ls_qty,' ',ls_text,ln_code);
  post_tran('C','L','1389899186','NOWAIT',ls_qty,' ',ls_text,ln_code);
  post_tran('C','L','1389898632','NOWAIT',ls_qty,' ',ls_text,ln_code);
  

END;
/