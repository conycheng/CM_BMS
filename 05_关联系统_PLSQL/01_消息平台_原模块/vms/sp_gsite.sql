-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    得到客户所在地区代码
*    SP_GET_CUST_LOCATION
*    Created by: Robert  98.11.30
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_get_cust_location (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_custno	VARCHAR2(15);
ls_strutasno	VARCHAR2(15);
ls_bmscode	VARCHAR2(2);

ls_temp		VARCHAR2(40);
ls_stnid	VARCHAR2(4);
ls_stntype	VARCHAR2(2);
ls_telno	VARCHAR2(8);
ls_pageno	VARCHAR2(7);

ln_len		NUMBER;

	CURSOR c_cm_stn IS
		SELECT STN_ID, STN_TYPE, LEN, TEL_NO
		 FROM CM_STN
		 WHERE INSTR(ls_custno, LTRIM(RTRIM(TEL_NO))) = 1;

BEGIN

	ls_custno := LTRIM(RTRIM(SUBSTRB(ai_instring, 2, 15)));
	IF SUBSTRB(ls_custno, 1, 2) = '13'	THEN
		--gsm no;
		SELECT BMS_CODE into ls_bmscode FROM CM_GSMNUM
		 WHERE GSM_STN = SUBSTRB(ls_custno, 1, 7);
	ELSE
		--paging no;
		ls_stnid := '';
		OPEN c_cm_stn;
		FETCH c_cm_stn into ls_stnid, ls_stntype, ln_len, ls_telno;
		CLOSE c_cm_stn;
		IF ls_stnid = '' OR ls_stnid is null	THEN
			ai_outstring := 'R1';
			RETURN;
		END IF;
		IF ls_stnid = '9901' AND SUBSTR(ls_custno, 5, 1) <> '0'	THEN
			ls_stnid := 'D' || SUBSTRB(ls_custno, 5, 1);
		END IF;
		IF ls_stntype = 'V'	THEN
			ls_pageno := LPAD(TO_CHAR(TO_NUMBER(SUBSTRB(ls_custno, LENGTH(ls_telno) + 1, 15))), ln_len, '0');
			SELECT STN_ID into ls_stnid FROM CM_STN
			 WHERE INSTR(ls_stnid || ls_pageno, STN_ID) = 1 AND STN_TYPE <> 'V';
		END IF;
		SELECT BMS_CODE into ls_bmscode FROM CM_STN
		 WHERE STN_ID = ls_stnid;
	END IF;

	IF ls_bmscode = 'SZ'	THEN
		ls_bmscode := '01';
	ELSIF ls_bmscode = 'HK'	THEN
		ls_bmscode := '00';
	ELSIF ls_bmscode = 'GZ'	THEN
		ls_bmscode := '02';
	ELSE
		ls_bmscode := '  ';
	END IF;

	ai_outstring := 'R0' || ls_bmscode || SUBSTRB(ai_instring, 2, 15);
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := 'R1';
END;
/
show errors;
