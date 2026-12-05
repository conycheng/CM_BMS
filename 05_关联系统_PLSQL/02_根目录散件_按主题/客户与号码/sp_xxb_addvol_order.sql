-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*DROP TABLE xxb_addvol_order;
CREATE TABLE xxb_addvol_order
( report_date   DATE              NOT NULL,
  company		 VARCHAR2(20)       NOT NULL,
  new_vol       NUMBER(10),
  lost_vol      NUMBER(10),
  reopen_vol    NUMBER(10),
  total			 NUMBER(10)
) tablespace report
storage (initial 256k next 256k
         minextents 1 maxextents 121 pctincrease 0);*/

/********************************************
* 全网各分公司增长量排名表
* sp_xxb_addvol_order
* create by daniel        1999.05.12
* modify by daniel        1999.09.03
* add tj bms'web_report   1999.09.03
* add hz+mz+hy            1999.09.17
* add sy and cs           1999.10.28
* add sy_dl,hr,xm by lily 1999.12.30
* modify hr+dq by lily 2000.01.19
*********************************************/

CREATE OR REPLACE PROCEDURE sp_xxb_addvol_order
(r_date	IN	VARCHAR2 DEFAULT TO_CHAR(sysdate-1,'yyyy.mm.dd'))
IS

ln_new_vol     	NUMBER(8);
ln_lost_vol     	NUMBER(8);
ln_reopen_vol	 	NUMBER(8);
ln_total				NUMBER(8);
ln_new_vol_temp  	NUMBER(8);
ln_lost_vol_temp 	NUMBER(8);
ln_reopen_vol_temp NUMBER(8);
ln_total_temp		NUMBER(8);
respcode				NUMBER;

BEGIN
   
   BEGIN
   	DELETE FROM xxb_addvol_order WHERE TO_CHAR(REPORT_DATE,'yyyy.mm.dd')=r_date;
   	COMMIT;
   END;

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 0;
      END;

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM sw_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;

	/*深圳+汕尾*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;
    
  	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'深圳',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);




                      
 BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM gz_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 2;
      END;
   
   if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'广州',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);


   BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM zs_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 3;
      END;

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM zh_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 4;
      END;

	/*中山=中山+珠海*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;
    
  	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'中山',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

    
   BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM fs_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 5;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'佛山',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
    
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM dg_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 6;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'东莞',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);


	BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM hz_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 7;
      END;


   BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM hy_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;

	/*惠州+河源*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;

	BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM mz_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 1;
      END;

	/*惠州+河源+梅州*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;
    
  	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'惠州',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	   
 BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM st_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 8;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'汕头',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM sd_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 9;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'顺德',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM sg_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 10;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'韶关',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM zj_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 11;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'湛江',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM jm_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 12;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'江门',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
 BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM qy_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 13;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'清远',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM bj_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 14;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'北京',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM sh_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 15;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'上海',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

 /* BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM th_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 16;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'天华',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
 
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM tz_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 17;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'台州',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);*/

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM nj_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 18;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'江苏',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM zg_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 19;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'浙江',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM jx_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 23;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'江西',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
	
  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM hk_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 21;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'香港',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

	BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM tj_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 22;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'天津',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);
 
	BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM cs_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 24;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'湖南',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);


   BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM sy_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 3;
      END;

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM dl_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 4;
      END;

	/*辽宁=辽宁+大连*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;
    
  	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'辽宁',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);

BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM xm_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 23;
      END;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'福建',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);


  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total
	FROM dq_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 20;
      END;

  BEGIN
	SELECT NVL(sum(new_vol),0),NVL(sum(lost_vol),0),NVL(sum(reopen_vol),0),
		NVL(sum(new_vol),0)-NVL(sum(lost_vol),0)+NVL(sum(reopen_vol),0)
	into ln_new_vol_temp,ln_lost_vol_temp,ln_reopen_vol_temp,ln_total_temp
	FROM hr_web_analy_vol_date
	WHERE TO_CHAR(report_date,'yyyy.mm.dd')=r_date;
  EXCEPTION
       WHEN OTHERS THEN
	   respcode := 23;
      END;

	/*黑龙江=哈尔滨+大庆*/
	ln_new_vol := ln_new_vol + ln_new_vol_temp;
	ln_lost_vol := ln_lost_vol + ln_lost_vol_temp;
	ln_reopen_vol := ln_reopen_vol + ln_reopen_vol_temp;
	ln_total := ln_total + ln_total_temp;

	if ln_new_vol = 0 then
		ln_new_vol :=null;
	end if;
	if ln_lost_vol = 0 then
		ln_lost_vol :=null;
	end if;
	if ln_reopen_vol = 0 then
		ln_reopen_vol :=null;
	end if;
	   
    INSERT INTO xxb_addvol_order
	( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
    VALUES
	( TO_DATE(r_date,'yyyy.mm.dd'),'黑龙江',ln_new_vol,ln_lost_vol,ln_reopen_vol,ln_total);



   COMMIT;
END;
/
show error
