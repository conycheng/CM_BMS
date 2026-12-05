-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_STOP
*    Created by: Robert  97.11.27
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_stop (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_custid	VARCHAR2(15);
ls_gsmno	VARCHAR2(10);
ls_tranid	VARCHAR2(10);
ls_debitid	VARCHAR2(8);

ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ln_montha	NUMBER;
ln_datea	NUMBER;
ln_extday	NUMBER;
ln_count	NUMBER;
ln_openfee	NUMBER;

v_resp		NUMBER;
v_rtext		VARCHAR2(500);

	CURSOR c_cust_stop IS
--除公务机及已停机的客户和香港客户；
		SELECT GSM_NO, G.CUST_ID FROM DEBIT_NOTE D, GSM_CUST G
		 WHERE D.CUST_ID = G.CUST_ID AND STATUS = 'A' AND LOCATION_TYPE <> 'H' AND
		       SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D' AND AMOUNT > 0 AND
		       (TRUNC(ADD_MONTHS(DEBIT_DATE,ln_montha),'MON') + ln_datea + NVL(EXT_DAY,0)) <= SYSDATE AND
		       CUST_TYPE <> 'I'
		 GROUP BY GSM_NO, G.CUST_ID;	

	CURSOR c_open_fee IS
		SELECT D.DEBIT_ID FROM DEBIT_NOTE_DET D, DEBIT_NOTE N
		 WHERE D.DEBIT_ID = N.DEBIT_ID AND CUST_ID = ls_custid AND
			SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D' AND AMOUNT > 0 AND
			FEE_TYPE = '14';

BEGIN

	ln_count := 0;
	ls_debug := 'Select sys_parm error!!!';
	SELECT TO_NUMBER(SUBSTRB(PARM_VAL,1,2)), (TO_NUMBER(SUBSTRB(PARM_VAL,3,2)) - 1)
		 into ln_montha, ln_datea
	  FROM SYS_PARM WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'GSM_STOP_PARM';

	ls_debug := 'Open c_cust_stop error!!!';
	OPEN c_cust_stop;
	LOOP

		ln_count := ln_count + 1;
		IF ln_count > 3000	THEN
			EXIT;
		END IF;
		ls_debug := 'Fetch c_cust_stop error!!!';
		FETCH c_cust_stop into ls_gsmno, ls_custid;
		EXIT WHEN c_cust_stop%NOTFOUND;

		ls_debug := 'Update gsm_cust error!!!';
		UPDATE GSM_CUST SET STATUS = 'L', STOP_DATE = SYSDATE
		 WHERE CUST_ID = ls_custid;
		ls_debug := 'Select Tran_id Error!!!';
		select gsm_tran_id_seq.nextval into ls_tranid from dual;
		ls_temp := '';
		OPEN c_open_fee;
		FETCH c_open_fee into ls_temp;
		CLOSE c_open_fee;
		IF ls_temp = '' or ls_temp is null	THEN
			ls_debug := 'Select Debit_id error!!!';
			SELECT DEBIT_ID into ls_debitid FROM DEBIT_NOTE
			 WHERE CUST_ID = ls_custid AND SETTLE_FLAG = 'N' AND
				DEBIT_TYPE = 'D' AND AMOUNT > 0 AND DEBIT_DATE = 
			 	( SELECT MIN(DEBIT_DATE) FROM DEBIT_NOTE
				 WHERE CUST_ID = ls_custid AND SETTLE_FLAG = 'N' AND
					DEBIT_TYPE = 'D' AND AMOUNT > 0 );
			ls_debug := 'Select price error!!!';
			SELECT PRICE into ln_openfee FROM GSM_FEE_PRICE WHERE FEE_TYPE = '14';
			ls_debug := 'Update debit_note error!!!';
			UPDATE DEBIT_NOTE SET AMOUNT = AMOUNT + ln_openfee
			 WHERE DEBIT_ID = ls_debitid;
			ls_debug := 'Insert Debit_note_det error!!!';
			INSERT INTO DEBIT_NOTE_DET
				( DEBIT_ID, FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE)  
			VALUES ( ls_debitid, '14', ln_openfee, '次', 1, ln_openfee) ;
			UPDATE GSM_CUST SET BALANCE = BALANCE - ln_openfee 
			 WHERE CUST_ID = ls_custid;
		END IF;
		ls_debug := 'Insert Gsm_Tran Error!!! '||ls_gsmno ;
		INSERT INTO GSM_TRAN
		 (GSM_TRAN_ID, CUST_ID, TRAN_TYPE, 
			TRAN_DATE, DESCRIPT, OPR, TRAN_SITE, FLAG, debit_id)
		VALUES (ls_tranid, ls_custid, '51', sysdate, '系统后台欠费停机',
			 'BMS', '1ZL', 'Y', ls_debitid);
		COMMIT;

		ls_debug := 'Call sp_gsm_post Error!!! '||ls_gsmno;
		sp_gsm_post(ls_gsmno, 'N', 'BMS', v_resp, v_rtext);

	END LOOP;
	CLOSE c_cust_stop;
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
