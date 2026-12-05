-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_DELETE_RECEIPT
*    Created by: Robert  97.7.11
*    Last Updated:kevin 98.12.14 因为过户和增减IDD都可能有出现保证金
*    问题，该类费用作废应等同于普通费用处理才不会出错，故保证金不需
*    单独处理，只是在g_revmd.sql中增加对退保证金业务作废处理就可
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_delete_receipt(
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
ls_tran_type    VARCHAR2(3);
ls_field_name   VARCHAR2(20);
ls_idd          VARCHAR2(1);
ls_roam         VARCHAR2(1);

ls_custtype	VARCHAR2(1);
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
ln_guarant      NUMBER;

	CURSOR c_get_debit_id	IS
	SELECT DEBIT_ID FROM DEBIT_RECEIPT_REL
	 WHERE RECEIPT_NO = as_receipt_no;

	CURSOR c_inv_no		IS
	SELECT INV_NO FROM RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;

	CURSOR c_receipt_det	IS
	SELECT FEE_TYPE FROM RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;

	CURSOR c_old_status	IS              --REUSE BY KEVIN 98.12.11
	SELECT FIELD_NAME,OLD_VALUE FROM GSM_TRAN_VALUE
	 WHERE GSM_TRAN_ID = ls_tran_id AND TABLE_NAME = 'GSM_CUST';
	
BEGIN

	ls_debug := 'Open c_receipt_det Error!!!';
	OPEN c_receipt_det;
	ls_debug := 'Fetch c_receipt_det Error!!!';
	FETCH c_receipt_det into ls_fee_type;
	CLOSE c_receipt_det;
/*	IF ls_fee_type = '26'	THEN
		 保证金删除 
		ls_debug := 'Select Debit_id Error!!!';
		SELECT DEBIT_ID into ls_debit_id FROM DEBIT_RECEIPT_REL
		 WHERE RECEIPT_NO = as_receipt_no;
		ls_debug := 'Select tran_id error!!!';
		SELECT GSM_TRAN_ID,TRAN_TYPE into ls_tran_id,ls_tran_type FROM GSM_TRAN
		 WHERE DEBIT_ID = ls_debit_id;
		ls_debug := 'Delete receipt_det error!!!';
		DELETE RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;
		ls_debug := 'Delete receipt error!!!';
		DELETE RECEIPT WHERE RECEIPT_NO = as_receipt_no;
		ls_debug := 'Delete debit_receipt_rel error!!!';
		DELETE DEBIT_RECEIPT_REL WHERE RECEIPT_NO = as_receipt_no;
		ls_debug := 'Delete debit_note_det error!!!';
		DELETE DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id;
		ls_debug := 'Delete debit_note error!!!';
		DELETE DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id;
		ls_debug := 'Select old assure_amount error!!!';
		SELECT TO_NUMBER(OLD_VALUE) into ls_old_assure FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = ls_tran_id AND TABLE_NAME = 'GSM_CUST' AND
			FIELD_NAME = 'GUARANT_AMOUNT';
		--ls_debug := 'Update gsm_cust assure_amount error!!!';
		--UPDATE GSM_CUST SET GUARANT_AMOUNT = ls_old_assure  --MODIFY BY KEVIN 98.11.04
		-- WHERE CUST_ID = as_cust_id;
		IF ls_old_assure < 2000	THEN
			UPDATE GSM_CUST SET LIMIT_AMOUNT = 3000
			 WHERE CUST_ID = as_cust_id;
		ELSE
			UPDATE GSM_CUST SET LIMIT_AMOUNT = ls_old_assure + 1000
			 WHERE CUST_ID = as_cust_id;
		END IF;
                If ls_tran_type='30' Then    --ADD BY KEVIN 98.12.11
                   ls_debug := 'Open c_old_status error!!!';
                   OPEN c_old_status;
		   LOOP
        		FETCH c_old_status into ls_field_name,ls_old_status;
		        EXIT WHEN c_old_status%NOTFOUND;
                        IF ls_field_name = 'IDD'   THEN
                           ls_idd :=ls_old_status;
                        ELSIF ls_field_name='ROAMING' THEN
                           ls_roam :=ls_old_status;
                        ELSIF ls_field_name='GUARANT_AMOUNT' THEN
                           ln_guarant :=TO_NUMBER(ls_old_status);
                        END IF;
                    END LOOP;
                    CLOSE c_old_status;
		    ls_debug := 'Update gsm_cust status error!!!';
		    UPDATE GSM_CUST SET IDD =ls_idd,ROAMING=ls_roam,GUARANT_AMOUNT=ln_guarant
                    WHERE CUST_ID = as_cust_id;
		END IF;   --END KEVIN
                ls_debug := 'Delete Gsm_tran_value error!!!';
                DELETE GSM_TRAN_VALUE WHERE GSM_TRAN_ID = ls_tran_id;
                ls_debug := 'Updata gsm_tran error!!!';
                UPDATE GSM_TRAN SET FLAG = 'N' WHERE GSM_TRAN_ID = ls_tran_id;
		ls_debug := 'Insert gsm_abn_opr Error!!!';
		INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
			FAULT_OPR,INV_NO,AMOUNT,CUST_ID,DESCRIPT )  
		VALUES ( SYSDATE,'26',as_site,as_opr,as_opr,null,
			null,as_cust_id,'删除交保证金记录' );  
		
		COMMIT;

		IF ls_tran_type = '30'	THEN  --KEVIN 98.12.11
			SELECT GSM_NO into ls_p_gsmno FROM GSM_CUST WHERE CUST_ID = as_cust_id;
			sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
			sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
		END IF;  --END KEVIN
		
	ELSE  */
/* Normal */
	ls_debug := 'Delete Receipt_det Error!!!';
	DELETE RECEIPT_DET WHERE RECEIPT_NO = as_receipt_no;
	ls_debug := 'Update Receipt Error!!!';
	UPDATE RECEIPT SET FLAG = 'V' WHERE RECEIPT_NO = as_receipt_no;

	ln_sum := 0;
	OPEN c_get_debit_id;
	LOOP
		ls_debug := 'Fetch C_get_debit_id Error!!!';
		FETCH c_get_debit_id into ls_debit_id;
		EXIT WHEN c_get_debit_id%NOTFOUND;
		ls_debug := 'Update Debit_note Error!!!';
		UPDATE DEBIT_NOTE SET SETTLE_FLAG = 'N', SETTLE_DATE = NULL
		 WHERE DEBIT_ID = ls_debit_id;
		SELECT AMOUNT into ln_temp_amou FROM DEBIT_NOTE
		 WHERE DEBIT_ID = ls_debit_id;
		ln_sum := ln_sum + ln_temp_amou;
	END LOOP;
	CLOSE c_get_debit_id;
	ls_debug := 'Delete Debit_note Error!!!';
	DELETE DEBIT_RECEIPT_REL WHERE RECEIPT_NO = as_receipt_no;

	SELECT AMOUNT, OPR, TRAN_SITE into ln_rec_amou, ls_opr, ls_site
	  FROM RECEIPT WHERE RECEIPT_NO = as_receipt_no;
	ln_temp_amou := ln_sum - ln_rec_amou;
	UPDATE GSM_CUST SET BALANCE = BALANCE - ln_rec_amou, 
			    UNUSE_AMOUNT = UNUSE_AMOUNT + ln_temp_amou
	 WHERE CUST_ID = as_cust_id;

	OPEN c_inv_no;
	ls_debug := 'Fetch C_inv_no Error!!!';
	FETCH c_inv_no into ls_invno;
	CLOSE c_inv_no;
	ls_debug := 'Insert gsm_abn_opr Error!!!';
	INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
		FAULT_OPR,INV_NO,AMOUNT,CUST_ID,DESCRIPT )  
	VALUES ( SYSDATE,'A1',as_site,as_opr,ls_opr,ls_invno,
		ln_rec_amou,as_cust_id,'删除交费记录' );

	COMMIT;

	ls_debug := 'Select status, gsmno error!!!';
	SELECT STATUS, GSM_NO, CUST_TYPE into ls_status, ls_gsmno, ls_custtype
	  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ls_status = 'A' AND ls_custtype = 'N'	THEN
		ls_debug := 'Select L-status amount Error!!!';
		SELECT NVL(SUM(amount),0) INTO ln_temp FROM DEBIT_NOTE
		 WHERE CUST_ID = as_cust_id AND SETTLE_FLAG = 'N' AND
		       DEBIT_TYPE = 'D' AND DEBIT_DATE < ADD_MONTHS(TRUNC(SYSDATE,'MON'),-1);
		IF ln_temp > 0	then
			UPDATE GSM_CUST SET STATUS = 'L' WHERE CUST_ID = as_cust_id;
			COMMIT;
			sp_gsm_post(ls_gsmno, 'N', as_opr, v_resp, v_rtext);
		END IF;
	END IF;

/* Normal End 
	END IF; */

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