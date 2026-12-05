-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_DELETE_RECEIPT_2
*    Created by: Robert  98.5.8
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_delete_receipt_2(
	as_cust_id	IN	gsm_cust.cust_id%TYPE,
	as_receipt_no	IN	receipt.receipt_no%TYPE,
	as_opr		IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_debit_id	VARCHAR2(10);
ls_invno	VARCHAR2(12);
ls_opr		VARCHAR2(8);
ls_site		VARCHAR2(3);
ls_status	VARCHAR2(1);
ls_gsmno	VARCHAR2(10);

ls_fee_type	VARCHAR2(3);
ls_tran_id	VARCHAR2(10);
ls_old_assure	NUMBER;
ls_old_status	VARCHAR2(1);
ls_p_gsmno	VARCHAR2(10);
v_rtext		VARCHAR2(100);
v_resp		NUMBER;

ln_temp_amou	NUMBER;
ln_rec_amou	NUMBER;
ln_sum		NUMBER;
ln_temp		NUMBER;

	CURSOR c_get_debit_id	IS
	SELECT DEBIT_ID FROM DEBIT_RECEIPT_REL
	 WHERE RECEIPT_NO = as_receipt_no;

	CURSOR c_inv_no		IS
	SELECT INV_NO FROM RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;

	CURSOR c_receipt_det	IS
	SELECT FEE_TYPE FROM RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;

/*	CURSOR c_old_status	IS
	SELECT OLD_VALUE FROM GSM_TRAN_VALUE
	 WHERE GSM_TRAN_ID = ls_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'STATUS';*/
	
BEGIN

/* Normal */
	ls_debug := 'Delete Receipt_det Error!!!';
	DELETE RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;
	ls_debug := 'Update Receipt Error!!!';
	UPDATE RECEIPT SET FLAG = 'V' WHERE RECEIPT_NO = as_receipt_no;

	ln_sum := 0;

	SELECT AMOUNT, OPR, TRAN_SITE into ln_rec_amou, ls_opr, ls_site
	  FROM RECEIPT WHERE RECEIPT_NO = as_receipt_no;
	ln_temp_amou := ln_sum - ln_rec_amou;
	UPDATE GSM_CUST SET BALANCE = BALANCE - ln_rec_amou, 
			    UNUSE_AMOUNT = UNUSE_AMOUNT + ln_temp_amou
	 WHERE CUST_ID = as_cust_id;

	ls_debug := 'Insert gsm_abn_opr Error!!!';
	INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
		FAULT_OPR,INV_NO,AMOUNT,CUST_ID,DESCRIPT )  
	VALUES ( SYSDATE,'A1',as_site,as_opr,ls_opr,ls_invno,
		ln_rec_amou,as_cust_id,'É¾³ý½»·Ñ¼ÇÂ¼' );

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
show errors;