-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_VANTIVE_TRANS_DATA
*    Created by: Robert Lu  98.12.11
*    Modifid by:
***********************************************/

CREATE OR REPLACE PROCEDURE sp_vantive_trans_data IS

ls_debug	VARCHAR2(80);

ls_bmscode	VARCHAR2(2);
ls_content	VARCHAR2(600);
ls_rtn		VARCHAR2(600);

ln_seqno	NUMBER;
ln_rcode	NUMBER;

	CURSOR c_vantive_trans_data IS
		SELECT SEQ_NO, CONTENT FROM SWB.VANTIVE_TRANS_DATA@VANTIVE
		 WHERE SYS_CODE = ls_bmscode AND FLAG IS NULL ;

BEGIN

	ls_content := null;

	ls_debug := 'Select bms_code error...';
	SELECT PARM_VAL into ls_bmscode FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';

	ls_debug := 'Open cursor error...';
	OPEN c_vantive_trans_data;
	FETCH c_vantive_trans_data INTO ln_seqno, ls_content;
	CLOSE c_vantive_trans_data;

	IF ls_content IS NULL OR ls_content = ''	THEN
		RETURN;
	END IF;

	ls_debug := 'Update flag 99 error...!!!';
	UPDATE SWB.VANTIVE_TRANS_DATA@VANTIVE SET FLAG = '99'	WHERE SEQ_NO = ln_seqno;
	COMMIT;

	ls_debug := 'Exec sp_rpc error...';
	ls_content := SUBSTRB(ls_content, 1, 120);
	sp_rpc(ls_content, ls_rtn);

	ls_debug := 'Update swb.vantive_tran_data error...';
	UPDATE SWB.VANTIVE_TRANS_DATA@VANTIVE
	SET FLAG = '00', RTN_STR = ls_rtn
	WHERE SEQ_NO = ln_seqno;
	commit;

	ls_debug := 'Insert vantive_trans_log error...!!!';
	INSERT INTO VANTIVE_TRANS_LOG  
         ( TRAN_DATE, INPUT_CONTENT, OUTPUT_CONTENT )  
	VALUES ( SYSDATE, ls_content, ls_rtn )  ;

	COMMIT;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ln_rcode := SQLCODE;
	INSERT INTO DEBUG VALUES ( sysdate, ls_debug || '--' || TO_CHAR(ln_rcode));
	COMMIT;
END;
/
show error;
