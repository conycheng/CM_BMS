-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ACC_PRODUCT_STO
*    Created by:	Johnmen 2000.09.16
*    Last Updated:	Johnmen 2000.09.16
**********************************************/
CREATE OR REPLACE PROCEDURE sp_acc_product_sto(
        v_pcom_id       IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	     VARCHAR2(100);
ls_model_code        VARCHAR2(15);
ls_model_code_serial VARCHAR2(15);
ln_total             NUMBER(7);
ln_total_serial      NUMBER(7);
ls_tran_site         VARCHAR2(3);
ls_tran_site_serial  VARCHAR2(3);

	CURSOR c_total IS
        select model_code,location,sum(qty)
        from acc_sto_mas
        where model_code in (select model_code from acc_model where pcom_id = v_pcom_id) or
              v_pcom_id = 'ALL'
        group by model_code,location
        order by model_code,location;
        
        CURSOR c_total_serial IS
        select model_code,location,count(serial_no)
        from acc_sto_serial
        where status = 'A' and
              (model_code in (select model_code from acc_model where pcom_id = v_pcom_id) or
              v_pcom_id = 'ALL')
        group by model_code,location
        order by model_code,location;
        
BEGIN
        ls_debug := 'Delete from acc_report_temp False!';
	DELETE acc_report_temp where model_type = 'B';
	COMMIT;
        
        ls_debug := 'Open c_total False!';	
	OPEN c_total;
	LOOP
	   ls_tran_site := '';
           ls_model_code := '';
           ln_total := 0;
      
	   ls_debug := 'Fetch c_total False!';	
	   FETCH c_total into ls_model_code,ls_tran_site,ln_total;
	   EXIT WHEN c_total%NOTFOUND;

           if ln_total > 0 then
              ls_debug := 'Insert into acc_report_temp False!-first';
              /*Insert into acc_report_temp*/
              Insert into acc_report_temp
              values(ls_model_code,'B',ls_tran_site,ln_total);
              commit;
           end if;
	END LOOP;
	CLOSE c_total;
	
	ls_debug := 'Open c_total_serial False!';
        open c_total_serial;
        loop
	   ls_tran_site_serial := '';
           ls_model_code_serial := '';
           ln_total_serial := 0;
                   
           ls_debug := 'Fetch c_serial False!';
           fetch c_total_serial into ls_model_code_serial,ls_tran_site_serial,ln_total_serial;
           exit when c_total_serial%notfound;
           
           if ln_total_serial > 0 then
              ls_debug := 'Insert into acc_report_temp False!-second';
              /*Insert into acc_report_temp*/
              Insert into acc_report_temp
              values(ls_model_code_serial,'B',ls_tran_site_serial,ln_total_serial);
              commit;
           end if;
        end loop;
        close c_total_serial;

 	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/