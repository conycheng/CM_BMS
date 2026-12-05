-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
	/**********************************************
*    SP_GSM_RECEIPT
*    Created by: Robert  97.07.03
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_receipt(
	as_cust_id	IN	tmp_receipt.cust_id%TYPE,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_rec_no	VARCHAR2(8);
ls_debit_id	VARCHAR2(8);
ls_debit_type	VARCHAR2(2);
ls_debug	VARCHAR2(100);
ls_paytype	VARCHAR2(1);
ls_temp		VARCHAR2(20);
ls_status	VARCHAR2(1);
ls_gsmno	VARCHAR2(10);
ls_modelcode	VARCHAR2(15);
ls_hkcust	VARCHAR2(1);

ln_r_amount	NUMBER;
ln_balance	NUMBER;
ln_unuse_amou	NUMBER;
ln_d_amount	NUMBER;
ln_temp		NUMBER;

ls_dd_fee_type	VARCHAR2(2);
ls_dd_unit	VARCHAR2(4);
ln_dd_unit_fee	NUMBER;
ln_dd_qty	NUMBER;
ln_dd_fee	NUMBER;
ln_dd_disc_fee	NUMBER;

ld_debit_date	DATE;

v_resp		NUMBER;
v_rtext		VARCHAR2(100);	

	CURSOR c_receipt_no	IS
	SELECT RECEIPT_NO, NVL(AMOUNT,0), PAY_TYPE FROM TMP_RECEIPT
	 WHERE CUST_ID = as_cust_id;

	CURSOR c_debit_note	IS
	SELECT DEBIT_ID, NVL(AMOUNT,0), DEBIT_TYPE FROM DEBIT_NOTE
	 WHERE CUST_ID = as_cust_id AND SETTLE_FLAG = 'N'
	 ORDER BY DEBIT_TYPE DESC, DEBIT_DATE;

	CURSOR c_debit_note_autopay	IS
	SELECT DEBIT_ID, NVL(AMOUNT,0), DEBIT_TYPE FROM DEBIT_NOTE
	 WHERE CUST_ID = as_cust_id AND SETTLE_FLAG = 'N'
	 ORDER BY DEBIT_TYPE, DEBIT_DATE;

	CURSOR c_debit_note_det	IS
	SELECT FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE, DISC_FEE FROM DEBIT_NOTE_DET
	 WHERE DEBIT_ID = ls_debit_id;	
BEGIN

	SELECT LOCATION_TYPE into ls_hkcust FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ls_hkcust = 'H'	THEN
			ai_respcode := -1002;
			as_resptext := '该客户为香港客户，不允许交费!!!';
			return;
	END IF;

/* Check Receipt legality */

