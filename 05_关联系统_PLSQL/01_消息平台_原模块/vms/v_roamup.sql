-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BMS_VMS_ROAM_UPDATE
*    Created by: Robert  98.06.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_bms_vms_roam_update (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_tel		VARCHAR2(8);
ls_stnid	VARCHAR2(4);
ls_pageno	VARCHAR2(7);
ls_status	VARCHAR2(1);

ls_bms_code	VARCHAR2(2);
ls_custid	VARCHAR2(12);
ls_ser_tranid	VARCHAR2(12);

BEGIN

	ls_tel := RTRIM(SUBSTR(ai_instring, 2, 8));
	ls_tel := LTRIM(ls_tel);
	ls_pageno := LTRIM(SUBSTR(ai_instring, 10, LENGTH(ai_instring) - 9 ));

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

	SELECT STATUS INTO ls_status FROM ROAM_REG
	 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno AND
		STATUS NOT IN ('E','C');
	IF ls_status = 'W'	THEN
		UPDATE ROAM_REG SET STATUS = 'C' 
		 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno AND
			STATUS = 'W';
	ELSIF ls_status = 'R'	THEN
		UPDATE ROAM_REG SET RECO_TIME1 = SYSDATE 
		 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno AND
			STATUS = 'R';
	END IF;

	SELECT CUST_ID into ls_custid FROM PAG_SER_DET
	 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno;

	SELECT PARM_VAL into ls_bms_code FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
	SELECT SER_TRAN_ID_SEQ.NEXTVAL into ls_ser_tranid FROM DUAL;
	ls_ser_tranid := ls_bms_code || ls_ser_tranid;
	INSERT INTO SER_TRAN 
		( SER_TRAN_ID, CUST_ID, SER_TYPE, TRAN_TYPE, TRAN_DATE,   
		  DESCRIPT, OPR, TRAN_SITE, FLAG)  
	VALUES ( ls_ser_tranid, ls_custid, 'P', '34', sysdate, 
		 '取消漫游', '999', '1ZL', 'Y');

	COMMIT;
	ai_outstring := 'A0'||ls_ser_tranid;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := 'A1';
END;
/
@v_roam;
show errors;