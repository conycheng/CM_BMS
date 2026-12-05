-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_ASSURE_AMOUNT
*    Created by: Robert  97.11.25
*    Last Updated:kevin 98.12.22 强制停机但交了
*     话费保证金，则直接开机
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_assure_amount(
	as_cust_id	IN	VARCHAR2,
	as_tran_site	IN	VARCHAR2,
	as_opr		IN	VARCHAR2,
	ad_amount	IN	NUMBER,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(60);
ls_status	VARCHAR2(1);

ls_tranid	VARCHAR2(10);
ls_debitid	VARCHAR2(10);
ls_receiptid	VARCHAR2(10);
ld_assure	NUMBER;

ls_p_gsmno	VARCHAR2(10);
v_rtext		VARCHAR2(100);
v_resp		NUMBER;

BEGIN

	ls_debug := 'Select post_gsm_no Error!!!';
	SELECT GSM_NO, STATUS, NVL(ASSURE_AMOUNT,0) into ls_p_gsmno, ls_status, ld_assure
	  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ld_assure + ad_amount < 0	THEN
		ai_respcode := -1001;
		as_resptext := '退压金金额错误!!!';
		RETURN;
	END IF;

	ls_debug := 'Select Tran_id Error!!!';
	select gsm_tran_id_seq.nextval into ls_tranid from dual;
	ls_debug := 'Select debit_id Error!!!';
	select gsm_debit_id_seq.nextval into ls_debitid from dual;
	ls_debug := 'Select receipt_id Error!!!';
	select gsm_receipt_no_seq.nextval into ls_receiptid from dual;

	ls_debug := 'Update Gsm_cust Error!!!';
	UPDATE GSM_CUST SET ASSURE_AMOUNT = NVL(ASSURE_AMOUNT,0) + ad_amount
	 WHERE CUST_ID = as_cust_id;
	IF ld_assure + ad_amount < 500		THEN
		UPDATE GSM_CUST SET LIMIT_AMOUNT = 1500 
		 WHERE CUST_ID = as_cust_id;
	ELSE
		UPDATE GSM_CUST SET LIMIT_AMOUNT = ASSURE_AMOUNT + 1000 
		 WHERE CUST_ID = as_cust_id;
	END IF;

	ls_debug := 'Insert debit_note Error!!!';
	INSERT INTO DEBIT_NOTE  
		( DEBIT_ID, CUST_ID,DEBIT_TYPE,SETTLE_FLAG,SETTLE_DATE,   
		  AMOUNT,OPR,TRAN_SITE,TRAN_DATE )  
	VALUES ( ls_debitid, as_cust_id, 'I', 'Y', SYSDATE, ad_amount,
		 as_opr, as_tran_site, SYSDATE )  ;
	ls_debug := 'Insert debit_note_det Error!!!';
	INSERT INTO DEBIT_NOTE_DET  
		( DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY, FEE)  
	VALUES ( ls_debitid, '26', ad_amount, '个', 1, ad_amount )  ;
	ls_debug := 'Insert Receipt Error!!!';
	INSERT INTO RECEIPT  
		( RECEIPT_NO, CUST_ID, PAY_TYPE, AMOUNT, FLAG, TRAN_DATE, TRAN_SITE, OPR )  
	VALUES ( ls_receiptid, as_cust_id, 'C', ad_amount, 'C', SYSDATE, as_tran_site, as_opr);
 	ls_debug := 'Insert Receipt_det Error!!!';
	INSERT INTO RECEIPT_DET  
		( RECEIPT_NO, FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE)  
	VALUES ( ls_receiptid, '26', ad_amount, '个', 1, ad_amount )  ;
	ls_debug := 'Insert debit_receipt_rel Error!!!';
	INSERT INTO DEBIT_RECEIPT_REL 
		( DEBIT_ID, RECEIPT_NO)
	VALUES ( ls_debitid, ls_receiptid );
	ls_debug := 'Insert gsm_tran Error!!!';
	INSERT INTO GSM_TRAN
		( GSM_TRAN_ID, CUST_ID, TRAN_TYPE, TRAN_DATE,   
		  DESCRIPT, OPR, TRAN_SITE, FLAG, DEBIT_ID )  
	VALUES ( ls_tranid, as_cust_id, '42', SYSDATE, '交保证金', as_opr,   
		 as_tran_site, 'Y', ls_debitid )  ;
	ls_debug := 'Insert gsm_tran_value Error!!!';
	INSERT INTO GSM_TRAN_VALUE
		( GSM_TRAN_ID, TABLE_NAME, FIELD_NAME, OLD_VALUE, NEW_VALUE)
	VALUES ( ls_tranid, 'GSM_CUST', 'ASSURE_AMOUNT', ld_assure, (ad_amount + ld_assure));
--add kevin 98.12.22
	IF ls_status = 'F' and ad_amount>0	THEN
                select gsm_tran_id_seq.nextval into ls_tranid from dual;
		ls_debug := 'Insert gsm_tran_value Error!!!';
                INSERT INTO GSM_TRAN(gsm_tran_id,cust_id,tran_type,tran_date,descript,
                                     opr,tran_site,flag,debit_id)
                VALUES (ls_tranid,as_cust_id,'22',SYSDATE,'交话费保证金后开机',as_opr,
                        as_tran_site,'Y',ls_debitid);
		INSERT INTO GSM_TRAN_VALUE
			( GSM_TRAN_ID, TABLE_NAME, FIELD_NAME, OLD_VALUE, NEW_VALUE)
		VALUES ( ls_tranid, 'GSM_CUST', 'STATUS', 'F', 'A');
		UPDATE GSM_CUST SET STATUS = 'A' WHERE CUST_ID = as_cust_id;
	END IF;

	COMMIT;

	IF ls_status = 'F' and ad_amount>0 THEN
		sp_gsm_post(ls_p_gsmno, 'A', as_opr, v_resp, v_rtext);
	END IF;
--end kevin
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