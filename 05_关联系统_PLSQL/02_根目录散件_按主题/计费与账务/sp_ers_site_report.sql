-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--   create by kevin 99.4.14 for ers

CREATE OR REPLACE PROCEDURE sp_ers_site_report
(v_type        IN   VARCHAR2,
 v_month       IN   VARCHAR2,
 v_bms_code    IN   VARCHAR2,
 v_code        OUT  NUMBER,
 v_desc        OUT  VARCHAR2)
 IS 
   ln_num1     number(5);
   ln_num2     number(5);
   ln_num3     number(5);
   ln_fee1     number(7,2);
   ln_fee2     number(7,2);
   ln_fee3     number(7,2);
   ln_fee4     number(7,2);
   ln_fee5     number(7,2);
   ls_type     varchar2(1);
   ls_desc     varchar2(100);
   
 BEGIN
   ls_type :=v_type;
   if ls_type='P' then      
      ls_desc :='select count(work_no) 1 error';
      select count(work_no) into ln_num1 from ers_repair
      where repair_type='P' and repair_class='1' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 1';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'带机入台数',ln_num1,null,v_bms_code,v_month,'01','A');
      
      ls_desc :='select count(work_no) 2 error';
      select count(work_no) into ln_num2 from ers_repair
      where repair_type='P' and repair_class<>'1' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 2';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'维修量(台)',ln_num2,null,v_bms_code,v_month,'02','A');
      
      ls_desc :='select count(work_no) 3 error';
      select count(work_no) into ln_num3 from ers_repair
      where repair_type='P' and repair_flag='Y' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 3';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'bp机维保维修量',ln_num3,null,v_bms_code,v_month,'03','A');
      
      select sum(amount) into ln_fee1 from ers_repair e,ers_receipt r
      where e.work_no=r.work_no and 
      repair_type='P' and repair_class='1' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date < ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1); 
      ls_desc :='insert into ers_site_repair error 4';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'带机入台数收入',null,ln_fee1,v_bms_code,v_month,'04','A');
      
      select sum(fee) into ln_fee2 from ers_repair e,ers_receipt_det r
      where e.work_no=r.work_no and 
      repair_type='P' and repair_class<>'1'  
      and r.fee_type<>'03'    and   
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1); 
      ls_desc :='insert into ers_site_repair error 5';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'维修收入',null,ln_fee2,v_bms_code,v_month,'05','A');
      
      select sum(fee) into ln_fee3 from ers_repair e,ers_receipt_det t
      where e.work_no=t.work_no and fee_type='01'    
      and repair_type='P' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);
      ls_desc :='insert into ers_site_repair error 6';
       insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'BP机零配件消耗(元)',null,ln_fee3,v_bms_code,v_month,'06','A');
     
      select sum(fee) into ln_fee4 from ers_repair e,ers_receipt_det t
      where e.work_no=t.work_no and fee_type='03'    
      and repair_type='P' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);
      ls_desc :='insert into ers_site_repair error 7';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'其它收入',null,ln_fee4,v_bms_code,v_month,'07','A');
      
      ln_fee5 :=(ln_fee3/(ln_fee1 + ln_fee2)) * 100;
      ls_desc :='insert into ers_site_repair error 8';
      insert into ers_site_repair(repair_type,item,num,amount,rate,repair_site,report_date,flag,type)
      values(ls_type,'BP机配件消耗/维修收入(%)',null,null,ln_fee5,v_bms_code,v_month,'08','A');
           

   end if;
   commit;
   v_code :=0;
   v_desc :='ok';
 EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
   v_code := -1 ;
   v_desc :=ls_desc || SQLERRM;   
 END;
/
