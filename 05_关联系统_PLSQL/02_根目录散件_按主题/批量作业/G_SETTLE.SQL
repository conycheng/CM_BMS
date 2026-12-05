-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_SETTLE_SERVICE_FEE
*    Created by: Robert  97.07.29
*    Last Updated:	 97.09.11
*    modify by kevin 98.12.17 被SP_calculate_free_fee调
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_settle_service_fee(
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_cust_id	VARCHAR2(15);
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_debit_id	VARCHAR2(8);
ls_tran_id	VARCHAR2(10);
ls_rec_no	VARCHAR2(8);
ls_desc         VARCHAR2(100);

ln_sum		NUMBER;
ln_temp		NUMBER;
ln_unuse_amou	NUMBER;
ln_balance	NUMBER;

ld_debit_date	DATE;

ls_dd_fee_type	VARCHAR2(2);
ls_dd_unit	VARCHAR2(4);
ln_dd_unit_fee	NUMBER;
ln_dd_qty	NUMBER;
ln_dd_fee	NUMBER;
ln_dd_disc_fee	NUMBER;
ln_code         NUMBER;
 

	CURSOR c_month_debit_note	IS
	SELECT DEBIT_ID, CUST_ID, AMOUNT FROM MONTH_DEBIT_NOTE;

	CURSOR c_debit_note_det	IS
	SELECT FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE, DISC_FEE FROM DEBIT_NOTE_DET
	 WHERE DEBIT_ID = ls_debit_id;	
BEGIN

	select count(*) into ln_temp from month_debit_note;
	if ln_temp <= 0		then
		ai_respcode := -1101;
		as_resptext := '无结算数据!!!';
		return;
	end if;

	ls_debug := 'Open c_month_debit_note!!!';
	OPEN c_month_debit_note;
	LOOP
		ls_debug := 'Fetch c_month_debit_note!!!';
		FETCH c_month_debit_note into ls_debit_id, ls_cust_id, ln_sum;
		EXIT WHEN c_month_debit_note%NOTFOUND;

		DELETE DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id;
		DELETE DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id;
		ls_debug := 'Insert debit_note Error!!!';
		INSERT INTO DEBIT_NOTE (
			SELECT * FROM MONTH_DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id) ;
		ls_debug := 'Insert debit_note_det Error!!!';
		INSERT INTO DEBIT_NOTE_DET (
		SELECT * FROM MONTH_DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id) ;
		ls_debug := 'Select Tran_id Error!!!';
		select gsm_tran_id_seq.nextval into ls_tran_id from dual;
		ls_debug := 'Insert gsm_tran Error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID, CUST_ID, TRAN_TYPE, TRAN_DATE, DESCRIPT,   
			OPR, TRAN_SITE, FLAG, DEBIT_ID ) 
		VALUES (ls_tran_id, ls_cust_id, '41', sysdate, '系统结算话费', 
			'BMS', '1ZL', 'Y', ls_debit_id)  ;
		DELETE MONTH_DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id;
		DELETE MONTH_DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id;

		ls_debug := 'Select balance, unuse_amount Error!!!';
		SELECT NVL(BALANCE,0), NVL(UNUSE_AMOUNT,0) into ln_balance, ln_unuse_amou
		  FROM GSM_CUST WHERE CUST_ID = ls_cust_id;
		IF ln_balance > ln_sum and ln_unuse_amou > ln_sum	THEN
			ls_debug := 'Update debit_note Error!!!';
			UPDATE DEBIT_NOTE SET SETTLE_FLAG = 'Y', SETTLE_DATE = SYSDATE
			 WHERE DEBIT_ID = ls_debit_id;
			ls_debug := 'Select receipt_no Error!!!';
			SELECT GSM_RECEIPT_NO_SEQ.NEXTVAL into ls_rec_no FROM DUAL;
			ls_debug := 'Insert receipt Error!!!';
			INSERT INTO RECEIPT ( RECEIPT_NO,CUST_ID,PAY_TYPE,AMOUNT,FLAG,
				TRAN_DATE,TRAN_SITE,OPR ) 
			VALUES ( ls_rec_no, ls_cust_id,'C',0,'C',SYSDATE,'1ZL','BMS');
			ls_debug := 'Open c_debit_note_det Error!!!';
			OPEN c_debit_note_det;
			LOOP
				ls_debug := 'Fetch c_debit_note_det Cursor Error!';
				FETCH c_debit_note_det INTO ls_dd_fee_type,ln_dd_unit_fee,
				  ls_dd_unit,ln_dd_qty,ln_dd_fee,ln_dd_disc_fee;
				EXIT WHEN c_debit_note_det%NOTFOUND;
				ls_debug := 'Select debit_date error!!!';
				SELECT DEBIT_DATE into ld_debit_date FROM DEBIT_NOTE
				 WHERE DEBIT_ID = ls_debit_id;
				ls_debug := 'Insert Receipt_det Error!';
				INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
					UNIT,QTY,FEE,DISC_FEE,RECEIPT_DATE)  
				VALUES (ls_rec_no,ls_dd_fee_type,ln_dd_unit_fee,
				  ls_dd_unit,ln_dd_qty,ln_dd_fee,ln_dd_disc_fee,ld_debit_date);
			END LOOP;
			CLOSE c_debit_note_det;
			ls_debug := 'Insert Receipt_det 73 Error!';
			INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
				UNIT,QTY,FEE)  
			VALUES (ls_rec_no,'73',(-1 * ln_sum),'次',(-1 * ln_sum),(-1 * ln_sum));
			UPDATE GSM_CUST SET BALANCE = BALANCE - ln_sum,
					    UNUSE_AMOUNT = UNUSE_AMOUNT - ln_sum
			 WHERE CUST_ID = ls_cust_id;
			INSERT INTO DEBIT_RECEIPT_REL (DEBIT_ID, RECEIPT_NO)
			VALUES (ls_debit_id, ls_rec_no);
		ELSE
			UPDATE GSM_CUST SET BALANCE = nvl(BALANCE,0) - ln_sum
			 WHERE CUST_ID = ls_cust_id;
		END IF;
		COMMIT;
	END LOOP;
	CLOSE c_month_debit_note;

	UPDATE GSM_AUTOPAY_OCCUR_FLAG
	  SET AUTOPAY_SEND = 0, AUTOPAY_RETURN = 0;
	UPDATE DEBIT_NOTE SET SETTLE_FLAG = 'Y', SETTLE_DATE = SYSDATE
	 WHERE AMOUNT = 0 AND SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D';
	COMMIT;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug||ls_cust_id;
END;
/