-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BMS_VMS_ROAM_MODIFY
*    Created by: Robert  98.06.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_bms_vms_roam_modify (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(80);
ls_tel		VARCHAR2(8);
ls_stnid	VARCHAR2(4);
ls_pageno	VARCHAR2(7);

ls_bms_code	VARCHAR2(2);
ls_custid	VARCHAR2(12);
ls_ser_tranid	VARCHAR2(12);

ln_nolen	NUMBER;
ln_days		NUMBER;
ln_date		NUMBER;
ln_hour		NUMBER;
ln_temp		NUMBER;

ls_roameare	VARCHAR2(2);
ls_alarm	VARCHAR2(1);

ld_roamdate	DATE;

BEGIN
	
	ls_debug := 'Get tel error!!!';
	ls_tel := RTRIM(SUBSTR(ai_instring, 2, 8));
	ls_tel := LTRIM(ls_tel);
	ls_pageno := LTRIM(SUBSTR(ai_instring, 10, LENGTH(ai_instring) - 19 ));
	ln_nolen := LENGTH(ls_pageno) + 1;

	ls_debug := 'Select stn error!!!'||ls_tel || '.' || ls_pageno;

	BEGIN
		BEGIN
			SELECT STN_ID into ls_stnid FROM STN
			 WHERE TEL_NO = ls_tel AND STN_TYPE = 'V';
		EXCEPTION
		   WHEN NO_DATA_FOUND THEN
			SELECT STN_ID into ls_stnid FROM STN
			 WHERE TEL_NO = ls_tel;
		END;
	EXCEPTION
		WHEN OTHERS THEN
			ai_outstring := 'A0'; --总台错误；
			RETURN;
	END;

	ln_date := TO_NUMBER(RTRIM(SUBSTR(ai_instring, 9+ln_nolen, 2)));
	ln_hour := TO_NUMBER(NVL(RTRIM(SUBSTR(ai_instring, 11+ln_nolen, 2)),'0'));
	ln_days := TO_NUMBER(RTRIM(SUBSTR(ai_instring, 13+ln_nolen, 3)));
	ls_roameare := SUBSTR(ai_instring, 16+ln_nolen, 2);
	ls_alarm := SUBSTR(ai_instring, 18+ln_nolen, 1);

	select to_number(substr(to_char(sysdate,'yyyy.mm.dd'),9,2)) into ln_temp
	 from dual;
	IF ln_temp > ln_date	THEN
		SELECT TRUNC(ADD_MONTHS(SYSDATE,1),'MON') + ln_date - 1 + ln_hour/24
		  INTO ld_roamdate FROM DUAL;
	ELSE
		SELECT TRUNC(SYSDATE,'MON') + ln_date - 1 + ln_hour/24
		  INTO ld_roamdate FROM DUAL;
	END IF;

	ls_debug := 'Select Cust_id error!!!';
	SELECT CUST_ID into ls_custid FROM PAG_SER_DET
	 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno;

	ls_debug := 'Select bms_code error!!!';
	SELECT PARM_VAL into ls_bms_code FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
	ls_debug := 'Select ser_tran_id_seq error!!!';
	SELECT SER_TRAN_ID_SEQ.NEXTVAL into ls_ser_tranid FROM DUAL;
	ls_ser_tranid := ls_bms_code || ls_ser_tranid;

	ls_debug := 'Insert roam_reg error!!!'||ls_roameare||ls_alarm;
	INSERT INTO ROAM_REG  
		( STN_ID, PAGE_NO, STATUS, ACTION_CODE, SRC_AREA1,   
		 DEST_AREA1, OPR1, START_TIME1, RECO_TIME1, ROAM_ALARM, SER_TRAN_ID )  
	VALUES ( ls_stnid, ls_pageno, 'W', 'A', '03', ls_roameare, 'BMS',
		 ld_roamdate, ld_roamdate + ln_days, ls_alarm, ls_ser_tranid )  ;

	ls_debug := 'Insert ser_tran error!!!';
	INSERT INTO SER_TRAN 
		( SER_TRAN_ID, CUST_ID, SER_TYPE, TRAN_TYPE, TRAN_DATE,   
		  DESCRIPT, OPR, TRAN_SITE, FLAG)  
	VALUES ( ls_ser_tranid, ls_custid, 'P', '33', sysdate, 
		 '登记漫游', '999', '1ZL', 'Y');

	COMMIT;
	ai_outstring := 'A0'||ls_ser_tranid;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := 'A1'||ls_debug;
END;
/
show errors;
@v_roam;
show errors;