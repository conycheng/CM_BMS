-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************
* 拷贝手机寻呼数据，从福建---深圳
* sp_smsc_copy
* create by kevin 2001.4.5
* modify by kevin 2001.5.12 copy data from shanghai 
*****************************************/

CREATE OR REPLACE PROCEDURE sp_smsc_copy
(ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS 
  ld_sysdate   date;
BEGIN
   SELECT to_date(ls_date,'yyyy.mm.dd') INTO ld_sysdate FROM DUAL;
   Delete from smsc_web_report where  report_date=ld_sysdate;
   commit;
   
   INSERT INTO smsc_web_report
   (Select * from smsc_web_report@xmlink Where report_date=ld_sysdate);
   INSERT INTO smsc_web_report
   (Select * from smsc_web_report@shlink Where report_date=ld_sysdate);
   INSERT INTO smsc_web_report
   (Select * from smsc_web_report@jxlink Where report_date=ld_sysdate);
   INSERT INTO smsc_web_report
   (Select * from smsc_web_report@njlink Where report_date=ld_sysdate);
   commit;
Exception WHEN OTHERS THEN
   ROLLBACK;   
END;
/
