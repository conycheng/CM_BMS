-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_NEW_PAGE_NO
*    Created by: Robert  99.02.10
*    Last Updated:
**********************************************/

CREATE OR REPLACE FUNCTION f_get_new_page_no(
	ai_stnid	IN	VARCHAR2,
	ai_pageno	IN	VARCHAR2
) RETURN VARCHAR2 is

ls_stnid	VARCHAR2(4);
ls_pageno	VARCHAR2(10);
ls_noadd	VARCHAR2(5);
ls_temp		VARCHAR2(40);

ln_len		NUMBER;

	CURSOR c_stnid(as_instr VARCHAR2) IS
		SELECT NEW_STN, NEW_NO_ADD, OLD_LEN FROM STN_UPGRADE
		 WHERE OLD_STN = as_instr;

BEGIN

	ls_stnid := ai_stnid;
	ls_pageno := ai_pageno;

	IF ls_stnid = 'H' AND LENGTH(ls_pageno) = 6	THEN
		ls_stnid := 'A';
		BEGIN
			SELECT STATUS INTO ls_temp FROM PAG_SER_DET
			 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno;
		EXCEPTION
		   WHEN OTHERS THEN
			ls_stnid := 'H';
		END;
	ELSE
		ln_len := 0;
		OPEN c_stnid(ls_stnid);
		FETCH c_stnid into ls_stnid, ls_noadd, ln_len;
		CLOSE c_stnid;
		IF ln_len <> 0	THEN
			ls_pageno := ls_noadd || LPAD(ls_pageno, ln_len, '0');
		END IF;
	END IF;

	RETURN ls_stnid || '.' || ls_pageno;
	
EXCEPTION
   WHEN OTHERS THEN
	RETURN '0';
END;
/
show error;