-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--   create by kevin 99.4.14 for ers

CREATE OR REPLACE PROCEDURE sp_ers_site_data
(v_type        IN   VARCHAR2,
 v_month       IN   VARCHAR2,
 v_bms_code    IN   VARCHAR2,
 v_code        OUT  NUMBER,
 v_desc        OUT  VARCHAR2)
 IS 
   ln_num1     number(5);
   ln_num2     number(5);
   ln_num3     number(5);
   ln_fee1     number(7,4);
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
      values(ls_type,'带机入台数',ln_num1,null,v_bms_code,v_month,'01','B');
      
      ls_desc :='select count(work_no) 2 error';
      select count(work_no) into ln_num2 from ers_repair
      where repair_type='P' and repair_class<>'1' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 2';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'维修量(台)',ln_num2,null,v_bms_code,v_month,'02','B');
      
      ls_desc :='select count(work_no) 3 error';
      select count(work_no) into ln_num3 from ers_repair
      where repair_type='P' and repair_again='1' and           --拒收
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 3';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'QC拒收量',ln_num3,null,v_bms_code,v_month,'03','B');
      
      ln_fee1 :=(ln_num3/ln_num2)*100;
      insert into ers_site_repair(repair_type,item,num,rate,repair_site,report_date,flag,type)
      values(ls_type,'QC拒收率',null,ln_fee1,v_bms_code,v_month,'04','B');
      
      ls_desc :='select count(work_no) 2 error';
      select count(work_no) into ln_num3 from ers_repair
      where repair_type='P' and repair_style1='2' and 
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 2';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'外部返修',ln_num3,null,v_bms_code,v_month,'05','B');
      
      ln_fee1 :=(ln_num3/ln_num2)*100;
      insert into ers_site_repair(repair_type,item,num,rate,repair_site,report_date,flag,type)
      values(ls_type,'外部返修率',null,ln_fee1,v_bms_code,v_month,'06','B');

      ls_desc :='select count(work_no) 2 error';
      select count(work_no) into ln_num3 from ers_repair
      where repair_type='P' and repair_again='3' and        --延时出机
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 2';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'留修机延时出机量',ln_num3,null,v_bms_code,v_month,'07','B');
            
      ln_fee1 :=(ln_num3/ln_num2)*100;
      insert into ers_site_repair(repair_type,item,num,rate,repair_site,report_date,flag,type)
      values(ls_type,'延时出机率',null,ln_fee1,v_bms_code,v_month,'08','B');
  
      ls_desc :='select count(work_no) 2 error';
      select count(work_no) into ln_num3 from ers_repair
      where repair_type='P' and repair_result='01' and        --未修复
      repair_date>=to_date(v_month,'yyyy.mm.dd') and
      repair_date<ADD_MONTHS(TO_DATE(v_month,'yyyy.mm.dd'),1);  
      ls_desc :='insert into ers_site_repair error 2';
      insert into ers_site_repair(repair_type,item,num,amount,repair_site,report_date,flag,type)
      values(ls_type,'未修复数量',ln_num3,null,v_bms_code,v_month,'09','B');
            
      ln_fee1 :=(ln_num3/ln_num2)*100;
      insert into ers_site_repair(repair_type,item,num,rate,repair_site,report_date,flag,type)
      values(ls_type,'延时出机率',null,ln_fee1,v_bms_code,v_month,'10','B');
  
            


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
