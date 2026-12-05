-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_LATE_FEE
*    Created by: Robert  97.12.21
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_late_fee (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_custid	VARCHAR2(15);
ls_tranid	VARCHAR2(10);
ls_debitid	VARCHAR2(8);
ls_memo		VARCHAR2(10);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ln_days		NUMBER;
ln_montha	NUMBER;
ln_datea	NUMBER;
ln_latefee	NUMBER;
ln_latedisc	NUMBER;
ln_openfee	NUMBER;
ln_opendisc	NUMBER;
ln_fee		NUMBER;
ln_sum		NUMBER;
ln_balance	NUMBER;

	CURSOR c_cust_late IS
--除公务机；
		SELECT G.CUST_ID, D.DEBIT_ID FROM DEBIT_NOTE D, GSM_CUST G
		 WHERE D.CUST_ID = G.CUST_ID AND SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D' AND AMOUNT > 0 AND
			 CUST_TYPE <> 'I' AND LOCATION_TYPE <> 'H' AND NVL(AUTOPAY_FLAG,'N') <> 'Y' AND
	       (TRUNC(ADD_MONTHS(DEBIT_DATE,ln_montha),'MON') + ln_datea + NVL(EXT_DAY,0)) <= SYSDATE;	

	CURSOR c_late_fee IS
	SELECT NVL(FEE,0), NVL(DISC_FEE,0) FROM DEBIT_NOTE_DET
	 WHERE DEBIT_ID = ls_debitid AND FEE_TYPE = '98';	

	CURSOR c_open_fee IS
	SELECT NVL(FEE,0), NVL(DISC_FEE,0) FROM DEBIT_NOTE_DET
	 WHERE DEBIT_ID = ls_debitid AND FEE_TYPE = '14';  --重开机费

BEGIN
	SELECT TO_CHAR(SYSDATE,'MM/DD/YY') into ls_memo FROM DUAL;

	ls_debug := 'Select sys_parm error!!!';
	SELECT TO_NUMBER(SUBSTRB(PARM_VAL,1,2)), (TO_NUMBER(SUBSTRB(PARM_VAL,3,2)) - 1)
		 into ln_montha, ln_datea
	  FROM SYS_PARM WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'GSM_LATE_FEE';

	ls_debug := 'Open c_cust_stop error!!!';
	OPEN c_cust_late;
	LOOP
		ls_debug := 'Fetch c_cust_stop error!!!';
		FETCH c_cust_late into ls_custid, ls_debitid;
		EXIT WHEN c_cust_late%NOTFOUND;

		SELECT NVL(AMOUNT,0),
		       to_number(TRUNC(SYSDATE,'DD') - add_months(TRUNC(DEBIT_DATE,'MON'),2)) + 1
		       into ln_sum, ln_days
		  FROM DEBIT_NOTE WHERE DEBIT_ID = ls_debitid;

		ln_opendisc := 0;
		ln_openfee := 0;
		OPEN c_open_fee;
		FETCH c_open_fee into ln_openfee, ln_opendisc;
		CLOSE c_open_fee;

		ln_latedisc := 0;
		ln_latefee := 0;
		OPEN c_late_fee;
		FETCH c_late_fee into ln_latefee, ln_latedisc;
		CLOSE c_late_fee;
		
		ln_fee := (ln_sum - ln_latefee - ln_openfee) * 0.003 * ln_days;
		SELECT ROUND(ln_fee, 2) into ln_fee FROM DUAL;
		IF ln_latefee = 0 AND ln_latedisc = 0	THEN
			INSERT INTO DEBIT_NOTE_DET
			( DEBIT_ID,FEE_TYPE,UNIT,QTY,FEE,MEMO )  
			VALUES ( ls_debitid, '98', '次', 1, ln_fee, ls_memo );
		ELSE
			UPDATE DEBIT_NOTE_DET SET FEE = ln_fee, DISC_FEE = 0, MEMO = ls_memo
			 WHERE DEBIT_ID = ls_debitid AND FEE_TYPE = '98';
		END IF;
		UPDATE DEBIT_NOTE SET AMOUNT = (ln_sum - ln_latefee) + ln_fee
		 WHERE DEBIT_ID = ls_debitid;
		ls_debug := 'Select balance error!!!';
		SELECT SUM(AMOUNT) into ln_balance FROM DEBIT_NOTE
		 WHERE CUST_ID = ls_custid AND SETTLE_FLAG = 'N';
		UPDATE GSM_CUST SET BALANCE = (-1 * ln_balance + NVL(UNUSE_AMOUNT,0) )
		 WHERE CUST_ID = ls_custid;
		COMMIT;

	END LOOP;
	CLOSE c_cust_late;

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