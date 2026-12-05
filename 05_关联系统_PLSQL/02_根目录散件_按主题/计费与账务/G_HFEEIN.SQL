-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_HIGH_FEE_INPORT
*    Created by: Robert  98.05.11
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_high_fee_inport (
	as_gsmno	IN	VARCHAR2,
	as_numcall	IN	VARCHAR2,
	as_timecall	IN	VARCHAR2,
	as_fee		IN	VARCHAR2
) IS

ls_debug	VARCHAR2(80);
ls_temp		VARCHAR2(20);

BEGIN

	INSERT INTO GMCC_HIGH_COMM_FEE  
	( CALL_NO, QTY, PERIOD_TIME, SUM_FEE )  
	VALUES ( as_gsmno, TO_NUMBER(LTRIM(as_numcall)),
		 TO_NUMBER(LTRIM(as_timecall)), TO_NUMBER(LTRIM(as_fee)));
	COMMIT;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
END;
/
show errors;