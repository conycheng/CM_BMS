-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_MODIFY_UPDATE
*    Created by: Robert  97.7.09
*    Last Updated: kevin 98.9.9 修改过户部分,加location_type的old new value
*    OLD GUARANT_AMOUNT,NEW GUARANT_AMOUNT
*    kevin 98.11.5 漫游加IDD时收保证金
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_modify_update(
	as_cust_id	IN	tmp_gsm_cust.cust_id%TYPE,
	as_debit_id	IN	tmp_debit_note_det.debit_id%TYPE,
	as_tran_type	IN	VARCHAR2,
	as_tran_site	IN	VARCHAR2,
	as_opr		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(60);
ls_status	VARCHAR2(1);

ls_passwd	VARCHAR2(8);
ls_old_paswd	VARCHAR2(8);
ls_old_loca     VARCHAR2(1);
ls_user_type	VARCHAR2(1);
ls_user_name	VARCHAR2(60);
ls_zipcode	VARCHAR2(6);
ls_address	VARCHAR2(60);
ls_cert_no	VARCHAR2(15);
ls_cert_add	VARCHAR2(60);
ls_tele		VARCHAR2(20);
ls_contactor	VARCHAR2(8);
ls_clubcard_no	VARCHAR2(15);
ls_guarantor	VARCHAR2(8);
ls_grt_cert_no	VARCHAR2(15);
ls_grt_tele	VARCHAR2(20);
ls_grt_address	VARCHAR2(60);
ls_old_type	VARCHAR2(1);
ls_old_name	VARCHAR2(60);
ls_old_zip	VARCHAR2(6);
ls_old_add	VARCHAR2(60);
ls_old_certno	VARCHAR2(15);
ls_old_certadd	VARCHAR2(60);
ls_old_tele	VARCHAR2(20);
ls_old_cnt	VARCHAR2(8);
ls_old_club	VARCHAR2(15);
ls_old_grt	VARCHAR2(8);
ls_old_grt_no	VARCHAR2(15);
ls_old_grt_tele	VARCHAR2(20);
ls_old_grt_add	VARCHAR2(60);
ls_o_autobank	VARCHAR2(3);
ls_o_autoacc	VARCHAR2(25);
ls_o_autocom	VARCHAR2(60);
ls_o_autocode	VARCHAR2(8);
ln_old_bzj      NUMBER(10,2);
ld_new_bzj      NUMBER(10,2);

ls_gsmno	VARCHAR2(10);
ls_serial_no	VARCHAR2(20);
ls_sim_id	VARCHAR2(22);
ls_hold_cardid	VARCHAR2(10);
ls_old_hold	VARCHAR2(10);

ls_idd		VARCHAR2(1);
ls_roaming	VARCHAR2(1);
ln_new_bzj      NUMBER(10,2);
ls_loca_type    VARCHAR2(1);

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
ls_old_dsp	VARCHAR2(1);
ls_old_con	VARCHAR2(1);
ls_old_fwd	VARCHAR2(1);
ls_old_wat	VARCHAR2(1);
ls_old_thr	VARCHAR2(1);
ls_old_nws	VARCHAR2(1);
ls_old_fax	VARCHAR2(1);
ls_old_voc	VARCHAR2(1);
ls_old_met	VARCHAR2(1);
ls_old_cal	VARCHAR2(1);
ls_old_dat	VARCHAR2(1);

ls_tranid	VARCHAR2(10);
ls_receiptid	VARCHAR2(10);

ln_temp_price	NUMBER;
ln_sum		NUMBER;
ln_balance	NUMBER;
ln_unuse_amou	NUMBER;
ln_lim_amou	NUMBER;
ln_temp		NUMBER;

ls_dd_fee_type	VARCHAR2(2);
ls_dd_unit	VARCHAR2(4);
ln_dd_unit_fee	NUMBER;
ln_dd_qty	NUMBER;
ln_dd_fee	NUMBER;
ln_dd_disc_fee	NUMBER;

ls_p_gsmno	VARCHAR2(10);
v_rtext		VARCHAR2(100);
v_resp		NUMBER;

	CURSOR c_debit_note_det	IS
	SELECT FEE_TYPE, UNIT_FEE, UNIT, QTY, FEE, DISC_FEE FROM TMP_DEBIT_NOTE_DET
	 WHERE DEBIT_ID = as_debit_id;	

BEGIN

	ls_debug := 'Select Tran_id Error!!!';
	select gsm_tran_id_seq.nextval into ls_tranid from dual;

	ls_debug := 'Select post_gsm_no Error!!!';
	SELECT GSM_NO into ls_p_gsmno FROM GSM_CUST WHERE CUST_ID = as_cust_id;

	/* UPDATE INFO, TRAN */
	IF as_tran_type = '21'	THEN
		UPDATE GSM_CUST SET STATUS = 'S' WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'停机',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','STATUS','A','S' ) ;
	ELSIF as_tran_type = '22'	THEN
		SELECT STATUS into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_status := 'A';
		UPDATE GSM_CUST SET STATUS = ls_status WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'开机',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','STATUS',ls_temp,ls_status ) ;
		ls_status := ls_temp;
	ELSIF as_tran_type = '23'	THEN
		ls_debug := 'Select tmp_gsm_cust error!!!';
		SELECT USER_TYPE,USER_NAME,ZIPCODE,ADDRESS,CERT_NO,CERT_ADD,LOCATION_TYPE,TELE,NVL(CONTACTOR,''),
			NVL(GUARANTOR,''),NVL(GRT_CERT_NO,''),NVL(GRT_TELE,''),NVL(GRT_ADDRESS,''),
			NVL(PASSWORD,''),NVL(CLUB_CARD_NO,''),NVL(HOLD_CARD_ID,''),NVL(GUARANT_AMOUNT,0)
		 into ls_user_type,ls_user_name,ls_zipcode,ls_address,ls_cert_no,ls_cert_add,ls_loca_type,
		  ls_tele,ls_contactor,ls_guarantor,ls_grt_cert_no,ls_grt_tele,ls_grt_address,
		  ls_passwd,ls_clubcard_no,ls_hold_cardid,ln_new_bzj
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Select gsm_cust error!!!';
		SELECT USER_TYPE,USER_NAME,ZIPCODE,ADDRESS,CERT_NO,CERT_ADD,LOCATION_TYPE,TELE,NVL(CONTACTOR,''),
			NVL(GUARANTOR,''),NVL(GRT_CERT_NO,''),NVL(GRT_TELE,''),NVL(GRT_ADDRESS,''),
			NVL(PASSWORD,''),NVL(CLUB_CARD_NO,''),NVL(HOLD_CARD_ID,''),AUTOPAY_BANK,
			AUTOPAY_BANK_ACCOUNT,AUTOPAY_COM,AUTOPAY_CODE,NVL(GUARANT_AMOUNT,0)
		 into ls_old_type,ls_old_name,ls_old_zip,ls_old_add,ls_old_certno,ls_old_certadd,ls_old_loca,
		  ls_old_tele,ls_old_cnt,ls_old_grt,ls_old_grt_no,ls_old_grt_tele,ls_old_grt_add,
		  ls_old_paswd, ls_old_club, ls_old_hold,ls_o_autobank,ls_o_autoacc,ls_o_autocom,
		  ls_o_autocode,ln_old_bzj
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update gsm_cust Error!!!';
		UPDATE GSM_CUST SET USER_TYPE = ls_user_type, USER_NAME = ls_user_name,
				    PASSWORD = __SET_AT_DEPLOY__
				    HOLD_CARD_ID = ls_hold_cardid,
				    ZIPCODE = ls_zipcode, ADDRESS = ls_address,
				    CERT_NO = ls_cert_no, CERT_ADD = ls_cert_add,
                                    LOCATION_TYPE = ls_loca_type,
				    TELE = ls_tele, CONTACTOR = ls_contactor,
				    GUARANTOR = ls_guarantor, GRT_CERT_NO = ls_grt_cert_no,
				    GRT_TELE = ls_grt_tele, GRT_ADDRESS = ls_grt_address,
				    AUTOPAY_BANK = null,  AUTOPAY_BANK_ACCOUNT = null,
				    AUTOPAY_COM = null, AUTOPAY_CODE = null
--                                    GUARANT_AMOUNT=ld_new_bzj
		 WHERE CUST_ID = as_cust_id;
                 UPDATE GSM_CUST SET GUARANT_AMOUNT=ln_new_bzj WHERE CUST_ID= as_cust_id;
		ls_debug := 'Insert gsm_tran error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'过户',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','USER_TYPE',ls_old_type,ls_user_type ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','USER_NAME',ls_old_name,ls_user_name ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','PASSWORD',ls_old_paswd,ls_passwd ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CLUB_CARD_NO',ls_old_club,ls_clubcard_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','HOLD_CARD_ID',ls_old_hold,ls_hold_cardid ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','ZIPCODE',ls_old_zip,ls_zipcode ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','ADDRESS',ls_old_add,ls_address ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CERT_NO',ls_old_certno,ls_cert_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CERT_ADD',ls_old_certadd,ls_cert_add ) ;
