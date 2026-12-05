-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_OPEN_PRICE
*    Created by: Robert  97.06.20
*    Last Updated:	KEVIN 98.9.4 MODIFY FIELD assure_amount-->guarant_amount for 
*    update tmp_gsm_cust
*    modify by kevin 98.12.15 for guarant_amount--fee_type=29
*    modify by kevin 98.12.22 add a fee_type=30 for 无委工本费
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_open_price(
	as_cust_id	IN	tmp_gsm_cust.cust_id%TYPE,
	as_debit_id	OUT	tmp_debit_note_det.debit_id%TYPE,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_debug	VARCHAR2(100);
ls_model_code	VARCHAR2(15);
ls_open_type	VARCHAR2(1);
ls_debit_id	VARCHAR2(8);
ls_status	VARCHAR2(1);
ls_site		VARCHAR2(3);
ls_gsm_no	VARCHAR2(10);
ls_serial_no	VARCHAR2(20);
ls_temp		VARCHAR2(20);
ls_grt_certno	VARCHAR2(15);
ls_certno	VARCHAR2(15);
ls_errgsmno	VARCHAR2(10);

ln_mob_price	NUMBER;
ln_fit_price	NUMBER;
ln_temp_price	NUMBER;
ln_sum		NUMBER;
ln_count	NUMBER;
ln_temp		NUMBER;
ls_idd          VARCHAR2(1);   --ADD KEVIN

	CURSOR c_latepay_cust IS
		SELECT GSM_NO FROM GSM_CUST
		 WHERE STATUS = 'L' AND CERT_NO = ls_certno;

BEGIN

/*	ls_debug := 'Select gsm_num_del error!!!';
	SELECT COUNT(*) into ln_count FROM GSM_NUM_DEL;
	IF ln_count = 0	THEN
		ai_respcode := -11;
		as_resptext := '本公司开户已超额，不允许新开户';
		return;
	END IF;*/

	ls_debug := 'Select gsm_no Error!!!';
	SELECT GSM_NO, CERT_NO into ls_gsm_no, ls_certno FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	ls_debug := 'Select tran_site Error!!!';
	SELECT OPEN_SITE into ls_site FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	
	IF ls_site <> 'M11'	THEN
		SELECT COUNT(*) into ln_temp FROM GSM_CUST;
		IF ln_temp >= 53443	THEN
			ai_respcode := -11;
			as_resptext := '本公司开户已超额，不允许新开户';
			return;
		END IF;
	END IF;

	ls_errgsmno := '';
	OPEN c_latepay_cust;
	FETCH c_latepay_cust into ls_errgsmno;
	CLOSE c_latepay_cust;
	IF ls_errgsmno <> ''	THEN
		ai_respcode := -11;
		as_resptext := '该客户欠费停机!!!手机号码为'||ls_errgsmno;
		return;
	END IF;

	ls_debug := 'Select debit_id Error!!!';
	select gsm_debit_id_seq.nextval into ls_debit_id from dual;

	/* 选号费 */
	ls_debug := '手机号码错误!!!';
	SELECT NVL(CHOOSE_FEE,0), STATUS, TRAN_SITE into ln_temp_price, ls_status, ls_temp
	  FROM GSM_NUM WHERE GSM_NO = ls_gsm_no;
	IF ls_status <> 'A'	THEN
		ai_respcode := -11;
		as_resptext := '该号码不可用!!!';
		return;
	END IF;
	IF ls_temp <> ls_site AND ls_temp <> 'ALL'	THEN
		ai_respcode := -11;
		as_resptext := '该号码不属于该营业点!!!';
		return;
	END IF;
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det choose_num_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'61',ln_temp_price,'个', 1,ln_temp_price);
	END IF;

	/* 机费, 检测费, 保险费 */
	ls_debug := 'Select open_type Error!!!';
	SELECT OPEN_TYPE into ls_open_type FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ls_open_type = 'W'	THEN
		ls_model_code := 'MZDJ';
	ELSE
		ls_debug := '机身码错误!!!';
		SELECT MODEL_CODE, M.STATUS, M.TRAN_SITE into ls_model_code, ls_status, ls_temp
		  FROM TMP_GSM_CUST T,MOBILE M
		 WHERE T.SERIAL_NO = M.SERIAL_NO AND CUST_ID = as_cust_id;
		IF ls_status <> 'A'	THEN
			ai_respcode := -12;
			as_resptext := '该手机不可售!!!';
			return;			
		END IF;
		IF ls_temp <> ls_site	THEN
			ai_respcode := -12;
			as_resptext := '该手机不属于该营业点!!!';
			return;
		END IF;
	END IF;
	ls_debug := 'Select mobile_price Error!!!';
	SELECT NVL(MOB_PRICE,0), NVL(FIT_PRICE,0) into ln_mob_price, ln_fit_price
	  FROM MOBILE_PRICE WHERE MODEL_CODE = ls_model_code;
	IF ln_mob_price > 0	THEN
		ls_debug := 'Insert debit_not_det mob_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'01',ln_mob_price,'台', 1,ln_mob_price);
	END IF;
	IF ln_fit_price > 0	THEN
		ls_debug := 'Insert debit_not_det fitting_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'07',ln_fit_price,'个', 1,ln_fit_price);
	END IF;
	ls_debug := 'Select ensure_com_id Error!!!';
	SELECT ENSURE_COM_ID into ls_temp FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	IF NOT (ls_temp IS NULL) THEN
		ls_debug := 'Select ensure_price Error!!!';
		SELECT NVL(ENSURE_PRICE,0) into ln_temp_price FROM ENSURE_COM_PRICE
		 WHERE ENSURE_COM_ID = ls_temp AND MODEL_CODE = ls_model_code;
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det ensure_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'71',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
	END IF;
	ls_temp := null;

	/* 初装费 */
	ls_debug := 'Select first_price Error!!!';
	SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '02';
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det first_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'02',ln_temp_price,'个', 1,ln_temp_price);
	END IF;

	/* SIM卡费 */
	ls_debug := 'SIM卡号错误!!!';
	SELECT MODEL_CODE, S.STATUS, S.TRAN_SITE into ls_model_code, ls_status, ls_temp
	  FROM TMP_GSM_CUST T,SIM S
	 WHERE T.SIM_ID = S.SIM_ID AND CUST_ID = as_cust_id;
	IF ls_status <> 'A'	THEN
		ai_respcode := -12;
		as_resptext := '该SIM卡不可售!!!';
		return;			
	END IF;
	IF ls_temp <> ls_site	THEN
		ai_respcode := -12;
		as_resptext := '该SIM卡不属于该营业点!!!';
		return;
	END IF;
	IF SUBSTRB(ls_model_code, 4) <> SUBSTRB(ls_gsm_no,1,6)	THEN
		ai_respcode := -12;
		as_resptext := '该SIM卡与号码段不符!!!'||ls_model_code;
		return;
	END IF;
	ls_debug := 'Select SIM_price Error!!!';
	SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '04';
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det SIM_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'04',ln_temp_price,'个', 1,ln_temp_price);
	END IF;
	/* 无管费 */
	ls_debug := 'Select manager_price Error!!!';
	SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '05';
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det manager_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'05',ln_temp_price,'年', 1,ln_temp_price);
	END IF;

	/* 国际漫游登记费 */
	ls_debug := 'Select roaming Error!!!';
	SELECT ROAMING into ls_temp FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ls_temp = 'Y'	THEN
		ls_debug := 'Select roaming_price Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '19';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det roaming_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'19',ln_temp_price,'个', 1,ln_temp_price);
		END IF;
	END IF;
	ls_temp := null;

	/* 办持机证费 */
