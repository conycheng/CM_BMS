-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_AUTOPAY_MANAGER
*    Created by: Robert  97.07.17
*    Last Updated:
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_autopay_manager(
	as_gsm_no	IN	VARCHAR2,
	as_tran_type	IN	VARCHAR2,
	as_bank_id	IN	VARCHAR2,
	as_auto_code	IN	VARCHAR2,
	as_account	IN	VARCHAR2,
	as_com_id	IN	VARCHAR2,
	as_opr		IN	VARCHAR2,
	as_site		IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_bank		VARCHAR2(2);
ls_account	VARCHAR2(25);
ls_pay_com	VARCHAR2(60);
ls_autocode	VARCHAR2(8);
ls_tran_id	VARCHAR2(10);
ls_cust_id	VARCHAR2(15);
ls_trantype	VARCHAR2(2);
ls_trandesc	VARCHAR2(60);
ln_temp		NUMBER;

BEGIN

	IF LENGTH(as_auto_code) <> 6	THEN
		ai_respcode := -506;
		as_resptext := '托收代码错误!!!';
		RETURN;
	END IF;

	ls_debug := 'Select gsm_cust Error!!!';
	SELECT CUST_ID, AUTOPAY_BANK, AUTOPAY_BANK_ACCOUNT, AUTOPAY_COM, AUTOPAY_CODE
	  into ls_cust_id, ls_bank, ls_account, ls_pay_com, ls_autocode
	  FROM GSM_CUST WHERE GSM_NO = as_gsm_no;

	IF as_tran_type = 'L'	THEN
		IF LENGTH(ls_account) >= 1	THEN
			ai_respcode := -1010;
			as_resptext := '该客户已登录托收帐号!!!';
			return;
		END IF;
		ls_trantype := '45';
		ls_trandesc := '托收登记';
		ls_debug := 'Update Gsm_cust L error!!! ' || as_bank_id || ',' || as_auto_code;
		UPDATE GSM_CUST SET AUTOPAY_BANK = as_bank_id, AUTOPAY_CODE = as_auto_code,
			    AUTOPAY_BANK_ACCOUNT = as_account, AUTOPAY_COM = as_com_id
		WHERE GSM_NO = as_gsm_no;
	ELSIF as_tran_type = 'M'	THEN
		IF ls_account IS NULL OR ls_account = ''	THEN
			ai_respcode := -1010;
			as_resptext := '该客户未曾登录托收帐号!!!';
			return;
		END IF;
		ls_trantype := '46';
		ls_trandesc := '托收修改';
		ls_debug := 'Update gsm_cust M error!!!';
		UPDATE GSM_CUST SET AUTOPAY_BANK = as_bank_id, AUTOPAY_CODE = as_auto_code,
			    AUTOPAY_BANK_ACCOUNT = as_account, AUTOPAY_COM = as_com_id
		WHERE GSM_NO = as_gsm_no;
	ELSIF as_tran_type = 'D'	THEN
		IF ls_account IS NULL OR ls_account = ''	THEN
			ai_respcode := -1010;
			as_resptext := '该客户未曾登录托收帐号!!!';
			return;
		END IF;
		ls_trantype := '47';
		ls_trandesc := '托收删除';
		ls_debug := 'Update gsm_cust D error!!!';
		UPDATE GSM_CUST SET AUTOPAY_BANK = null, AUTOPAY_CODE = null,
			    AUTOPAY_BANK_ACCOUNT = null, AUTOPAY_COM = null
		WHERE GSM_NO = as_gsm_no;
	ELSE
		ai_respcode := -1010;
		as_resptext := '参数错误---'||as_tran_type;
		return;
	END IF;

	ls_debug := 'Select Tran_id Error!!!';
	select gsm_tran_id_seq.nextval into ls_tran_id from dual;

	INSERT INTO GSM_TRAN ( GSM_TRAN_ID, CUST_ID, TRAN_TYPE, TRAN_DATE, DESCRIPT,   
		OPR, TRAN_SITE, FLAG )  
	VALUES (ls_tran_id, ls_cust_id, ls_trantype, sysdate, ls_trandesc,
		as_opr, as_site, 'Y');
	IF as_tran_type <> 'L'	then
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tran_id,'GSM_CUST','AUTOPAY_BANK',ls_bank,as_bank_id ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tran_id,'GSM_CUST','AUTOPAY_BANK_ACCOUNT',ls_account,as_account ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tran_id,'GSM_CUST','AUTOPAY_COM',ls_pay_com,as_com_id ) ;
		INSERT INTO GSM_TRAN_VALUE( GSM_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE)
		VALUES ( ls_tran_id,'GSM_CUST','AUTOPAY_CODE',ls_autocode,as_auto_code ) ;
	END IF;

	COMMIT;
	ls_temp := f_get_account_company_personal ( as_gsm_no );

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/
