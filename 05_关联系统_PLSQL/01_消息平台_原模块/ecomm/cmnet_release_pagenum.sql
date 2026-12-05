-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上购机被锁号码释放
*    SP_CMNET_RELEASE_PAGENUM
*    Created by: Robert  99.09.30
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_release_pagenum IS

ls_temp		VARCHAR2(40);
ls_debug	VARCHAR2(100);
ls_telno	VARCHAR2(12);
ls_stnid	VARCHAR2(12);
ls_pagno	VARCHAR2(8);
ls_billno	VARCHAR2(6);

ln_htime	NUMBER;

	CURSOR c_pagenum IS
		SELECT E_COMMERCE_ID, STN_ID, PAGE_NO, 
			TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMMDDHH24MI')) - TO_NUMBER(TO_CHAR(TRAN_DATE,'YYYYMMDDHH24MI'))
		FROM E_COMMERCE_PAGER_IDENT 
		WHERE ( TRAN_TYPE = '18' ) AND ( FLAG = 'N' ) ;

	CURSOR c_stnid IS
		SELECT STN_ID FROM STN WHERE TEL_NO = ls_telno;

BEGIN

	OPEN c_pagenum;
	LOOP
		FETCH c_pagenum into ls_billno, ls_telno, ls_pagno, ln_htime;
		EXIT WHEN c_pagenum%NOTFOUND;

		IF ln_htime > 5	THEN
			OPEN c_stnid;
			FETCH c_stnid into ls_stnid;
			CLOSE c_stnid;
	
			UPDATE PAGE_NUM SET STATUS = 'A' WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pagno;
			UPDATE E_COMMERCE_PAGER_IDENT SET FLAG = 'V' 
			 WHERE E_COMMERCE_ID = ls_billno AND PAGE_NO = ls_pagno;
			COMMIT;
		END IF;
		
	END LOOP;
	CLOSE c_pagenum;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
END;
/
show errors;
