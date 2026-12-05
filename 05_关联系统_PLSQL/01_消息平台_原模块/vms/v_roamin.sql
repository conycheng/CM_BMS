-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BMS_VMS_ROAM_LOGIN
*    Created by: Robert  98.06.23
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_bms_vms_roam_login (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_tel		VARCHAR2(8);
ls_stnid	VARCHAR2(4);
ls_pageno	VARCHAR2(7);
ls_passwd	VARCHAR2(6);
ls_status	VARCHAR2(1);
ls_destarea	VARCHAR2(2);
ls_start_d	VARCHAR2(10);
ls_count_d	VARCHAR2(3);
ls_custid	VARCHAR2(12);
ls_custtype	VARCHAR2(1);

ls_temp		VARCHAR2(20);
ls_debug	VARCHAR2(100);
ls_sysdate	VARCHAR2(10);

ln_roamday	NUMBER;

	CURSOR c_passwd IS
		SELECT REPL_PASS, STATUS, CUST_ID FROM PAG_SER_DET
		 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno;

	CURSOR c_roam	IS
		SELECT STATUS, DEST_AREA1, TO_CHAR(START_TIME1,'YYYYMMDDHH'), 
			LTRIM(TO_CHAR((RECO_TIME1 - START_TIME1),'099'))
		  FROM ROAM_REG
		 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno AND
			STATUS NOT IN ('E', 'C');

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

	ls_debug := 'Open c_passwd error!!!';
	ls_passwd := NULL;
	OPEN c_passwd;
	ls_debug := 'Fetch c_passwd error!!!';
	FETCH c_passwd into ls_passwd, ls_status, ls_custid;
	ls_debug := 'Close c_passwd error!!!';
	CLOSE c_passwd;
	IF ls_passwd IS NULL	THEN
		ai_outstring := 'A0'; 	--传呼号错误；
		RETURN;
	END IF;
	IF ls_status = 'L'	THEN
		ai_outstring := 'A4';	--欠费停机；
		RETURN;
	ELSIF ls_status = 'S'	THEN
		ai_outstring := 'A3';	--要求停机；
		RETURN;
	END IF;
	ls_debug := 'Call fill funcation error!!!';
	ls_passwd := fill(' ', 6 - length(ls_passwd)) || ls_passwd;
	ai_outstring := 'A1' || ls_passwd;

	ls_debug := 'Select sysdate error!!!';
	SELECT TO_CHAR(SYSDATE,'yyyymmddhh24') into ls_sysdate FROM DUAL;

	ls_debug := 'open c_roam error!!!';
	ls_destarea := NULL;
	OPEN c_roam;
	ls_debug := 'Fetch c_roam error!!!';
	FETCH c_roam into ls_status, ls_destarea, ls_start_d, ls_count_d;
	ls_debug := 'Close c_roam error!!!';
	CLOSE c_roam;

	SELECT CUST_TYPE into ls_custtype FROM GEN_SER WHERE CUST_ID = ls_custid;
	IF ls_destarea IS NULL	THEN
		IF ls_custtype <> 'N'	then
			ai_outstring := 'A1' || ls_passwd || '999' || ls_sysdate;
		ELSE
			ln_roamday := f_get_sub_fee_left(ls_custid);
			ai_outstring := 'A1' || ls_passwd || LTRIM(TO_CHAR(ln_roamday,'099')) ||
				ls_sysdate;
		END IF;
	ELSE
		ln_roamday := f_get_sub_fee_left(ls_custid);
		ai_outstring := 'A2' || ls_passwd || LTRIM(TO_CHAR(ln_roamday,'099')) || 
			ls_sysdate || ls_start_d || ls_count_d || ls_destarea;
	END IF;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := ls_debug;
END;
/
@v_roam;
show errors;