--add by kevin 98.10.14
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','LOCATION_TYPE',ls_old_loca,ls_loca_type ) ;

		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GUARANT_AMOUNT',to_char(ln_old_bzj),to_char(ln_new_bzj)) ;
--end add		
                INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','TELE',ls_old_tele,ls_tele ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CONTACTOR',ls_old_cnt,ls_contactor ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GUARANTOR',ls_old_grt,ls_guarantor ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_CERT_NO',ls_old_grt_no,ls_grt_cert_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_TELE',ls_old_grt_tele,ls_grt_tele ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_ADDRESS',ls_old_grt_add,ls_grt_address ) ;
		IF ls_o_autocode is not null	THEN
			INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
			VALUES ( ls_tranid,'GSM_CUST','AUTOPAY_BANK',ls_o_autobank,'' ) ;
			INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
			VALUES ( ls_tranid,'GSM_CUST','AUTOPAY_BANK_ACCOUNT',ls_o_autoacc,'' ) ;
			INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
			VALUES ( ls_tranid,'GSM_CUST','AUTOPAY_COM',ls_o_autocom,'' ) ;
			INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
			VALUES ( ls_tranid,'GSM_CUST','AUTOPAY_CODE',ls_o_autocode,'' ) ;
		END IF;
	ELSIF as_tran_type = '24'	THEN

		sp_gsm_post(ls_p_gsmno, 'D', as_opr, v_resp, v_rtext);

		ls_debug := 'Select gsm_no_old Error!!!';
		SELECT GSM_NO into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Select gsm_no_new Error!!!';
		SELECT GSM_NO into ls_gsmno FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update gsm_cust gsm_no Error!!!';
		UPDATE GSM_CUST SET GSM_NO = ls_gsmno WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update gsm_no_new Error!!!';
		UPDATE GSM_NUM SET STATUS = 'E' WHERE GSM_NO = ls_gsmno;
		ls_debug := 'Update gsm_no_old Error!!!';
		UPDATE GSM_NUM SET STATUS = 'C', BOOK_DATE = SYSDATE, book_day = 90
		 WHERE GSM_NO = ls_temp;
		ls_debug := 'Insert gsm_tran Error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'改号',
			as_opr,as_tran_site,'Y',as_debit_id);
		ls_debug := 'Insert gsm_tran_value Error!!!';
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GSM_NO',ls_temp,ls_gsmno ) ;
	ELSIF as_tran_type = '25'	THEN
		ls_debug := 'Select tmp_gsm_cust error!!!';
		SELECT ZIPCODE,ADDRESS,CERT_NO,CERT_ADD,TELE,NVL(CONTACTOR,''),
			NVL(GUARANTOR,''),NVL(GRT_CERT_NO,''),NVL(GRT_TELE,''),NVL(GRT_ADDRESS,''),
			NVL(CLUB_CARD_NO,'')
		 into ls_zipcode,ls_address,ls_cert_no,ls_cert_add,
		  ls_tele,ls_contactor,ls_guarantor,ls_grt_cert_no,ls_grt_tele,ls_grt_address,
		  ls_clubcard_no
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Select gsm_cust error!!!';
		SELECT ZIPCODE,ADDRESS,CERT_NO,CERT_ADD,TELE,NVL(CONTACTOR,''),
			NVL(GUARANTOR,''),NVL(GRT_CERT_NO,''),NVL(GRT_TELE,''),NVL(GRT_ADDRESS,''),
			NVL(CLUB_CARD_NO,'')
		 into ls_old_zip,ls_old_add,ls_old_certno,ls_old_certadd,
		  ls_old_tele,ls_old_cnt,ls_old_grt,ls_old_grt_no,ls_old_grt_tele,ls_old_grt_add,
		  ls_old_club
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update gsm_cust Error!!!';
		UPDATE GSM_CUST SET CLUB_CARD_NO = ls_clubcard_no,
				    ZIPCODE = ls_zipcode, ADDRESS = ls_address,
				    CERT_NO = ls_cert_no, CERT_ADD = ls_cert_add,
				    TELE = ls_tele, CONTACTOR = ls_contactor,
				    GUARANTOR = ls_guarantor, GRT_CERT_NO = ls_grt_cert_no,
				    GRT_TELE = ls_grt_tele, GRT_ADDRESS = ls_grt_address
		 WHERE CUST_ID = as_cust_id;
		ls_debug := 'Insert gsm_tran error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'修改用户资料',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CLUB_CARD_NO',ls_old_club,ls_clubcard_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','ZIPCODE',ls_old_zip,ls_zipcode ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','ADDRESS',ls_old_add,ls_address ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CERT_NO',ls_old_certno,ls_cert_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CERT_ADD',ls_old_certadd,ls_cert_add ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','TELE',ls_old_tele,ls_tele ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CONTACTOR',ls_old_cnt,ls_contactor ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GUARANTOR',ls_old_grt,ls_guarantor ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_CERT_NO',ls_old_grt_no,ls_grt_cert_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_TELE',ls_old_grt_tele,ls_grt_tele ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GRT_ADDRESS',ls_old_grt_add,ls_grt_address ) ;
	ELSIF as_tran_type = '26'	THEN
		SELECT SERIAL_NO, HOLD_CARD_ID into ls_temp, ls_old_hold
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT SERIAL_NO, HOLD_CARD_ID into ls_serial_no, ls_hold_cardid
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET SERIAL_NO = ls_serial_no, HOLD_CARD_ID = ls_hold_cardid
		 WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'换机',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','SERIAL_NO',ls_temp,ls_serial_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','HOLD_CARD_ID',ls_old_hold,ls_hold_cardid ) ;
	ELSIF as_tran_type = '27'	THEN
		SELECT SERIAL_NO, HOLD_CARD_ID into ls_temp, ls_old_hold
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT SERIAL_NO, HOLD_CARD_ID into ls_serial_no, ls_hold_cardid
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET SERIAL_NO = ls_serial_no, HOLD_CARD_ID = ls_hold_cardid
		 WHERE CUST_ID = as_cust_id;
		UPDATE MOBILE SET STATUS = 'E' WHERE SERIAL_NO = ls_serial_no;
		UPDATE MOBILE SET STATUS = 'V' WHERE SERIAL_NO = ls_temp;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'补机',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','SERIAL_NO',ls_temp,ls_serial_no ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','HOLD_CARD_ID',ls_old_hold,ls_hold_cardid ) ;
	ELSIF as_tran_type = '28'	THEN
		SELECT SIM_ID into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT SIM_ID into ls_sim_id FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET SIM_ID = ls_sim_id WHERE CUST_ID = as_cust_id;
		UPDATE SIM SET STATUS = 'E' WHERE SIM_ID = ls_sim_id;
		UPDATE SIM SET STATUS = 'V', NEW_SIM_ID = ls_sim_id WHERE SIM_ID = ls_temp;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'换卡',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','SIM_ID',ls_temp,ls_sim_id ) ;
	ELSIF as_tran_type = '29'	THEN
		ls_debug := 'Select gsm_cust error!!!';
		SELECT SIM_ID into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Select tmp_gsm_cust error!!!';
		SELECT SIM_ID into ls_sim_id FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update gsm_cust error!!!';
		UPDATE GSM_CUST SET SIM_ID = ls_sim_id WHERE CUST_ID = as_cust_id;
		UPDATE SIM SET STATUS = 'E' WHERE SIM_ID = ls_sim_id;
		UPDATE SIM SET STATUS = 'L', NEW_SIM_ID = ls_sim_id WHERE SIM_ID = ls_temp;
		ls_debug := 'Insert gsm_tran error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'补卡',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','SIM_ID',ls_temp,ls_sim_id ) ;
	ELSIF as_tran_type = '30'	THEN
		SELECT NVL(IDD,'N') into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT NVL(IDD,'N') into ls_idd FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
                --add by kevin 98.11.05
                SELECT NVL(GUARANT_AMOUNT,0) INTO ln_old_bzj FROM GSM_CUST WHERE CUST_ID=as_cust_id;
                SELECT NVL(GUARANT_AMOUNT,0) INTO ln_new_bzj FROM TMP_GSM_CUST 
                  WHERE CUST_ID=as_cust_id;
                --end add
		UPDATE GSM_CUST SET IDD = ls_idd,guarant_amount=ln_new_bzj
                       WHERE CUST_ID = as_cust_id;
                 
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'国际漫游及IDD',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','IDD',ls_temp,ls_idd ) ;
		SELECT NVL(ROAMING,'N') into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT NVL(ROAMING,'N') into ls_roaming FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET ROAMING = ls_roaming WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','ROAMING',ls_temp,ls_roaming ) ;
                --add by kevin 98.11.05
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','GUARANT_AMOUNT',to_char(ln_old_bzj),to_char(ln_new_bzj)) ;
                -- end 
	ELSIF as_tran_type = '31'	THEN
		SELECT HOLD_CARD_ID into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT HOLD_CARD_ID into ls_hold_cardid FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET HOLD_CARD_ID = ls_hold_cardid WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'持机证管理',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','HOLD_CARD_ID',ls_temp,ls_hold_cardid ) ;
	ELSIF as_tran_type = '32'	THEN
		SELECT CALL_DISPLAY,CALL_CONFINE,CALL_FORWARD,CALL_WAIT,CALL_THREE,
			CALL_SHORTNEWS,CALL_FAX,CALL_VOICE,CALL_MEETING,CALL_CAL,CALL_DATA
		 into ls_display,ls_confine,ls_forward,ls_wait,ls_three,ls_shortnews,
			ls_fax,ls_voice,ls_meeting,ls_cal,ls_data
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT CALL_DISPLAY,CALL_CONFINE,CALL_FORWARD,CALL_WAIT,CALL_THREE,
			CALL_SHORTNEWS,CALL_FAX,CALL_VOICE,CALL_MEETING,CALL_CAL,CALL_DATA
		 into ls_old_dsp,ls_old_con,ls_old_fwd,ls_old_wat,ls_old_thr,ls_old_nws,
			ls_old_fax,ls_old_voc,ls_old_met,ls_old_cal,ls_old_dat
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
    
		UPDATE GSM_CUST SET CALL_DISPLAY = ls_display,CALL_CONFINE = ls_confine,
			CALL_FORWARD = ls_forward,CALL_WAIT = ls_wait,CALL_THREE = ls_three,
			CALL_SHORTNEWS = ls_shortnews,CALL_FAX = ls_fax,CALL_VOICE = ls_voice,
			CALL_MEETING = ls_meeting, CALL_CAL = ls_cal, CALL_DATA = ls_data
		 WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'新型业务',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_DISPLAY',ls_old_dsp,ls_display ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_CONFINE',ls_old_con,ls_confine ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_FORWARD',ls_old_fwd,ls_forward ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_WAIT',ls_old_wat,ls_wait ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_THREE',ls_old_thr,ls_three ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_SHORTNEWS',ls_old_nws,ls_shortnews ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_FAX',ls_old_fax,ls_fax ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_VOICE',ls_old_voc,ls_voice ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_MEETING',ls_old_met,ls_meeting ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_CAL',ls_old_cal,ls_cal ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','CALL_DATA',ls_old_dat,ls_data ) ;
	ELSIF as_tran_type = '33'	THEN
		ls_debug := 'Select old password Error!!!';
		SELECT PASSWORD into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Select new password Error!!!';
		SELECT PASSWORD into ls_passwd FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'Update new password Error!!!';
		UPDATE GSM_CUST SET PASSWORD = ls_passwd WHERE CUST_ID = as_cust_id;
		ls_debug := 'Insert gsm_tran Error!!!';
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'修改密码',
			as_opr,as_tran_site,'Y',as_debit_id);
		ls_debug := 'Insert gsm_tran_value Error!!!';
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','PASSWORD',ls_temp,ls_passwd ) ;
	ELSIF as_tran_type = '34'	THEN
		ai_respcode := -1005;
		as_resptext := '请在交担保金下修改!!!';
		return;
