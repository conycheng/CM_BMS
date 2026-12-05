-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_AUTOPAY_READ_FILE
*    Created by: Robert  97.09.18
*    Last Updated:	 98.03.02
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_autopay_read_file(
	as_gsmno	IN	VARCHAR2,
	as_bank		IN	VARCHAR2,
	as_account	IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	as_user_id	IN	VARCHAR2,
	an_amount	IN	NUMBER,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_custid	VARCHAR2(15);

ls_receiptno	VARCHAR2(10);

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

BEGIN

	ls_debug := 'Select cust_id Error!!!';
	SELECT CUST_ID into ls_custid FROM GSM_CUST 
	 WHERE GSM_NO = as_gsmno;	

	ls_debug := 'Select receipt_no Error!!!';
	select gsm_receipt_no_seq.nextval into ls_receiptno from dual;

	ls_debug := 'Insert tmp_receipt Error!!!';
	INSERT INTO TMP_RECEIPT  
      	( RECEIPT_NO, CUST_ID, PAY_TYPE, AMOUNT, BANK, BANK_ACCOUNT,   
      		FLAG, TRAN_DATE, TRAN_SITE, OPR )  
	VALUES ( ls_receiptno, ls_custid, 'A', an_amount,  
		as_bank, as_account, 'C', sysdate, as_site, as_user_id )  ;
	commit;

	ls_debug := 'Call sp_gsm_receipt Error!!!';
        sp_gsm_receipt(ls_custid, v_resp, v_rtxt);
	IF v_resp <> 0	THEN
		ai_respcode := v_resp;
		as_resptext := v_rtxt;
		RETURN;
	END IF;
	ls_debug := 'Update gsm_cust autopay_flag error!!!';
	UPDATE GSM_CUST SET AUTOPAY_FLAG = 'N' WHERE CUST_ID = ls_custid;
	commit;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/