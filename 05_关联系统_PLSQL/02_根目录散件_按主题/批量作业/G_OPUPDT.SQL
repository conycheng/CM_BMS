-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_OPEN_UPDATE
*    Created by: Robert  97.6.20
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_open_update(
	as_cust_id	IN	tmp_gsm_cust.cust_id%TYPE,
	as_debit_id	IN	tmp_debit_note_det.debit_id%TYPE,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_trantype	VARCHAR2(2);
ls_opentype	VARCHAR2(1);
ls_descript	VARCHAR2(60);
ls_tranid	VARCHAR2(10);
ls_gsmno	VARCHAR2(10);
ls_serialno	VARCHAR2(20);
ls_simno	VARCHAR2(22);
ls_opr		VARCHAR2(8);
ls_site		VARCHAR2(3);
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_del_gsmno	VARCHAR2(10);
ls_soure	VARCHAR2(3);

v_resp		NUMBER;
v_rtext		VARCHAR2(100);	

ln_temp_price	NUMBER;
ln_sum		NUMBER;

	CURSOR c_gsm_num_del_sim	IS
		SELECT GSM_NO FROM GSM_NUM_DEL WHERE SIM_ID = ls_simno;

	CURSOR c_gsm_num_del	IS
		SELECT GSM_NO FROM GSM_NUM_DEL;

	CURSOR c_gmcc_data	IS
		SELECT OPR FROM GMCC_DATA
		 WHERE CALL_NO = ls_del_gsmno AND TRAN_TYPE = 'D';

BEGIN

	ls_debug := 'SELECT FROM TMP_GSM_CUST ERROR!!!';
	SELECT GSM_NO, SERIAL_NO, SIM_ID, OPEN_OPR, OPEN_SITE, OPEN_TYPE
	  into ls_gsmno, ls_serialno, ls_simno, ls_opr, ls_site, ls_opentype
	  FROM TMP_GSM_CUST
	 WHERE CUST_ID = as_cust_id;

	ls_debug := 'Insert gsm_cust Error!!!';
	INSERT INTO GSM_CUST ( SELECT * FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id );

	ls_debug := 'Select Sum from tmp_debit_note_det Error!!!';
	SELECT SUM(FEE) into ln_sum FROM TMP_DEBIT_NOTE_DET WHERE DEBIT_ID = as_debit_id;
	ls_debug := 'Insert Debit_note Error!!!';
	INSERT INTO DEBIT_NOTE
		(DEBIT_ID,CUST_ID,DEBIT_TYPE,SETTLE_FLAG,AMOUNT,OPR,TRAN_SITE,TRAN_DATE)
	VALUES (as_debit_id,as_cust_id,'I','N',ln_sum,ls_opr,ls_site,sysdate)  ;
	ls_debug := 'Insert Debit_note_det Error!!!';
	INSERT INTO DEBIT_NOTE_DET
	 ( SELECT * FROM TMP_DEBIT_NOTE_DET WHERE DEBIT_ID = as_debit_id );
	ls_debug := 'Update gsm_cust balance Error!';
	UPDATE GSM_CUST SET BALANCE = (-1 * ln_sum) WHERE CUST_ID = as_cust_id;

	IF ls_opentype = 'W'	THEN
		ls_descript := '带机入台';
		ls_trantype := '12';
	else
		ls_descript := '购机开台';
		ls_trantype := '11';
		ls_debug := 'Update mobile Error!!!';
		UPDATE MOBILE SET STATUS = 'E' WHERE SERIAL_NO = ls_serialno;
	END IF;

	ls_debug := 'Select Tran_id Error!!!';
	select gsm_tran_id_seq.nextval into ls_tranid from dual;
	ls_debug := 'Insert Gsm_Tran Error';
	INSERT INTO GSM_TRAN (GSM_TRAN_ID, CUST_ID, TRAN_TYPE, TRAN_DATE, DESCRIPT, OPR,
				TRAN_SITE, FLAG, DEBIT_ID)
	VALUES (ls_tranid, as_cust_id, ls_trantype, sysdate, ls_descript, ls_opr,
				ls_site, 'Y', as_debit_id);

	ls_debug := 'Update gsm_no Error!!!';
	UPDATE GSM_NUM SET STATUS = 'E' WHERE GSM_NO = ls_gsmno;

	ls_debug := 'Update Sim Error!!!';
	UPDATE SIM SET STATUS = 'E' WHERE SIM_ID = ls_simno;

	COMMIT;
	ls_temp := f_get_account_company_personal ( ls_gsmno );

	ls_debug := 'Select bms_code error!!!';
	SELECT PARM_VAL into ls_soure FROM SYS_PARM
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
	ls_del_gsmno := '';
	OPEN c_gsm_num_del_sim;
	FETCH c_gsm_num_del_sim into ls_del_gsmno;
	CLOSE c_gsm_num_del_sim;
	IF LENGTH(ls_del_gsmno) = 10	THEN
		IF ls_del_gsmno <> ls_gsmno	THEN
			ls_temp := null;
			OPEN c_gmcc_data;
			ls_debug := 'Fetch c_gmcc_data Error!!!';
			FETCH c_gmcc_data into ls_temp;
			CLOSE c_gmcc_data;
			IF ls_temp is null or ls_temp = ''	THEN
			ls_debug := 'Insert gmcc_data error!!!';
				INSERT INTO GMCC_DATA
				 (SOURCE,TRAN_TYPE,CALL_NO,TRAN_DATE,OPR,CONTENT,RESP_CODE)
				VALUES (ls_soure, 'D', ls_del_gsmno, sysdate, 'SYS','169',' ');
			ELSE
				ls_debug := 'Update gmcc_data error!!!';
				UPDATE GMCC_DATA SET RESP_CODE = ' ', READ_FLAG = NULL, 
				TRAN_DATE = SYSDATE, OPR = 'SYS'
				 WHERE CALL_NO = ls_del_gsmno AND TRAN_TYPE = 'D';
			END IF;
			DELETE GSM_NUM_DEL WHERE GSM_NO = ls_del_gsmno;
		ELSE
			DELETE GSM_NUM_DEL WHERE SIM_ID = ls_simno;
		END IF;
/*	ELSE
		OPEN c_gsm_num_del;
		FETCH c_gsm_num_del into ls_del_gsmno;
		CLOSE c_gsm_num_del;
		ls_temp := null;
		OPEN c_gmcc_data;
		ls_debug := 'Fetch c_gmcc_data Error!!!';
		FETCH c_gmcc_data into ls_temp;
		CLOSE c_gmcc_data;
		IF ls_temp is null or ls_temp = ''	THEN
		ls_debug := 'Insert gmcc_data cursor error!!!';
			INSERT INTO GMCC_DATA
			 (SOURCE,TRAN_TYPE,CALL_NO,TRAN_DATE,OPR,CONTENT,RESP_CODE)
			VALUES (ls_soure, 'D', ls_del_gsmno, sysdate, ls_opr,'169',' ');
		ELSE
			ls_debug := 'Update gmcc_data error!!!';
			UPDATE GMCC_DATA SET RESP_CODE = ' ', READ_FLAG = NULL, 
			TRAN_DATE = SYSDATE, OPR = ls_opr
			 WHERE CALL_NO = ls_del_gsmno AND TRAN_TYPE = 'D';
		END IF;
		DELETE GSM_NUM_DEL WHERE GSM_NO = ls_del_gsmno;*/
	END IF;
	COMMIT;

	sp_gsm_post(ls_gsmno, 'M', ls_opr, v_resp, v_rtext);
	sp_gsm_post(ls_gsmno, 'I', ls_opr, v_resp, v_rtext);

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;

/
show error;
   
