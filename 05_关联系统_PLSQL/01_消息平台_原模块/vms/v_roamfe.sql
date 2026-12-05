-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_BMS_VMS_ROAM_FEE
*    Created by: Robert  98.07.23
*    Last Updated:
*    计算上次漫游费
**********************************************/

CREATE OR REPLACE PROCEDURE sp_bms_vms_roam_fee (
	as_stnid	IN	VARCHAR2,
	as_pageno	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

BEGIN

	SELECT CUST_ID into ls_custid FROM PAG_SER_DET
	 WHERE STN_ID = ls_stnid AND PAGE_NO = ls_pageno;

	SELECT PARM_VAL into ls_bms_code FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
	SELECT SER_TRAN_ID_SEQ.NEXTVAL into ls_ser_tranid FROM DUAL;
	ls_ser_tranid := ls_bms_code || ls_ser_tranid;

	ai_outstring := '0';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := '1';
END;
/
show errors;