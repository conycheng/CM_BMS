-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_ACC_SIM_SALES
*    Created by:	Johnmen 2000.03.10
*    Last Updated:	Johnmen 2000.03.10
**********************************************/
CREATE OR REPLACE PROCEDURE sp_acc_sim_sales(
        v_b_date        IN      VARCHAR2,
        v_e_date        IN      VARCHAR2,        
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_model_code   VARCHAR2(15);
ln_total        NUMBER(7);
ls_tran_site    VARCHAR2(3);
ld_b_date	DATE;
ld_e_date	DATE;

	CURSOR c_total IS
        select substr(gsm_no,1,7),count(substr(gsm_no,1,7)),open_site from gsm_agent_cust
        where open_date>to_date(v_b_date,'yyyy.mm.dd')
        and open_date<to_date(v_e_date,'yyyy.mm.dd')
        group by substr(gsm_no,1,7),open_site;


BEGIN

	DELETE acc_report_temp where model_type = 'S';
	COMMIT;
	OPEN c_total;
	LOOP
	   FETCH c_total into ls_model_code,ln_total,ls_tran_site;
	   EXIT WHEN c_total%NOTFOUND;

	   /* Insert acc_report_temp*/
	   ls_debug := 'Insert Into acc_report_temp Error!!!';
	   Insert Into acc_report_temp values
	   (ls_model_code,'S',ls_tran_site,ln_total);
	   commit;

	END LOOP;
	CLOSE c_total;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/