/* Settle no pay Debit_no and New Receipt */

	ls_debug := 'Update tmp_receipt tran_date Error!';
	UPDATE TMP_RECEIPT SET TRAN_DATE = SYSDATE WHERE CUST_ID = as_cust_id;
	ls_debug := 'Insert receipt from tmp_receipt Error!';
	INSERT INTO RECEIPT (SELECT * FROM TMP_RECEIPT WHERE CUST_ID = as_cust_id );
	
	OPEN c_receipt_no;
	LOOP
		ls_debug := 'Select unuse_amount from cust Error!';
		SELECT NVL(UNUSE_AMOUNT,0)
		  into ln_unuse_amou FROM GSM_CUST
		 WHERE CUST_ID = as_cust_id;
		IF ln_unuse_amou < 0	then
			ln_unuse_amou := 0;
		END IF;
		ls_debug := 'Fetch c_receipt_no Cursor Error!';
		FETCH c_receipt_no INTO ls_rec_no, ln_r_amount, ls_paytype;
		EXIT WHEN c_receipt_no%NOTFOUND;
		ln_balance := ln_unuse_amou + ln_r_amount;
		IF ls_paytype <> 'A'	THEN
			OPEN c_debit_note;
		ELSE
			OPEN c_debit_note_autopay;
		END IF;
		LOOP
			ls_debug := 'Fetch c_debit_note Cursor Error!';
			IF ls_paytype <> 'A'	THEN
				FETCH c_debit_note INTO ls_debit_id, ln_d_amount, ls_debit_type;
				EXIT WHEN c_debit_note%NOTFOUND;
			ELSE
				FETCH c_debit_note_autopay INTO ls_debit_id, ln_d_amount, ls_debit_type;
				EXIT WHEN c_debit_note_autopay%NOTFOUND;
			END IF;
			IF ln_balance >= ln_d_amount	THEN
				ln_balance := ln_balance - ln_d_amount;
				OPEN c_debit_note_det;
				LOOP
					ls_debug := 'Fetch c_debit_note_det Cursor Error!';
					FETCH c_debit_note_det INTO ls_dd_fee_type,ln_dd_unit_fee,
					  ls_dd_unit,ln_dd_qty,ln_dd_fee,ln_dd_disc_fee;
					EXIT WHEN c_debit_note_det%NOTFOUND;
					ls_debug := 'Select debit_date error!!!';
					SELECT DEBIT_DATE into ld_debit_date FROM DEBIT_NOTE
					 WHERE DEBIT_ID = ls_debit_id;
					IF ls_dd_fee_type = '01'	THEN
						SELECT MODEL_CODE into ls_modelcode FROM GSM_CUST T,MOBILE M
						 WHERE T.SERIAL_NO = M.SERIAL_NO AND CUST_ID = as_cust_id;
					END IF;
					ls_debug := 'Insert Receipt_det Error!';
					INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
						UNIT,QTY,FEE,DISC_FEE,RECEIPT_DATE,MODEL_CODE)  
					VALUES (ls_rec_no,ls_dd_fee_type,ln_dd_unit_fee,ls_dd_unit,
						ln_dd_qty,ln_dd_fee,ln_dd_disc_fee,ld_debit_date,ls_modelcode);
				END LOOP;
				CLOSE c_debit_note_det;
				ls_debug := 'Update Debit_note Error!';
				UPDATE DEBIT_NOTE SET SETTLE_FLAG = 'Y', SETTLE_DATE = SYSDATE
				 WHERE DEBIT_ID = ls_debit_id;
				INSERT INTO DEBIT_RECEIPT_REL (DEBIT_ID, RECEIPT_NO)
				VALUES (ls_debit_id, ls_rec_no);
			ELSE
				IF ls_debit_type = 'I'	THEN
					EXIT;
				END IF;
			END IF;
		END LOOP;
		IF ls_paytype <> 'A'	THEN
			CLOSE c_debit_note;
		ELSE
			CLOSE c_debit_note_autopay;
		END IF;
		ln_temp := ln_balance - ln_unuse_amou;
		IF ln_temp > 0	THEN
			ls_debug := 'Insert Receipt_det >0  Error!';
			INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
				UNIT,QTY,FEE)  
			VALUES (ls_rec_no,'72',ln_temp,'次',1,ln_temp);
		ELSIF ln_temp < 0	THEN
			ls_debug := 'Insert Receipt_det <0 Error!';
			INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
				UNIT,QTY,FEE)  
			VALUES (ls_rec_no,'73',ln_temp,'次',1,ln_temp);
		END IF;	
		ls_debug := 'Update Gsm_Cust Balance Error!';
		UPDATE GSM_CUST SET BALANCE = ( NVL(BALANCE,0) + ln_r_amount ),
					UNUSE_AMOUNT = ln_balance
		 WHERE CUST_ID = as_cust_id;
	END LOOP;
	CLOSE c_receipt_no;

	ls_debug := 'Delete tmp_receipt Error!';
	DELETE TMP_RECEIPT WHERE CUST_ID = as_cust_id;

	COMMIT;

	ls_debug := 'Select status, gsmno error!!!';
	SELECT STATUS, GSM_NO into ls_status, ls_gsmno
	  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ls_status = 'L' THEN
		ls_debug := 'Select L-status amount Error!!!';
		SELECT NVL(SUM(amount),0) INTO ln_temp FROM DEBIT_NOTE
		 WHERE CUST_ID = as_cust_id AND SETTLE_FLAG = 'N' AND
		       DEBIT_TYPE = 'D' AND DEBIT_DATE < ADD_MONTHS(TRUNC(SYSDATE,'MON'),-1);
		IF ln_temp <= 0	then
			UPDATE GSM_CUST SET STATUS = 'A' WHERE CUST_ID = as_cust_id;
			COMMIT;
			sp_gsm_post(ls_gsmno, 'E', 'REC', v_resp, v_rtext);
		END IF;
	END IF;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/