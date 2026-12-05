-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ACC_PRODUCT_SALES_NEW
*    Created by:	Johnmen 2000.04.05
*    Last Updated:	Johnmen 2000.04.05
**********************************************/
CREATE OR REPLACE PROCEDURE sp_acc_product_sales_new(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,
        v_pcom_id       IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	    VARCHAR2(100);
ls_model_code       VARCHAR2(15);
ls_model_code_red   VARCHAR2(15);
ln_total            NUMBER(7);
ln_total_red        NUMBER(7);
ls_tran_site        VARCHAR2(3);
ls_tran_site_red    VARCHAR2(3);
ln_out_price        NUMBER(9,2);
ln_out_price_red    NUMBER(9,2);
ld_b_date	    DATE;
ld_e_date	    DATE;
ln_total_old        NUMBER(7);
ln_total_new        NUMBER(7);
ls_flag             VARCHAR2(1);

	CURSOR c_total IS
        select model_code,location,nvl(qty,1),nvl(out_price,0)
        from sto_acc_tran
        where tran_date>to_date(v_b_date,'yyyy.mm.dd')
        and tran_date<to_date(v_e_date,'yyyy.mm.dd')
        and model_code in (select model_code from acc_model where pcom_id = v_pcom_id)
        and (sub_tran_type='41' or sub_tran_type='50')
        and flag = 'C'
        order by model_code,location;
        
        CURSOR c_reduce IS
        select model_code,location,nvl(qty,1),nvl(out_price,0)
        from sto_acc_tran
        where tran_date>to_date(v_b_date,'yyyy.mm.dd')
        and tran_date<to_date(v_e_date,'yyyy.mm.dd')
        and model_code in (select model_code from acc_model where pcom_id = v_pcom_id)
        and (sub_tran_type='4B')
        and flag = 'C'
        order by model_code,location;
        
BEGIN
        ls_debug := 'Delete from acc_report_temp False!';
	DELETE acc_report_sales_temp where model_type = 'A';
	COMMIT;
        
        ls_debug := 'Open c_total False!';	
	OPEN c_total;
	LOOP
	   ls_tran_site := '';
           ls_model_code := '';
           ls_flag := 'N';
           ln_total := 0;
      
	   ls_debug := 'Fetch c_total False!';	
	   FETCH c_total into ls_model_code,ls_tran_site,ln_total,ln_out_price;
	   EXIT WHEN c_total%NOTFOUND;

           ls_debug := 'Select total into ln_total_old False!';
           begin
              select nvl(total,1) into ln_total_old from acc_report_sales_temp
              where model_code = ls_model_code and tran_site = ls_tran_site and 
                    model_type = 'A' and sin_price = ln_out_price;
              ln_total_new := ln_total_old + ln_total;
              ls_flag := 'Y';              
           exception WHEN OTHERS THEN
              ls_flag := 'N';
              ln_total_old := 0;
           end;
           
           if ls_flag = 'Y' then   
              /*Update acc_report_sales_temp*/
              ls_debug := 'Update acc_report_sales_temp False!-first';
              Update acc_report_sales_temp 
              Set total = ln_total_new
              where model_code = ls_model_code and tran_site = ls_tran_site and 
                    model_type = 'A' and sin_price = ln_out_price;
              commit;
           else
              ls_debug := 'Insert into acc_report_sales_temp False!-first';
              /*Insert into acc_report_sales_temp*/
              Insert into acc_report_sales_temp
              values(ls_model_code,'A',ls_tran_site,ln_out_price,ln_total);
              commit;
           end if;

	END LOOP;
	CLOSE c_total;
	
	ls_debug := 'Open c_reduce False!';
        open c_reduce;
        loop
	   ls_tran_site_red := '';
           ls_model_code_red := '';
           ls_flag := 'N';
           ln_total_red := 0;
                   
           ls_debug := 'Fetch c_reduce False!';
           fetch c_reduce into ls_model_code_red,ls_tran_site_red,ln_total_red,ln_out_price_red;
           exit when c_reduce%notfound;
           
           ls_debug := 'Select total into ln_total_old False!';
           begin
              select total into ln_total_old from acc_report_sales_temp
              where model_code = ls_model_code_red and 
                    tran_site = ls_tran_site_red and 
                    sin_price = ln_out_price_red and
                    model_type = 'A';
              ls_flag := 'Y';
           exception WHEN OTHERS THEN
              ln_total_old := 0;
              ls_flag := 'N';
           end;

           ln_total_new := ln_total_old - ln_total_red; 
                         
           if ls_flag = 'Y' then   
              /*Update acc_report_sales_temp*/
              ls_debug := 'Update acc_report_sales_temp False!-second';
              Update acc_report_sales_temp 
              Set total = ln_total_new
              where model_code = ls_model_code_red and 
                    tran_site = ls_tran_site_red and 
                    sin_price = ln_out_price_red and
                    model_type = 'A';
              commit;
           else
              ls_debug := 'Insert into acc_report_temp False!-second';
              /*Insert into acc_report_sales_temp*/
              Insert into acc_report_sales_temp
              values(ls_model_code_red,'A',ls_tran_site_red,ln_out_price_red,ln_total_new);
              commit;
           end if;
           
        end loop;
        close c_reduce;

 	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/