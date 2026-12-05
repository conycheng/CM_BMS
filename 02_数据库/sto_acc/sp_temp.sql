-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_temp(
        ai_respcode OUT NUMBER,
        as_resptext OUT VARCHAR2
) IS

ls_debug    VARCHAR2(100);
ls_b_date   VARCHAR2(10);
ls_e_date   VARCHAR2(10);
ls_site     VARCHAR2(3);
-- v_respcode  NUMBER;
-- v_resptext  VARCHAR2(100);
ln_qty              NUMBER;
ln_amount           NUMBER(12,2);
ls_tran_type        VARCHAR2(2);
ls_fee_type         VARCHAR2(15);
ld_date             DATE;
ls_sale_way         VARCHAR2(2);
ls_code_type        VARCHAR2(1); 
  
Cursor c_report_company is
    Select report_date,code,code_type,sale_way,sum(qty),sum(amount)
    from report_date
    where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
          report_date < to_date(ls_e_date,'yyyy.mm.dd')
    group by report_date,code,code_type,sale_way
    order by report_date,code,code_type,sale_way;
  
BEGIN
   ls_b_date := '2000.10.01';
   ls_e_date := '2000.10.24';
 
   delete from report_date_company
   where report_date >= to_date(ls_b_date,'yyyy.mm.dd') and
         report_date < to_date(ls_e_date,'yyyy.mm.dd') and
         company = 'GZ';
   commit;
 
   --²åÈëreport_date_company±í
   ls_debug := 'Open c_report_company False!';
   open c_report_company;
   loop
      ls_fee_type := '';
      ls_code_type := '';
      ls_tran_type := '';
      ln_qty := 0;
      ln_amount := 0;
      
      ls_debug := 'Fetch c_report_company False!';
      FETCH c_report_company into ld_date,ls_fee_type,ls_code_type,ls_tran_type,ln_qty,ln_amount;
      EXIT WHEN c_report_company%NOTFOUND;      
      
      if ls_fee_type != '' or ls_fee_type is not null then
         insert into report_date_company values
         (ld_date,ls_fee_type,ls_code_type,ln_qty,ln_amount,ls_tran_type,'GZ');
         commit;
      end if;
   end loop; 
   close c_report_company;
   
   ai_respcode := 0;
   as_resptext := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
   