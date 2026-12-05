-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
  /**********************************************
*    F_GET_SP_SERVICE
*    Created by: Robert  97.11.04
*    Last Updated:
*    1--呼叫转移, 2--三方通话, 3--遇忙回叫,
*    4--呼叫等待与保持, 6--主叫显示, 7--传真,
*    9--呼叫限制, j--数据通信, 5--短信服务,
*    :--语音信箱
**********************************************/


CREATE OR REPLACE FUNCTION f_get_sp_service(
	as_gsmno	IN	VARCHAR2 )
 RETURN VARCHAR2 is

ls_temp		VARCHAR2(1);
ls_spserv_str	VARCHAR2(100);

begin

	ls_spserv_str := '';
	SELECT CALL_FORWARD INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y' THEN   
		ls_spserv_str := ls_spserv_str || '1';
	END IF;
	SELECT CALL_THREE INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '2';
	END IF;
	SELECT CALL_CAL INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '3';
	END IF;
	SELECT CALL_WAIT INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '4';
	END IF;
	SELECT CALL_SHORTNEWS INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF (ls_temp = 'Y') or (ls_temp ='C') or (ls_temp ='H') THEN   --C中文秘书服务H配送95800
		ls_spserv_str := ls_spserv_str || '5';
	END IF;
	SELECT CALL_DISPLAY INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '6';
	END IF;
	SELECT CALL_FAX INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '7';
	END IF;
	SELECT CALL_CONFINE INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || '9';
	END IF;
	SELECT CALL_DATA INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || 'j';
	END IF;
	SELECT CALL_VOICE INTO ls_temp FROM GSM_CUST
	 WHERE GSM_NO = as_gsmno;
	IF ls_temp = 'Y'	THEN
		ls_spserv_str := ls_spserv_str || ':';
	END IF;

	IF ls_spserv_str = '' or ls_spserv_str is null	THEN
		ls_spserv_str := '$';
	END IF;
	return ls_spserv_str;
	
EXCEPTION
   WHEN OTHERS THEN
	return 'error';
end;
/
show error;