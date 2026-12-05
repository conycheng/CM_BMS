-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_web_act_vol (
          respcode out number ) is
       
lv_service_plan    VARCHAR2(30);
lv_plan            VARCHAR2(60);
ln_c_vol           NUMBER(8,0);
ln_d_vol           NUMBER(8,0);
ln_vol             NUMBER(8,0);

CURSOR c1 IS 
select distinct service_plan from pag_ser;

BEGIN

delete from t_web_act_vol where report_date=trunc(sysdate-1);

OPEN c1;
LOOP
   FETCH c1 INTO lv_service_plan;
   EXIT WHEN c1%NOTFOUND;
   
    BEGIN
      select descript into lv_plan from service_plan
      where service_plan=lv_service_plan;
    
    EXCEPTION
      when others then
        respcode := 1;
    END;

    BEGIN
      select nvl(count(distinct ps.cust_id),0) into ln_c_vol
      from pag_ser ps,pager p,pager_model pm,pag_ser_det psd
      where ps.serial_no=p.serial_no and
            p.model_code=pm.model_code and
            ps.cust_id=psd.cust_id and
            ps.service_plan=lv_service_plan and
            psd.status<>'L' and
            pm.pager_class='C';
     
    EXCEPTION
      WHEN OTHERS THEN
        respcode := 2;
    END;
      
    BEGIN 
      select nvl(count(distinct ps.cust_id),0) into ln_d_vol
      from pag_ser ps,pager p,pager_model pm,pag_ser_det psd
      where ps.serial_no=p.serial_no and
            p.model_code=pm.model_code and
            ps.cust_id=psd.cust_id and
            ps.service_plan=lv_service_plan and
            psd.status<>'L' and
            pm.pager_class='D';

    EXCEPTION
      WHEN OTHERS THEN
        respcode := 3;
    END;

      ln_vol := ln_c_vol + ln_d_vol;


   INSERT INTO t_web_act_vol VALUES (
          sysdate-1,
          lv_plan,
          ln_c_vol,
          ln_d_vol,
          ln_vol 
   );

   ln_c_vol := 0;
   ln_d_vol :=0;
   ln_vol := 0;

END LOOP;
close c1;
commit;

EXCEPTION
   WHEN OTHERS THEN 
     respcode := 4;
      
END;
/