-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    F_GET_ACCOUNT_COMPANY_PERSONAL
*    Created by: Robert  98.02.05
*    Last Updated:
*    '88' 对私帐户,  '99' 对公帐户
**********************************************/

CREATE OR REPLACE FUNCTION f_get_account_company_personal(
	as_gsmno	IN	VARCHAR2 )
 RETURN VARCHAR2 is

ls_temp		VARCHAR2(10);
ls_addcode	VARCHAR2(100);
ls_bank		VARCHAR2(3);
ls_account	VARCHAR2(25);
ls_autocode	VARCHAR2(8);

ln_temp		NUMBER;

begin

	SELECT AUTOPAY_BANK, AUTOPAY_BANK_ACCOUNT
	  into ls_bank, ls_account FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;

	IF	ls_bank = '02'	THEN
		ls_autocode := '0101';
		SELECT SUBSTR(ls_account,1,1) into ls_temp FROM DUAL;
		IF	ls_temp = '2'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '03'	THEN
		ls_autocode := '0104';
		SELECT SUBSTR(ls_account,6,1) into ls_temp FROM DUAL;
		IF	ls_temp = '5'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '04'	THEN
		ls_autocode := '0103';
		SELECT SUBSTR(ls_account,5,1) into ls_temp FROM DUAL;
		IF	ls_temp = '0'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '05'	THEN
		ls_autocode := '0105';
		SELECT LENGTH(ls_account) into ln_temp FROM DUAL;
		IF	ln_temp = 15	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '06'	THEN
		ls_autocode := '0103';
		SELECT LENGTH(ls_account) into ln_temp FROM DUAL;
		IF	ln_temp = 13	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '07'	THEN
		ls_autocode := '0103';
		SELECT LENGTH(ls_account) into ln_temp FROM DUAL;
		SELECT SUBSTR(ls_account,7,1) into ls_temp FROM DUAL;
		IF	ln_temp = 13	THEN
			ls_addcode := '99';
		ELSE
			IF	ls_temp = '6'	THEN
				ls_addcode := '99';
			ELSE
				ls_addcode := '88';
			END IF;
		END IF;
	ELSIF	ls_bank = '08'	THEN
		ls_autocode := '0103';
		SELECT SUBSTR(ls_account,5,1) into ls_temp FROM DUAL;
		IF	ls_temp <> '0'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '09'	THEN
		ls_autocode := '0106';
		SELECT LENGTH(ls_account) into ln_temp FROM DUAL;
		IF	ln_temp = 13	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '10'	THEN
		ls_autocode := '0103';
		SELECT SUBSTR(ls_account,7,3) into ls_temp FROM DUAL;
		IF	ls_temp <> '100'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSIF	ls_bank = '12'	THEN
		ls_autocode := '0103';
		SELECT SUBSTR(ls_account,1,2) into ls_temp FROM DUAL;
		IF	ls_temp = '10'	THEN
			ls_addcode := '99';
		ELSE
			ls_addcode := '88';
		END IF;
	ELSE	
		ls_autocode := '0103';
		ls_addcode := '88';
	END IF;

	IF ls_bank is null or ls_bank = ''	then
		ls_autocode := null;
	ELSE
		ls_autocode := ls_autocode || ls_bank || ls_addcode;
	END IF;
	UPDATE GSM_CUST SET AUTOPAY_CODE = ls_autocode WHERE GSM_NO = as_gsmno;
	COMMIT;

	RETURN 'OK';

EXCEPTION
   WHEN OTHERS THEN
	RETURN 'ERROR';
end;
/
show error;