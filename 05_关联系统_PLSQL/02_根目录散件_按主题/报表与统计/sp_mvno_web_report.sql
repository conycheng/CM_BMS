-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_mvno_web_report
(ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS
   ld_sysdate   date;
   ls_comname   varchar2(10);
   ls_comid     varchar2(2);
   ln_self_sale1   number;
   ln_self_sale2   number;
   ln_dx_sale1     number;
   ln_dx_sale2     number;
   ln_zx_sale1     number;
   ln_zx_sale2     number;
   ln_gn_sale1     number;
   ln_gn_sale2     number;
   ln_active_num   number;
   ln_sale_amount  number(7,2);
   ln_stop_num     number;
   ln_sum50        number;
   ln_sum100       number;
   
   CURSOR c_sales IS
      select com_id,self_sale1,dx_sale1,zx_sale1,gn_sale1,self_sale2,dx_sale2,zx_sale2,gn_sale2
      from mvno_sale_input where in_date=ls_date;
      
BEGIN
   
   Delete from mvno_web_report where report_date=ls_date;
   commit;
   
   
   OPEN c_sales;
   LOOP
   FETCH c_sales INTO ls_comid,ln_self_sale1,ln_dx_sale1,ln_zx_sale1,ln_gn_sale1,ln_self_sale2,ln_dx_sale2,ln_zx_sale2,ln_gn_sale2;
   EXIT WHEN c_sales%NOTFOUND;
      select name into ls_comname from mvno_company where com_id=ls_comid;
      ln_sum50 :=ln_self_sale1 + ln_dx_sale1 + ln_zx_sale1 + ln_gn_sale1;
      ln_sum100 :=ln_self_sale2 + ln_dx_sale2 + ln_zx_sale2 + ln_gn_sale2;
      ln_sale_amount := ln_sum50 * 50 + ln_sum100 * 100;
    
   INSERT INTO mvno_web_report (report_date,com_name,self_sale1,dx_sale1,zx_sale1,gn_sale1,
        number_50,self_sale2,dx_sale2,zx_sale2,gn_sale2,
        number_100,sale_amount,active_num,stop_num)
   Values(ls_date,ls_comname,ln_self_sale1,ln_dx_sale1,ln_zx_sale1,
          ln_gn_sale1,ln_sum50,ln_self_sale2,ln_dx_sale2,ln_zx_sale2,
          ln_gn_sale2,ln_sum100,ln_sale_amount,0,0);
   commit;
   END LOOP;
   CLOSE c_sales;
Exception WHEN OTHERS THEN
   ROLLBACK;   
END;
/