/*	ls_debug := 'Select hold_card_id Error!!!';
	SELECT HOLD_CARD_ID into ls_temp FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	IF NOT (ls_temp IS NULL) THEN
		ls_debug := 'Select hold_card_price Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '25';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det hold_card_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'02',ln_temp_price,'个', 1,ln_temp_price);
		END IF;
	END IF;
	ls_temp := null;*/

	/* 无委工本费 add kevin 98.12.22 */
	ls_debug := 'Select 无委工本费 Error!!!';
	SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '30';
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det first_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'30',ln_temp_price,'次', 1,ln_temp_price);
	END IF;
        --end add

	/* 担保费 */
	ls_debug := 'LOCATION_TYPE, GRT_CERT_NO,idd!!!';
	SELECT LOCATION_TYPE, GRT_CERT_NO,idd
         into ls_temp, ls_grt_certno,ls_idd FROM TMP_GSM_CUST
	 WHERE CUST_ID = as_cust_id;
	ls_debug := 'Select GSM_GUARANT Error!!!';
        --add by kevin 98.11.04
        if ls_temp<>'L' then
	--SELECT NVL(ASSURE_PRICE,0) into ln_temp_price FROM ASSURE_PRICE
	 --WHERE location_type = ls_temp;
        SELECT TO_NUMBER(parm_val) INTO ln_temp_price FROM sys_parm
        WHERE parm_seg='GSM_GUARANT' and parm_name=ls_idd;    --add by kevin 98.11.04
	IF ln_temp_price > 0	THEN
		ls_debug := 'Insert debit_not_det hold_card_price Error!!!';
		INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		VALUES (ls_debit_id,'29',ln_temp_price,'个', 1,ln_temp_price);
		UPDATE TMP_GSM_CUST SET GUARANT_AMOUNT = ln_temp_price + NVL(GUARANT_AMOUNT,0)
		 WHERE CUST_ID = as_cust_id;
	END IF;
        end if;
        --end kevin
	COMMIT;
	as_debit_id := ls_debit_id;
	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;

/
