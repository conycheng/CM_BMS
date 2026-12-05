-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_MONTH_SETTLE
*    Created by:	Robert 97.07.29
*    Last Updated:	Robert 98.02.18
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_month_settle(
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_debit_id	VARCHAR2(8);

ls_cust_id	VARCHAR2(10);
ls_status	VARCHAR2(1);
ls_display	VARCHAR2(1);
ls_confine	VARCHAR2(1);
ls_forward	VARCHAR2(1);
ls_wait		VARCHAR2(1);
ls_three	VARCHAR2(1);
ls_shortnews	VARCHAR2(1);
ls_fax		VARCHAR2(1);
ls_voice	VARCHAR2(1);
ls_meeting	VARCHAR2(1);
ls_cal		VARCHAR2(1);
ls_data		VARCHAR2(1);

--temp
ls_opendate	VARCHAR2(10);
ls_gsmno	VARCHAR2(10);
--end 

ln_temp		NUMBER;
ln_sum		NUMBER;
ln_count	NUMBER;

ld_opendate	DATE;
ld_sysdate	DATE;

	CURSOR c_cust_id IS
	SELECT CUST_ID, STATUS, NVL(CALL_DISPLAY,'N'), NVL(CALL_CONFINE,'N'), 
		NVL(CALL_FORWARD,'N'), NVL(CALL_WAIT,'N'), NVL(CALL_THREE,'N'),
		NVL(CALL_SHORTNEWS,'N'), NVL(CALL_FAX,'N'), NVL(CALL_VOICE,'N'),
		NVL(CALL_MEETING,'N'), NVL(CALL_CAL,'N'), NVL(CALL_DATA,'N')
	  FROM GSM_CUST ORDER BY CUST_ID;

BEGIN

	DELETE BMS_VMS_CALL;
	COMMIT;
	UPDATE VMS_AGENDA SET START_FLAG = '0';
	COMMIT;	
	DELETE MONTH_DEBIT_NOTE_DET;
	COMMIT;
	DELETE MONTH_DEBIT_NOTE;
	COMMIT;

	ln_count := 0;
	OPEN c_cust_id;
	LOOP
		ln_sum := 0;
		FETCH c_cust_id into ls_cust_id, ls_status, ls_display, ls_confine,
			ls_forward, ls_wait, ls_three, ls_shortnews, ls_fax, ls_voice,
			ls_meeting, ls_cal, ls_data;
		EXIT WHEN c_cust_id%NOTFOUND;

	/* Insert debit_note */
	ls_debug := 'Select debit_id Error!!!';
	select gsm_debit_id_seq.nextval into ls_debit_id from dual;
	ls_debug := 'Insert month_debit_note Error!!!';
	INSERT INTO MONTH_DEBIT_NOTE ( DEBIT_ID, CUST_ID, DEBIT_TYPE, SETTLE_FLAG,   
		AMOUNT, DEBIT_DATE, OPR, TRAN_SITE, TRAN_DATE ) 
	VALUES ( ls_debit_id,ls_cust_id,'D','N',0,
		trunc(add_months(sysdate,-1),'MON'),'BMS','1ZL',SYSDATE);

	/* 月无管费 */
	ls_debug := 'Select manager_fee Error!!!';
	SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
	 WHERE FEE_TYPE = '06';
	IF ln_temp > 0	THEN
		ln_sum := ln_sum + ln_temp;
		INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
			UNIT, QTY, FEE )  
		VALUES ( ls_debit_id, '06', ln_temp, '月', 1, ln_temp );
	END IF;

	/* 基本月服务费, 占号费 */

--临时免特服费；
	SELECT TO_CHAR(OPEN_DATE, 'YYYY.MM.DD'), SUBSTR(GSM_NO, 1,6)
	  into ls_opendate, ls_gsmno
	  FROM GSM_CUST WHERE CUST_ID = ls_cust_id;
--end ++ 98.04.29;	


--TEMP ADD LIC_FEE;
/*	IF ls_opendate < '1999.01.01'	THEN
		ln_temp := 50;
		ln_sum := ln_sum + ln_temp;
		INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
			UNIT, QTY, FEE )  
		VALUES ( ls_debit_id, '05', ln_temp, '年', 1, ln_temp );
	END IF;  */
--END ++98.04.29;

	SELECT OPEN_DATE into ld_opendate FROM GSM_CUST
	 WHERE CUST_ID = ls_cust_id;
	SELECT (ADD_MONTHS(TRUNC(SYSDATE,'MON'),-2) + 20) into ld_sysdate FROM DUAL;
	IF ld_opendate <= ld_sysdate	THEN
		IF ls_status = 'S'	THEN
			SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
			 WHERE FEE_TYPE = '13';
			ln_sum := ln_sum + ln_temp;
			INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
				UNIT, QTY, FEE )  
			VALUES ( ls_debit_id, '13', ln_temp, '月', 1, ln_temp );
		ELSE
			SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
			 WHERE FEE_TYPE = '03';
			ln_sum := ln_sum + ln_temp;
			INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
				UNIT, QTY, FEE )  
			VALUES ( ls_debit_id, '03', ln_temp, '月', 1, ln_temp );
			
--		IF ls_opendate < '1998.03.01' or ls_opendate >= '1998.04.01' or (ls_gsmno <> '139243' and ls_gsmno <> '138988' )	THEN
			/* 新业务月费 */
			IF ls_display = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '46';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '46', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_confine = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '48';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '48', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_forward = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '41';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '41', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_wait = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '44';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '44', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_three = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '42';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '42', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			/* IF ls_shortnews = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '51';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '51', ln_temp, '月', 1, ln_temp );
				END IF; 
			END IF;  */  --remove kevin 99.1.22
			IF ls_shortnews = 'C'	THEN       --kevin add 99.1.22
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '51';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '51', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;   --remove kevin 99.2.4 暂未收费,99.3.29 ok
			IF ls_shortnews = 'H'	THEN       --kevin add 99.5.11 95800配虚拟号
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '53';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '53', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;   --remove kevin 99.2.4 暂未收费,99.3.29 ok
			IF ls_fax = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '49';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '49', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_voice = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '52';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '52', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_meeting = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '43';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '43', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_cal = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '47';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '47', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
			IF ls_data = 'Y'	THEN
				SELECT NVL(PRICE,0) into ln_temp FROM GSM_FEE_PRICE
				 WHERE FEE_TYPE = '50';
				IF ln_temp > 0	THEN
					ln_sum := ln_sum + ln_temp;
					INSERT INTO MONTH_DEBIT_NOTE_DET ( DEBIT_ID, FEE_TYPE, UNIT_FEE, 
						UNIT, QTY, FEE )  
					VALUES ( ls_debit_id, '50', ln_temp, '月', 1, ln_temp );
				END IF;
			END IF;
--		END IF;
		END IF;
	END IF;
		UPDATE MONTH_DEBIT_NOTE SET AMOUNT = ln_sum
		WHERE DEBIT_ID = ls_debit_id;
		commit;
	END LOOP;
	CLOSE c_cust_id;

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