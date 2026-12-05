-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_1258_web
 (ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS

ld_sysdate	date;

ls_com_id	varchar2(5);
ls_descript	varchar2(60);

ln_temp1		number(10);
ln_temp2		number(10);
ln_temp3		number(10);
ln_temp4		number(10);

CURSOR c_cust IS

	SELECT report_date,com_id,descript,total 
	FROM sms_stat_vol
	WHERE report_date <= ld_sysdate and
			report_date >= ld_sysdate-1;

BEGIN
        SELECT to_date(ls_date,'yyyy.mm.dd') INTO ld_sysdate FROM DUAL;
        Open c_cust;
        Loop
           Fetch c_cust into ld_sysdate,ls_com_id,ls_descript,ln_temp1;
           EXIT WHEN C_CUST%NOTFOUND;
           select total into ln_temp2 from sms_add_vol where
           report_date=ld_sysdate and com_id=ls_com_id; --新增
           
           select total into ln_temp3 from sms_net_vol where
           report_date=ld_sysdate and com_id=ls_com_id; --净增

           select total into ln_temp4 from sms_lost_vol where
           report_date=ld_sysdate and com_id=ls_com_id; --流失
           
           insert into sms_all_gather values(ld_sysdate,ls_com_id,
           ls_descript,ln_temp1,ln_temp2,ln_temp4,ln_temp3);
           

	END LOOP;
	commit;
	CLOSE c_cust;
	
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  return;
END;
/
