-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_SERVICE_FEE_INPORT
*    Created by: Robert  97.07.23
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_service_fee_inport(
	as_inport_type	IN	VARCHAR2,
	as_gsmno	IN	VARCHAR2,
	as_imsi		IN	VARCHAR2,
	as_opr		IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	al_converse	IN	NUMBER,
	ad_idd_fee	IN	NUMBER,
	ad_ddd_fee	IN	NUMBER,
	ad_mob_fee	IN	NUMBER,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_cust_id	VARCHAR2(15);
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_ddd_type	VARCHAR2(2);
ls_idd_type	VARCHAR2(2);
ls_mob_type	VARCHAR2(2);
ls_debit_id	VARCHAR2(8);

ln_temp		NUMBER;
ln_sum		NUMBER;
ln_fee		NUMBER;

	CURSOR c_cust_id IS
	SELECT CUST_ID FROM GSM_CUST WHERE GSM_NO = as_gsmno;

	CURSOR c_debit_id	IS
	SELECT DEBIT_ID FROM MONTH_DEBIT_NOTE WHERE CUST_ID = ls_cust_id;
BEGIN

	ls_debug := 'Open c_cust_id Error!!!';
	OPEN c_cust_id;
	ls_debug := 'Fetch c_cust_id Error!!!';
	FETCH c_cust_id into ls_cust_id;
	CLOSE c_cust_id;
	IF ls_cust_id IS NULL OR ls_cust_id = ''	THEN
		ai_respcode := -1100;
		as_resptext := 'Can not Find Gsm_no!!!';
		RETURN;
	END IF;

	ln_sum := ad_idd_fee + ad_ddd_fee + ad_mob_fee;
/*	IF ln_sum <= 0	THEN
		ai_respcode := -1101;
		as_resptext := 'FEE ERROR!!!';
		RETURN;
	END IF;*/

	IF as_inport_type = 'L'		THEN
		ls_mob_type := '84';
		ls_ddd_type := '85';
		ls_idd_type := '86';
	ELSIF as_inport_type = 'P'	THEN
		ls_mob_type := '87';
		ls_ddd_type := '88';
		ls_idd_type := '89';
	ELSIF as_inport_type = 'N'	THEN
		ls_mob_type := '90';
		ls_ddd_type := '91';
		ls_idd_type := '92';
	ELSIF as_inport_type = 'I'	THEN
		ls_mob_type := '93';
		ls_ddd_type := '94';
		ls_idd_type := '95';
	ELSIF substr(as_inport_type,1,1) = 'A'	THEN
		ls_mob_type := as_inport_type;
	ELSE
		ai_respcode := -1102;
		as_resptext := 'SYSTEM ERROR!!!';
		RETURN;
	END IF;

	ls_debug := 'Open c_debit_id Error!!!';
	OPEN c_debit_id;
	ls_debug := 'Fetch c_debit_id Error!!!';
	FETCH c_debit_id into ls_debit_id;
	CLOSE c_debit_id;
	IF ls_debit_id IS NULL OR ls_debit_id = ''	THEN
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		ls_debug := 'Insert month_debit_note Error!!!';
		INSERT INTO MONTH_DEBIT_NOTE ( DEBIT_ID, CUST_ID, DEBIT_TYPE, SETTLE_FLAG,
				SETTLE_DATE, AMOUNT, DEBIT_DATE , OPR , TRAN_SITE , TRAN_DATE )
		VALUES ( ls_debit_id, ls_cust_id, 'D', 'N', NULL, ln_sum,
			 trunc(add_months(sysdate,-1),'MON'), as_opr, as_site, SYSDATE)  ;
	ELSE
		ls_debug := 'Update month_debit_note Error!!!';
		UPDATE MONTH_DEBIT_NOTE SET AMOUNT = AMOUNT + ln_sum
		 WHERE DEBIT_ID = ls_debit_id;
	END IF;

	IF ad_idd_fee <> 0	THEN
		BEGIN
			ls_debug := 'Insert month_debit_note_det idd Error!!!';
			INSERT INTO MONTH_DEBIT_NOTE_DET  ( DEBIT_ID, FEE_TYPE,  UNIT, QTY, FEE)  
			VALUES ( ls_debit_id, ls_idd_type, '´Î', al_converse, ad_idd_fee)  ;
		EXCEPTION
			WHEN OTHERS THEN		
				UPDATE MONTH_DEBIT_NOTE_DET SET FEE = NVL(FEE,0) + ad_idd_fee
				 WHERE DEBIT_ID = ls_debit_id AND FEE_TYPE = ls_idd_type;
		END;	
	END IF;
	IF ad_ddd_fee <> 0	THEN
		BEGIN
			ls_debug := 'Insert month_debit_note_det ddd Error!!!';
			INSERT INTO MONTH_DEBIT_NOTE_DET  ( DEBIT_ID, FEE_TYPE,  UNIT, QTY, FEE)  
			VALUES ( ls_debit_id, ls_ddd_type, '´Î', al_converse, ad_ddd_fee)  ;
		EXCEPTION
			WHEN OTHERS THEN		
				UPDATE MONTH_DEBIT_NOTE_DET SET FEE = NVL(FEE,0) + ad_ddd_fee
				 WHERE DEBIT_ID = ls_debit_id AND FEE_TYPE = ls_ddd_type;
		END;	
	END IF;
	IF ad_mob_fee <> 0	THEN
		BEGIN
			ls_debug := 'Insert month_debit_note_det mobile Error!!!';
			INSERT INTO MONTH_DEBIT_NOTE_DET  ( DEBIT_ID, FEE_TYPE,  UNIT, QTY, FEE)  
			VALUES ( ls_debit_id, ls_mob_type, '´Î', al_converse, ad_mob_fee)  ;
		EXCEPTION
			WHEN OTHERS THEN		
				UPDATE MONTH_DEBIT_NOTE_DET SET FEE = NVL(FEE,0) + ad_mob_fee
				 WHERE DEBIT_ID = ls_debit_id AND FEE_TYPE = ls_mob_type;
		END;	
	END IF;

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