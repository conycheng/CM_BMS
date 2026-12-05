-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_RECOVER_MODIFY
*    Created by: Robert  97.7.14
*    Last Updated:kevin 98.12.14 add tran_type=42 for  recover guarant_amount
*    modify kevin 98.12.30 for recover modify base_fee fee_type='72'
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_recover_modify(
	as_cust_id	IN	gsm_cust.cust_id%TYPE,
	as_tran_id	IN	gsm_tran.gsm_tran_id%TYPE,
	as_opr		IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(100);
ls_field	VARCHAR2(60);
ls_tran_type	VARCHAR2(2);
ls_debit_id	VARCHAR2(10);
ls_receipt_no	VARCHAR2(10);
ls_opr		VARCHAR2(8);
ls_status	VARCHAR2(1);
ln_bzj          NUMBER(10,2);
ls_loc_type     VARCHAR2(1);

ls_user_type	VARCHAR2(1);
ls_user_name	VARCHAR2(60);
ls_zipcode	VARCHAR2(6);
ls_address	VARCHAR2(40);
ls_cert_no	VARCHAR2(15);
ls_cert_add	VARCHAR2(40);
ls_tele		VARCHAR2(20);
ls_contactor	VARCHAR2(8);
ls_clubcard_no	VARCHAR2(15);
ls_guarantor	VARCHAR2(8);
ls_grt_cert_no	VARCHAR2(15);
ls_grt_tele	VARCHAR2(20);
ls_grt_address	VARCHAR2(40);

ls_gsmno	VARCHAR2(10);
ls_serial_no	VARCHAR2(20);
ls_sim_id	VARCHAR2(22);
ls_hold_cardid	VARCHAR2(10);

ls_idd		VARCHAR2(1);
ls_roaming	VARCHAR2(1);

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

ls_passwd	VARCHAR2(8);

ls_bank		VARCHAR2(3);
ls_bank_account	VARCHAR2(25);
ls_com		VARCHAR2(60);
ls_code		VARCHAR2(8);

ln_sum		NUMBER;
ln_lim_amou	NUMBER;
ln_old_guarant  NUMBER;
ls_p_gsmno	VARCHAR2(10);
v_resp		NUMBER;
v_rtext		VARCHAR2(100);
ln_ass_amount   NUMBER;
ln_base         NUMBER;
ln_free_fee     NUMBER;
ln_free_time    NUMBER;
ld_tran_date    DATE;

	CURSOR c_gsm_tran_value	IS
	SELECT FIELD_NAME, OLD_VALUE FROM GSM_TRAN_VALUE
	 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST';

	CURSOR c_gsm_tran	IS
	SELECT FIELD_NAME, OLD_VALUE FROM GSM_TRAN_VALUE
	 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_BASE_FEE';

	CURSOR c_gsm_debit_receipt IS
	SELECT RECEIPT_NO FROM DEBIT_RECEIPT_REL WHERE DEBIT_ID = ls_debit_id;
BEGIN

	ls_debug := 'Select post_gsm_no Error!';
	SELECT GSM_NO into ls_p_gsmno FROM GSM_CUST
	 WHERE CUST_ID = as_cust_id;

	ls_debug := 'Select gsm_tran Error!!!';
	SELECT TRAN_TYPE, DEBIT_ID, OPR into ls_tran_type, ls_debit_id, ls_opr
	  FROM GSM_TRAN WHERE GSM_TRAN_ID = as_tran_id;

	ls_debug := 'Open c_gsm_debit_receipt Error!!!';
	OPEN c_gsm_debit_receipt;
	ls_debug := 'Fetch c_gsm_debit_receitp Error!!!';
	FETCH c_gsm_debit_receipt into ls_receipt_no;
	CLOSE c_gsm_debit_receipt;	
	IF LENGTH(ls_receipt_no) >= 2	then
		ai_respcode := -1008;
		as_resptext := '请先删除交费记录!!!';
		return;
	END IF;

	IF ls_tran_type = '21'	THEN
		ls_debug := 'Update gsm_cust status Error!!!';
		UPDATE GSM_CUST SET STATUS = 'A' WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '22'	THEN
		ls_debug := 'Select status Error!!!';
		SELECT OLD_VALUE into ls_temp FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND
			 TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'STATUS';
		ls_debug := 'Update gsm_cust status Error!!!';
		UPDATE GSM_CUST SET STATUS = ls_temp WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '23'	THEN
		ls_debug := 'Open c_gsm_tran_value Error!!!';
		OPEN c_gsm_tran_value;
		LOOP
			ls_debug := 'Fetch c_gsm_tran_value Error!!!';
			FETCH c_gsm_tran_value into ls_field, ls_temp;
			EXIT WHEN c_gsm_tran_value%NOTFOUND;
			IF ls_field = 'USER_TYPE'	THEN
				ls_user_type := ls_temp;
			ELSIF ls_field = 'USER_NAME'	THEN
				ls_user_name := ls_temp;
			ELSIF ls_field = 'HOLD_CARD_ID'	THEN
				ls_hold_cardid := ls_temp;
			ELSIF ls_field = 'PASSWORD'	THEN
				ls_passwd := ls_temp;
			ELSIF ls_field = 'CLUB_CARD_NO'	THEN
				ls_clubcard_no := ls_temp;
			ELSIF ls_field = 'ZIPCODE'	THEN
				ls_zipcode := ls_temp;
			ELSIF ls_field = 'ADDRESS'	THEN
				ls_address := ls_temp;
			ELSIF ls_field = 'CERT_NO'	THEN
				ls_cert_no := ls_temp;
			ELSIF ls_field = 'CERT_ADD'	THEN
				ls_cert_add := ls_temp;
			ELSIF ls_field = 'TELE'	THEN
				ls_tele := ls_temp;
			ELSIF ls_field = 'CONTACTOR'	THEN
				ls_contactor := ls_temp;
			ELSIF ls_field = 'GUARANTOR'	THEN
				ls_guarantor := ls_temp;
			ELSIF ls_field = 'GRT_CERT_NO'	THEN
				ls_grt_cert_no := ls_temp;
			ELSIF ls_field = 'GRT_TELE'	THEN
				ls_grt_tele := ls_temp;
			ELSIF ls_field = 'GRT_ADDRESS'	THEN
				ls_grt_address := ls_temp;
			ELSIF ls_field = 'AUTOPAY_BANK'	THEN
				ls_bank := ls_temp;
			ELSIF ls_field = 'AUTOPAY_BANK_ACCOUNT'	THEN
				ls_bank_account := ls_temp;
			ELSIF ls_field = 'AUTOPAY_COM'	THEN
				ls_com := ls_temp;
			ELSIF ls_field = 'AUTOPAY_CODE'	THEN
				ls_code := ls_temp;
--ADD BY KEVIN 98.10.14
                        ELSIF ls_field = 'GUARANT_AMOUNT' THEN
                                ln_bzj := TO_NUMBER(ls_temp);
                        ELSIF ls_field ='LOCATION_TYPE' THEN
                                ls_loc_type := ls_temp;
--END ADD 保证金      
			ELSE
				ai_respcode := -1009;
				as_resptext := ls_field||' Error!!!';
				return;			
			END IF;

		END LOOP;
		CLOSE c_gsm_tran_value;
		ls_debug := 'Update gsm_cust user_name Error!!!';
		UPDATE GSM_CUST SET USER_TYPE = ls_user_type, USER_NAME = ls_user_name,
				    HOLD_CARD_ID = ls_hold_cardid, PASSWORD = ls_passwd,
				    CLUB_CARD_NO = ls_clubcard_no,
				    ZIPCODE = ls_zipcode, ADDRESS = ls_address,
				    CERT_NO = ls_cert_no, CERT_ADD = ls_cert_add,
				    TELE = ls_tele, CONTACTOR = ls_contactor,
				    GUARANTOR = ls_guarantor, GRT_CERT_NO = ls_grt_cert_no,
				    GRT_TELE = ls_grt_tele, GRT_ADDRESS = ls_grt_address,
				    AUTOPAY_BANK = ls_bank, AUTOPAY_BANK_ACCOUNT = ls_bank_account,
				    AUTOPAY_COM = ls_com, AUTOPAY_CODE = ls_code,
                                    GUARANT_AMOUNT=ln_bzj,
                                    LOCATION_TYPE=ls_loc_type
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '24'	THEN

		sp_gsm_post(ls_p_gsmno, 'D', as_opr, v_resp, v_rtext);

		ls_debug := 'select old gsm_no Error!!!';
		SELECT OLD_VALUE, NEW_VALUE into ls_gsmno, ls_temp FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'GSM_NO';
		ls_debug := 'Update gsm_num Error!!!';
		UPDATE GSM_NUM SET STATUS = 'E' WHERE GSM_NO = ls_gsmno;
		UPDATE GSM_NUM SET STATUS = 'H' WHERE GSM_NO = ls_temp;
		ls_debug := 'Update gsm_cust gsm_no Error!!!';
		UPDATE GSM_CUST SET GSM_NO = ls_gsmno WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '25'	THEN
		ls_debug := 'Open c_gsm_tran_value Error!!!';
		OPEN c_gsm_tran_value;
		LOOP
			ls_debug := 'Fetch c_gsm_tran_value Error!!!';
			FETCH c_gsm_tran_value into ls_field, ls_temp;
			EXIT WHEN c_gsm_tran_value%NOTFOUND;
			IF ls_field = 'ZIPCODE'	THEN
				ls_zipcode := ls_temp;
			ELSIF ls_field = 'CLUB_CARD_NO'	THEN
				ls_clubcard_no := ls_temp;
			ELSIF ls_field = 'ADDRESS'	THEN
				ls_address := ls_temp;
			ELSIF ls_field = 'CERT_NO'	THEN
				ls_cert_no := ls_temp;
			ELSIF ls_field = 'CERT_ADD'	THEN
				ls_cert_add := ls_temp;
			ELSIF ls_field = 'TELE'	THEN
				ls_tele := ls_temp;
			ELSIF ls_field = 'CONTACTOR'	THEN
				ls_contactor := ls_temp;
			ELSIF ls_field = 'GUARANTOR'	THEN
				ls_guarantor := ls_temp;
			ELSIF ls_field = 'GRT_CERT_NO'	THEN
				ls_grt_cert_no := ls_temp;
			ELSIF ls_field = 'GRT_TELE'	THEN
				ls_grt_tele := ls_temp;
			ELSIF ls_field = 'GRT_ADDRESS'	THEN
				ls_grt_address := ls_temp;
			ELSE
				ai_respcode := -1009;
				as_resptext := ls_field||' Error!!!';
				return;			
			END IF;
		END LOOP;
		CLOSE c_gsm_tran_value;
		ls_debug := 'Update gsm_cust info Error!!!';
		UPDATE GSM_CUST SET ZIPCODE = ls_zipcode, ADDRESS = ls_address,
				    CLUB_CARD_NO = ls_clubcard_no,
				    CERT_NO = ls_cert_no, CERT_ADD = ls_cert_add,
				    TELE = ls_tele, CONTACTOR = ls_contactor,
				    GUARANTOR = ls_guarantor, GRT_CERT_NO = ls_grt_cert_no,
				    GRT_TELE = ls_grt_tele, GRT_ADDRESS = ls_grt_address
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '26'	THEN
		SELECT OLD_VALUE into ls_serial_no FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'SERIAL_NO';
		ls_debug := 'Select hold_card_id Error!!!';
		SELECT OLD_VALUE into ls_hold_cardid FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'HOLD_CARD_ID';
		ls_debug := 'Update gsm_cust serial_No Error!!!';
		UPDATE GSM_CUST SET SERIAL_NO = ls_serial_no, HOLD_CARD_ID = ls_hold_cardid
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '27'	THEN
		SELECT OLD_VALUE, NEW_VALUE into ls_serial_no, ls_temp FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'SERIAL_NO';
		ls_debug := 'Update mobile status Error!!!';
		UPDATE MOBILE SET STATUS = 'E' WHERE SERIAL_NO = ls_serial_no;
		UPDATE MOBILE SET STATUS = 'A' WHERE SERIAL_NO = ls_temp;
		SELECT OLD_VALUE into ls_hold_cardid FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'HOLD_CARD_ID';
		ls_debug := 'Update gsm_cust serial_No Error!!!';
		UPDATE GSM_CUST SET SERIAL_NO = ls_serial_no, HOLD_CARD_ID = ls_hold_cardid
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '28'	THEN
		ls_debug := 'Select old sim_id Error!!!';
		SELECT OLD_VALUE, NEW_VALUE into ls_sim_id, ls_temp FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'SIM_ID';
		ls_debug := 'Update sim status Error!!!';
		UPDATE SIM SET STATUS = 'E', new_sim_id = null WHERE SIM_ID = ls_sim_id;
		UPDATE SIM SET STATUS = 'A' WHERE SIM_ID = ls_temp;
		ls_debug := 'Update gsm_cust sim_id Error!!!';
		UPDATE GSM_CUST SET SIM_ID = ls_sim_id WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '29'	THEN
		ls_debug := 'Select old sim_id Error!!!';
		SELECT OLD_VALUE, NEW_VALUE into ls_sim_id, ls_temp FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'SIM_ID';
		ls_debug := 'Update sim status Error!!!';
		UPDATE SIM SET STATUS = 'E', new_sim_id = null WHERE SIM_ID = ls_sim_id;
		UPDATE SIM SET STATUS = 'A' WHERE SIM_ID = ls_temp;
		ls_debug := 'Update gsm_cust sim_id Error!!!';
		UPDATE GSM_CUST SET SIM_ID = ls_sim_id WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '30'	THEN
		ls_debug := 'Open c_gsm_tran_value Error!!!';
		OPEN c_gsm_tran_value;
		LOOP
			ls_debug := 'Fetch c_gsm_tran_value Error!!!';
			FETCH c_gsm_tran_value into ls_field, ls_temp;
			EXIT WHEN c_gsm_tran_value%NOTFOUND;
			IF ls_field = 'IDD'	THEN
				ls_idd := ls_temp;
			ELSIF ls_field = 'ROAMING'	THEN
				ls_roaming := ls_temp;
                        ELSIF ls_field = 'GUARANT_AMOUNT'   THEN  --KEVIN 98.11.27
                                ln_bzj :=TO_NUMBER(ls_temp);      --END
			ELSE
				ai_respcode := -1009;
				as_resptext := ls_field||' Error!!!';
				return;			
			END IF;
		END LOOP;
		CLOSE c_gsm_tran_value;
		ls_debug := 'Update gsm_cust idd,roaming Error!!!';
		UPDATE GSM_CUST SET IDD = ls_idd, ROAMING = ls_roaming,guarant_amount=ln_bzj
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '31'	THEN
		ls_debug := 'Sekect old hold_card_id Error!!!';
		SELECT OLD_VALUE into ls_hold_cardid  FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'HOLD_CARD_ID';
		ls_debug := 'Update gsm_cust hold_card_id Error!!!';
		UPDATE GSM_CUST SET HOLD_CARD_ID = ls_hold_cardid
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '32'	THEN
		ls_debug := 'Open c_gsm_tran_value Error!!!';
		OPEN c_gsm_tran_value;
		LOOP
			ls_debug := 'Ftech c_gsm_tran_value Error!!!';
			FETCH c_gsm_tran_value into ls_field, ls_temp;
			EXIT WHEN c_gsm_tran_value%NOTFOUND;
			IF ls_field = 'CALL_DISPLAY'	THEN
				ls_display := ls_temp;
			ELSIF ls_field = 'CALL_CONFINE'	THEN
				ls_confine := ls_temp;
			ELSIF ls_field = 'CALL_FORWARD'	THEN
				ls_forward := ls_temp;
			ELSIF ls_field = 'CALL_WAIT'	THEN
				ls_wait := ls_temp;
			ELSIF ls_field = 'CALL_THREE'	THEN
				ls_three := ls_temp;
			ELSIF ls_field = 'CALL_SHORTNEWS'	THEN
				ls_shortnews := ls_temp;
			ELSIF ls_field = 'CALL_FAX'	THEN
				ls_fax := ls_temp;
			ELSIF ls_field = 'CALL_VOICE'	THEN
				ls_voice := ls_temp;
			ELSIF ls_field = 'CALL_MEETING'	THEN
				ls_meeting := ls_temp;
			ELSIF ls_field = 'CALL_CAL'	THEN
				ls_cal := ls_temp;
			ELSIF ls_field = 'CALL_DATA'	THEN
				ls_data := ls_temp;
			ELSE
				ai_respcode := -1009;
				as_resptext := ls_field||' Error!!!';
				return;			
			END IF;
		END LOOP;
		CLOSE c_gsm_tran_value;
		ls_debug := 'Update gsm_cust new_call etc. Error!!!';
		UPDATE GSM_CUST SET CALL_DISPLAY = ls_display, CALL_CONFINE = ls_confine,
			CALL_FORWARD = ls_forward, CALL_WAIT = ls_wait, CALL_THREE = ls_three,
			CALL_SHORTNEWS = ls_shortnews, CALL_FAX = ls_fax, CALL_VOICE = ls_voice,
			CALL_MEETING = ls_meeting, CALL_DATA = ls_data, CALL_CAL = ls_cal
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '33'	THEN
		ls_debug := 'Select old password Error!!!';
		SELECT OLD_VALUE into ls_passwd  FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'PASSWORD';
		ls_debug := 'Update gsm_cust password Error!!!';
		UPDATE GSM_CUST SET PASSWORD = ls_passwd
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '34'	THEN
		ls_debug := 'Select old limit_amount Error!!!';
		SELECT TO_NUMBER(OLD_VALUE) into ln_lim_amou FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND FIELD_NAME = 'LIMIT_AMOUNT';
		ls_debug := 'Update gsm_cust limit_amount Error!!!';
		UPDATE GSM_CUST SET LIMIT_AMOUNT = ln_lim_amou
		 WHERE CUST_ID = as_cust_id;
	ELSIF ls_tran_type = '45'	THEN
		ls_debug := 'Update gsm_cust error!!!';
		UPDATE GSM_CUST SET AUTOPAY_BANK = null, AUTOPAY_CODE = null,
		    AUTOPAY_BANK_ACCOUNT = null, AUTOPAY_COM = null
		WHERE CUST_ID = as_cust_id;
        ELSIF ls_tran_type = '44' and as_site='M12' THEN  --add kevin 98.12.1 开户保证金
 		ls_debug := 'Select old guarant_amount error!!!';
		SELECT TO_NUMBER(OLD_VALUE) into ln_old_guarant FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND
			FIELD_NAME = 'GUARANT_AMOUNT';
		ls_debug := 'Update gsm_cust guarant_amount error!!!';
		UPDATE GSM_CUST SET GUARANT_AMOUNT = ln_old_guarant  
		WHERE CUST_ID = as_cust_id;             
	/*	ls_debug := 'Delete Gsm_tran_value error!!!';
		DELETE GSM_TRAN_VALUE WHERE GSM_TRAN_ID = as_tran_id;
		ls_debug := 'Updata gsm_tran error!!!';
		UPDATE GSM_TRAN SET FLAG = 'N' WHERE GSM_TRAN_ID = as_tran_id; 
		ls_debug := 'Insert gsm_abn_opr Error!!!';
		INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
			FAULT_OPR,INV_NO,AMOUNT,CUST_ID,DESCRIPT )  
		VALUES ( SYSDATE,'26',as_site,as_opr,as_opr,null,
			null,as_cust_id,'删除退保证金记录' ); */
        ELSIF ls_tran_type = '44' and as_site <>'M12' THEN
                ai_respcode := -1009;
                as_resptext := '该交易只能在金威7楼前台做';
                Return; 
        -- end add
        ELSIF ls_tran_type = '42'  THEN  --add kevin 98.12.15 高额话费保证金
 		ls_debug := 'Select old assure_amount error!!!';
		SELECT TO_NUMBER(OLD_VALUE) into ln_ass_amount FROM GSM_TRAN_VALUE
		 WHERE GSM_TRAN_ID = as_tran_id AND TABLE_NAME = 'GSM_CUST' AND
			FIELD_NAME = 'ASSURE_AMOUNT';
		ls_debug := 'Update gsm_cust assure_amount error!!!';
                If ln_ass_amount <2000 Then
                   Update gsm_cust Set limit_amount = 3000 Where cust_id=as_cust_id;
                Else
                   Update gsm_cust Set limit_amount = limit_amount + 1000 Where cust_id=as_cust_id;
                End if;
		ls_debug := 'Update gsm_cust ET ASSURE_AMOUNT = ln_ass_amount error!!!';
		UPDATE GSM_CUST SET ASSURE_AMOUNT = ln_ass_amount  
		WHERE CUST_ID = as_cust_id;  

	ELSIF ls_tran_type = '72'	THEN    --add by kevin 98.12.30
		ls_debug := 'Open c_gsm_tran Error!!!';
		OPEN c_gsm_tran;
		LOOP
			ls_debug := 'Fetch c_gsm_tran Error!!!';
			FETCH c_gsm_tran into ls_field, ls_temp;
			EXIT WHEN c_gsm_tran%NOTFOUND;
			IF ls_field = 'BASE_FEE'	THEN
				ln_base := TO_NUMBER(ls_temp);
			ELSIF ls_field = 'FREE_FEE'	THEN
				ln_free_fee := TO_NUMBER(ls_temp);
                        ELSIF ls_field = 'FREE_TIME'   THEN  
                                ln_free_time :=TO_NUMBER(ls_temp);      
                        ELSIF ls_field = 'TRAN_DATE'   THEN  
                                ld_tran_date :=TO_DATE(ls_temp,'YYYY.MM.DD');      
			ELSE
				ai_respcode := -1009;
				as_resptext := ls_field||' Error!!!';
				return;			
			END IF;
		END LOOP;
		CLOSE c_gsm_tran;
		ls_debug := 'Update GSM_BASE_FEE Error!!!';
		UPDATE GSM_BASE_FEE SET BASE_FEE = ln_base, FREE_FEE = ln_free_fee,FREE_TIME=ln_free_time,
                       TRAN_DATE = ld_tran_date
		 WHERE CUST_ID = as_cust_id;   --end kevin
         
	ELSE
		ai_respcode := -1008;
		as_resptext := '该交易不允许恢复!!!';
		return;
	END IF;

	IF LENGTH(ls_debit_id) >= 8	THEN
		ls_debug := 'Select debit_note amount Error!!!';
		SELECT AMOUNT into ln_sum FROM DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id;
		ls_debug := 'Update Gsm_cust balance Error!!!';
		UPDATE GSM_CUST SET BALANCE = BALANCE + ln_sum WHERE CUST_ID = as_cust_id;
		ls_debug := 'Delete Debit_note Error!!!';
		DELETE DEBIT_NOTE_DET WHERE DEBIT_ID = ls_debit_id;
		DELETE DEBIT_NOTE WHERE DEBIT_ID = ls_debit_id;
	END IF;
	ls_debug := 'Delete gsm_tran_value Error!!!';
	DELETE GSM_TRAN_VALUE WHERE GSM_TRAN_ID = as_tran_id;
	ls_debug := 'Update gsm_tran flag Error!!!';
	UPDATE GSM_TRAN SET DEBIT_ID = NULL, FLAG = 'N' 
	 WHERE GSM_TRAN_ID = as_tran_id;

	SELECT DESCRIPT into ls_temp FROM GSM_TRAN_TYPE WHERE TRAN_TYPE = ls_tran_type;
	ls_debug := 'Insert gsm_abn_opr Error!!!';
	INSERT INTO GSM_ABN_OPR ( OPR_DATE,ABN_OPR_TYPE,TRAN_SITE,OPR,   
		FAULT_OPR,AMOUNT,CUST_ID,DESCRIPT )  
	VALUES ( SYSDATE,ls_tran_type,as_site,as_opr,ls_opr,
		ln_sum,as_cust_id,'恢复'||ls_temp );

	COMMIT;

	IF ls_tran_type = '21'	THEN
		sp_gsm_post(ls_p_gsmno, 'A', as_opr, v_resp, v_rtext);
	ELSIF ls_tran_type = '22'	THEN
		IF ls_status = 'L'	THEN
			sp_gsm_post(ls_p_gsmno, 'N', as_opr, v_resp, v_rtext);
		ELSE
			sp_gsm_post(ls_p_gsmno, 'S', as_opr, v_resp, v_rtext);
		END IF;
	ELSIF ls_tran_type = '24'	THEN
		sp_gsm_post(ls_gsmno, 'W', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF ls_tran_type = '28'	THEN
		sp_gsm_post(ls_p_gsmno, 'C', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF ls_tran_type = '29'	THEN
		sp_gsm_post(ls_p_gsmno, 'C', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF ls_tran_type = '30'	THEN
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF ls_tran_type = '32'	THEN
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
	END IF;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;	
	as_resptext := ls_debug;
END;

/