/*		SELECT LIMIT_AMOUNT into ln_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT LIMIT_AMOUNT into ln_lim_amou FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		UPDATE GSM_CUST SET LIMIT_AMOUNT = ln_lim_amou WHERE CUST_ID = as_cust_id;
		INSERT INTO GSM_TRAN ( GSM_TRAN_ID,CUST_ID,TRAN_TYPE,TRAN_DATE,DESCRIPT,   
			OPR,TRAN_SITE,FLAG,DEBIT_ID )  
		VALUES (ls_tranid,as_cust_id,as_tran_type,sysdate,'修改话费最高限额',
			as_opr,as_tran_site,'Y',as_debit_id);
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,
			OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tranid,'GSM_CUST','LIMIT_AMOUNT',TO_CHAR(ln_temp),TO_CHAR(ln_lim_amou) ) ;*/
	END IF;

	/* INSERT DEBIT_NOTE */
	IF LENGTH(as_debit_id) >= 8	THEN
		ls_debug := 'Select Sum from tmp_debit_note_det Error!!!';
		SELECT SUM(FEE) into ln_sum FROM TMP_DEBIT_NOTE_DET WHERE DEBIT_ID = as_debit_id;
		ls_debug := 'Insert Debit_note Error!!!';
		INSERT INTO DEBIT_NOTE
			(DEBIT_ID,CUST_ID,DEBIT_TYPE,SETTLE_FLAG,AMOUNT,OPR,TRAN_SITE,TRAN_DATE)
		VALUES (as_debit_id,as_cust_id,'I','N',ln_sum,as_opr,as_tran_site,sysdate)  ;
		ls_debug := 'Insert Debit_note_det Error!!!';
		INSERT INTO DEBIT_NOTE_DET
		 ( SELECT * FROM TMP_DEBIT_NOTE_DET WHERE DEBIT_ID = as_debit_id );
		SELECT NVL(BALANCE,0), NVL(UNUSE_AMOUNT,0) into ln_balance, ln_unuse_amou
		  FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		IF (ln_balance > ln_sum and ln_unuse_amou > ln_sum) OR ln_sum=0	THEN
			UPDATE DEBIT_NOTE SET SETTLE_FLAG = 'Y', SETTLE_DATE = SYSDATE
			 WHERE DEBIT_ID = as_debit_id;
			SELECT GSM_RECEIPT_NO_SEQ.NEXTVAL into ls_receiptid FROM DUAL;
			INSERT INTO RECEIPT ( RECEIPT_NO,CUST_ID,PAY_TYPE,AMOUNT,FLAG,
				TRAN_DATE,TRAN_SITE,OPR ) 
			VALUES ( ls_receiptid,as_cust_id,'C',0,'C',SYSDATE,as_tran_site,as_opr);
			OPEN c_debit_note_det;
			LOOP
				ls_debug := 'Fetch c_debit_note_det Cursor Error!';
				FETCH c_debit_note_det INTO ls_dd_fee_type,ln_dd_unit_fee,
				  ls_dd_unit,ln_dd_qty,ln_dd_fee,ln_dd_disc_fee;
				EXIT WHEN c_debit_note_det%NOTFOUND;
				ls_debug := 'Insert Receipt_det Error!';
				INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
					UNIT,QTY,FEE,DISC_FEE)  
				VALUES (ls_receiptid,ls_dd_fee_type,ln_dd_unit_fee,
				  ls_dd_unit,ln_dd_qty,ln_dd_fee,ln_dd_disc_fee);
			END LOOP;
                        If ln_sum<0 Then  --add by kevin 99.1.4
                           ls_debug := 'Insert Receipt_det 72 Error!';
                           INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
				UNIT,QTY,FEE)  
			   VALUES (ls_receiptid,'72',(-1 * ln_sum),'次',(-1 * ln_sum),(-1 * ln_sum));
                        Else
                           ls_debug := 'Insert Receipt_det 73 Error!';
                           INSERT INTO RECEIPT_DET (RECEIPT_NO,FEE_TYPE,UNIT_FEE,
				UNIT,QTY,FEE)  
			   VALUES (ls_receiptid,'73',(-1 * ln_sum),'次',(-1 * ln_sum),(-1 * ln_sum));
                        End if;  --end kevin
			UPDATE GSM_CUST SET BALANCE = BALANCE - ln_sum,
					    UNUSE_AMOUNT = UNUSE_AMOUNT - ln_sum
			 WHERE CUST_ID = as_cust_id;
			INSERT INTO DEBIT_RECEIPT_REL (DEBIT_ID, RECEIPT_NO)
			VALUES (as_debit_id, ls_receiptid);
		ELSE
			UPDATE GSM_CUST SET BALANCE = BALANCE - ln_sum
			 WHERE CUST_ID = as_cust_id;
		END IF;
	END IF;

	DELETE TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
	DELETE TMP_DEBIT_NOTE_DET WHERE DEBIT_ID = as_debit_id;

	COMMIT;

	IF as_tran_type = '21'	THEN
		sp_gsm_post(ls_p_gsmno, 'S', as_opr, v_resp, v_rtext);
	ELSIF as_tran_type = '22'	THEN
		IF ls_status = 'L'	THEN
			sp_gsm_post(ls_p_gsmno, 'E', as_opr, v_resp, v_rtext);
		ELSE
			sp_gsm_post(ls_p_gsmno, 'A', as_opr, v_resp, v_rtext);
		END IF;
	ELSIF as_tran_type = '24'	THEN
		sp_gsm_post(ls_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF as_tran_type = '28'	THEN
		sp_gsm_post(ls_p_gsmno, 'C', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF as_tran_type = '29'	THEN
		sp_gsm_post(ls_p_gsmno, 'C', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF as_tran_type = '30'	THEN
		sp_gsm_post(ls_p_gsmno, 'M', as_opr, v_resp, v_rtext);
		sp_gsm_post(ls_p_gsmno, 'I', as_opr, v_resp, v_rtext);
	ELSIF as_tran_type = '32'	THEN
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
