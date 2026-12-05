-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_DELETE_OPEN
*    Created by: Robert  97.7.14
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_delete_open(
	as_cust_id	IN	gsm_cust.cust_id%TYPE,
	as_tran_id	IN	gsm_tran.gsm_tran_id%TYPE,
	as_opr		IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_opentype	VARCHAR2(1);
ls_gsmno	VARCHAR2(10);
ls_serialno	VARCHAR2(20);
ls_simid	VARCHAR2(22);
ls_debit_id	VARCHAR2(10);
ls_receipt_no	VARCHAR2(10);
ls_opr		VARCHAR2(8);
ls_site		VARCHAR2(3);

v_resp		NUMBER;
v_rtext		VARCHAR2(100);

	CURSOR c_receipt_no	IS
	SELECT RECEIPT_NO FROM RECEIPT WHERE CUST_ID = as_cust_id;

BEGIN

	ls_debug := 'Select gsm_cust Error!!!';
	SELECT OPEN_TYPE, GSM_NO, SERIAL_NO, SIM_ID, OPEN_OPR, OPEN_SITE
	  into ls_opentype, ls_gsmno, ls_serialno, ls_simid, ls_opr, ls_site
	  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	
	sp_gsm_post(ls_gsmno, 'D', as_opr, v_resp, v_rtext);
	if v_resp <> 0	then
		ai_respcode := -2000;
		as_resptext := '现暂不能删除，请稍后再操作...';
		return;
	end if;

	ls_debug := 'Open c_receitp_no Error!!!';
	OPEN c_receipt_no;
	LOOP
		ls_debug := 'Fetch c_receipt_no Error!!!';
		FETCH c_receipt_no into ls_receipt_no;
		EXIT WHEN c_receipt_no%NOTFOUND;
		ls_debug := 'Delete debit_receipt_rel Error!!!';
		DELETE DEBIT_RECEIPT_REL WHERE RECEIPT_NO = ls_receipt_no;
		ls_debug := 'Delete receipt_det Error!!!';
		DELETE RECEIPT_DET WHERE RECEIPT_NO = ls_receipt_no;
	END LOOP;
	CLOSE c_receipt_no;
	ls_debug := 'Delete receipt Error!!!';
	UPDATE RECEIPT SET FLAG = 'V' WHERE CUST_ID = as_cust_id;

	ls_debug := 'Select Debit_id Error!!!';
	SELECT DEBIT_ID into ls_debit_id FROM DEBIT_NOTE WHERE CUST_ID = as_cust_id;
	ls_debug := 'Delete Debit_note_det Error!!!';
	DELETE DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id;
	ls_debug := 'Delte Debit_note Error!!!';
	DELETE DEBIT_NOTE WHERE CUST_ID = as_cust_id;

	ls_debug := 'Update Gsm_num Error!!!';
	UPDATE GSM_NUM SET STATUS = 'H' WHERE GSM_NO = ls_gsmno;
	ls_debug := 'Update Sim Error!!!';
	UPDATE SIM SET STATUS = 'A' WHERE SIM_ID = ls_simid;
	IF ls_opentype = 'P'	THEN
		ls_debug := 'Update Mobile Error!!!';
		UPDATE MOBILE SET STATUS = 'A' WHERE SERIAL_NO = ls_serialno;
	END IF;

	ls_debug := 'Delete gsm_cust Error!!!';
	DELETE GSM_CUST WHERE CUST_ID = as_cust_id;

	ls_debug := 'Update Gsm_tran Error!!!';
	UPDATE GSM_TRAN SET FLAG = 'N' WHERE GSM_TRAN_ID = as_tran_id;
	
	ls_debug := 'Insert Gsm_abn_opr Error!!!';
	INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
		FAULT_OPR,CUST_ID,DESCRIPT )  
	VALUES ( SYSDATE,'A0',as_site,as_opr,ls_opr,
		as_cust_id,'删除开台资料' );
	COMMIT;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;

/