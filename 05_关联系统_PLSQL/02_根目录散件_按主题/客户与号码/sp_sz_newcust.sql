-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--深圳区域公司龙虎榜
--create by kevin 2000.3.23
--last modify :

CREATE OR REPLACE PROCEDURE sp_sz_newcust
(r_date	IN	VARCHAR2 DEFAULT TO_CHAR(sysdate-1,'yyyy.mm.dd'))
IS
ln_new_vol     	NUMBER(8);
ln_lost_vol     	NUMBER(8);
ln_reopen_vol	 	NUMBER(8);
ln_total				NUMBER(8);
respcode				NUMBER;
BEGIN
   BEGIN
   	DELETE FROM sz_newcust WHERE TO_CHAR(REPORT_DATE,'yyyy.mm.dd')=r_date;
   	COMMIT;
   END;
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;    --深圳
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 0;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'深圳',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM sw_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;  /*汕尾*/
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'汕尾',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM st_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;    --汕头
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 0;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'汕头',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM hz_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;  /*惠州*/
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'惠州',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM hy_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;  /*河源*/
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'河源',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM mz_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;  /*梅州*/
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'梅州',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM xm_web_analy_vol_date@dwlink
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;  /*福建*/
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;
    INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'福建',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
respcode :=0;
commit;
EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
END;
