-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_gsm_insert_open_fee (
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_custid	VARCHAR2(10);
ls_debitid	VARCHAR2(8);
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);

ld_debitdate	DATE;

v_resp		NUMBER;
v_rtext		VARCHAR2(500);

	CURSOR c_cust_stop IS
		SELECT D.CUST_ID, MIN(DEBIT_DATE)
		  FROM debit_note d, gsm_cust g
		 WHERE D.CUST_ID = G.CUST_ID AND STATUS = 'L' AND
			 SETTLE_FLAG = 'N' AND DEBIT_TYPE = 'D'
		 GROUP BY D.CUST_ID ORDER BY D.CUST_ID;
BEGIN

	ls_debug := 'Open c_cust_stop error!!!';
	OPEN c_cust_stop;
	LOOP
		FETCH c_cust_stop into ls_custid, ld_debitdate;
		EXIT WHEN c_cust_stop%NOTFOUND;

		ls_debug := 'Select debit_id error!!!';
		SELECT DEBIT_ID into ls_debitid FROM DEBIT_NOTE
		 WHERE CUST_ID = ls_custid AND SETTLE_FLAG = 'N' AND
			DEBIT_DATE = ld_debitdate;
		ls_debug := 'Update debit_note error!!!';
		UPDATE DEBIT_NOTE SET AMOUNT = AMOUNT + 100 WHERE DEBIT_ID = ls_debitid;
		ls_debug := 'Insert debit_note_det error!!!';
		INSERT INTO DEBIT_NOTE_DET
			( DEBIT_ID, FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE)  
		VALUES ( ls_debitid, '14', 100, '´Î', 1, 100) ;

		COMMIT;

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