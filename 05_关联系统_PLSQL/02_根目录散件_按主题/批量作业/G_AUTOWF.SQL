-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_AUTOPAY_CREATE_FILE
*    Created by: Robert  97.09.16
*    Last Updated:	 98.03.02
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_autopay_create_file(
	as_autocode1	IN	VARCHAR2,
	as_autocode2	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ls_custid	VARCHAR2(15);
ls_name		VARCHAR2(60);
ls_bank		VARCHAR2(3);
ls_account	VARCHAR2(25);
ls_paycom	VARCHAR2(60);
ls_autocode	VARCHAR2(8);

ld_amount	NUMBER;
ld_unuse_amount	NUMBER;
ld_sum_inv	NUMBER;

ln_temp		NUMBER;
ln_sum		NUMBER;

	CURSOR c_gsm_autopay_outport IS
		SELECT G.GSM_NO, USER_NAME, AUTOPAY_BANK, AUTOPAY_BANK_ACCOUNT,
			 G.CUST_ID, AUTOPAY_CODE, NVL(UNUSE_AMOUNT,0), AMOUNT
		  FROM  DEBIT_NOTE D, GSM_CUST G
		 WHERE  D.CUST_ID = G.CUST_ID AND CUST_TYPE <> 'I' AND
			D.SETTLE_FLAG = 'N' AND LOCATION_TYPE <> 'H' AND
			DEBIT_TYPE = 'D' AND AMOUNT > 0 AND
			AUTOPAY_CODE like as_autocode1 AND
			AUTOPAY_CODE not like as_autocode2 and
			(AUTOPAY_BANK IS NOT NULL OR AUTOPAY_BANK <> '') AND
			(AUTOPAY_BANK_ACCOUNT IS NOT NULL OR AUTOPAY_BANK_ACCOUNT <> '')
		 ORDER BY G.GSM_NO,DEBIT_DATE;

BEGIN
	ls_debug := 'Delete tmp_autopay_date Error!!!';
	DELETE TMP_AUTOPAY_DATA;
	COMMIT;

	ls_debug := 'Open c_gsm_autopay_outport error!!!';
	OPEN c_gsm_autopay_outport;
	LOOP
		ls_bank := NULL;
		ls_account := NULL;
		ls_paycom := NULL;
		ls_debug := 'Fetch c_gsm_autopay_outport error!!!';
		FETCH c_gsm_autopay_outport into ls_custid, ls_name, ls_bank,
			ls_account, ls_paycom, ls_autocode, ld_unuse_amount, ld_amount;
		EXIT WHEN c_gsm_autopay_outport%NOTFOUND;
/*		IF ls_paycom IS NULL OR ls_paycom = ''	THEN
			ls_paycom := ls_name;
		END IF;*/
		IF ld_unuse_amount > 0	THEN
			ls_debug := 'Select debit_note Error!!!';
			select NVL(sum(amount),0) into ld_sum_inv from debit_note
			 where cust_id = ls_paycom and debit_type = 'I' and settle_flag='N';
			IF ld_sum_inv = 0	THEN
				SELECT NVL(SUM(AMOUNT),0) into ln_temp FROM TMP_AUTOPAY_DATA
				 WHERE CUST_ID = ls_custid;
				IF ln_temp = 0	then
					IF ld_unuse_amount < ld_amount	THEN
						ld_amount := ld_amount - ld_unuse_amount;
					ELSE
						as_resptext := '¿Í»§' || ls_custid || '½áËã´íÎó!!!'||to_char(ld_unuse_amount)||','||to_char(ld_amount);
						ai_respcode := -1100;
						RETURN;
					END IF;
				END IF;
			END IF;
		END IF;
		ls_debug := 'Insert tmp_autopay_data Error!!!';
--		SELECT SUBSTR(ls_paycom,0,20) INTO ls_paycom FROM DUAL;
		INSERT INTO TMP_AUTOPAY_DATA ( CUST_ID, BANK, BANK_ACCOUNT, AMOUNT,   
			FLAG, USER_NAME, AUTOPAY_CODE )  
		VALUES (ls_custid,ls_bank,ls_account,ld_amount,'X',ls_paycom,ls_autocode)  ;
		ls_debug := 'Update gsm_cust autopay_flag error!!!';
		UPDATE GSM_CUST SET AUTOPAY_FLAG = 'Y' WHERE GSM_NO = ls_custid;
		COMMIT;
	END LOOP;
	CLOSE c_gsm_autopay_outport;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/