-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************
* 检查1258数据，如果没有重新生成1258数据
* 只生成流失量和净增量数据，且必须先有客户量和新增量数据
* sp_1258_chk
* create by daniel 2000.7.6
* modify by daniel 2000.9.1
*****************************************/

CREATE OR REPLACE PROCEDURE sp_1258_chk
 (ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS

ld_sysdate	date;

ln_act_vol	number(10);
ln_add_vol	number(10);
ln_lost_vol	number(10);
ln_net_vol	number(10);

ls_com_id	varchar2(5);
ls_company	varchar2(60);

CURSOR c_vol IS

  	SELECT com_id,company FROM sms_com_area;

BEGIN
	
	select to_date(ls_date,'yyyy.mm.dd') into ld_sysdate from dual;

	delete from sms_lost_vol where report_date = ld_sysdate;
	commit;

	delete from sms_net_vol where report_date = ld_sysdate;
	commit;

	OPEN c_vol;
	LOOP
	FETCH c_vol INTO ls_com_id,ls_company;
	EXIT WHEN c_vol%NOTFOUND;
			
			SELECT count(distinct gsm_no) INTO ln_lost_vol
			FROM sms_cust_cancel
			WHERE com_id = ls_com_id and
					end_date >= trunc(ld_sysdate-1) and
					end_date <= trunc(ld_sysdate);

			INSERT INTO sms_lost_vol
			(report_date,com_id,descript,total)
			VALUES
			(ld_sysdate,ls_com_id,ls_company,ln_lost_vol);
			commit;
	
			SELECT nvl(sum(total),0) INTO ln_add_vol
			FROM sms_add_vol
			WHERE report_date = ld_sysdate and
					com_id = ls_com_id;

			ln_net_vol := ln_add_vol - ln_lost_vol;

			INSERT INTO sms_net_vol
			(report_date,com_id,descript,total)
			VALUES
			(ld_sysdate,ls_com_id,ls_company,ln_net_vol);
			commit;

	END LOOP;
	CLOSE c_vol;
	
	/*		
	delete from sms_stat_vol where report_date = ld_sysdate;
	commit;

	OPEN c_vol;
	LOOP
		FETCH c_vol INTO ls_com_id,ls_company;
		 EXIT WHEN c_vol%NOTFOUND;
			
			SELECT nvl(sum(total),0) INTO ln_act_vol
			FROM sms_stat_vol
			WHERE report_date = (ld_sysdate -1) and
					com_id = ls_com_id;

			SELECT nvl(sum(total),0) INTO ln_net_vol
			FROM sms_net_vol
			WHERE report_date = ld_sysdate and
					com_id = ls_com_id;

			ln_act_vol := ln_act_vol + ln_net_vol;

			INSERT INTO sms_stat_vol
			(report_date,com_id,descript,total)
			VALUES (ld_sysdate,ls_com_id,ls_company,ln_act_vol);
			COMMIT;

		END LOOP;
	CLOSE c_vol;
*/			

EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  return;
END;
/
show errors
