-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/***********************************************    
*    SP_DMS_POST
*    Created by: Robert  98.09.15
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_dms_post (
	as_type		IN	VARCHAR2,
	as_bmsuser	IN	VARCHAR2,
	as_transite	IN	VARCHAR2,
	as_custid	IN	VARCHAR2,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(200);
ls_debug	VARCHAR2(200);

ls_useracc	VARCHAR2(32);
ls_type		VARCHAR2(2);
ls_passwd	VARCHAR2(16);
ls_usertype	VARCHAR2(2);
ls_userclass	VARCHAR2(2);
ls_status	VARCHAR2(2);
ls_intright	VARCHAR2(3);
ls_mail		VARCHAR2(1);
ls_badtag	VARCHAR2(1);
ls_conntype	VARCHAR2(2);
ls_connspeed	VARCHAR2(4);
ls_accttype	VARCHAR2(2);
ls_nodeno	VARCHAR2(4);
ls_content	VARCHAR2(200);

ld_requdate	DATE;

	CURSOR c_slt_postdata IS
		SELECT CONTENT FROM SLT_POSTDATA
		 WHERE USER_ACCOUNT = ls_useracc AND
			ACTION_CODE = ls_type;

BEGIN

	ls_nodeno := '7550';
	ls_debug := 'Select user_account error!!!';
	SELECT USER_ACCOUNT into ls_useracc FROM DMS_CUST
	 WHERE CUST_ID = as_custid;

	ls_mail :='1';
	IF as_type = '01'	THEN 
		ls_type := 'AU';
	--Add_user
		ls_debug := 'Select dms_cust error!!!';
		SELECT PASSWORD, CUST_TYPE, NVL(UNIT_CLASS,'0F'), NVL(STATUS,'0A'),
			NVL(SERVICE_TYPE,'0'), NVL(DEBIT_TYPE,'01'), 
			NVL(DIAL_TYPE,'01'), NVL(HIGHT_SPEED,0)
		  into ls_passwd, ls_usertype, ls_userclass, ls_status,
 			ls_intright, ls_accttype, ls_conntype, ls_connspeed
		  FROM DMS_CUST
		 WHERE CUST_ID = as_custid;
		ls_debug := 'value usertype error!!!';
		IF ls_usertype = '1'	THEN
			ls_usertype := '02';
		ELSE
			ls_usertype := '01';
		END IF;
		ls_debug := 'value status error!!!';
		IF ls_status = 'L'	THEN
			ls_status := '0S';
			ls_badtag := '0';
		ELSIF ls_status = 'S'	THEN
			ls_status := '0S';
			ls_badtag := '0';
		ELSIF ls_status = 'D'	THEN
			ls_status := '0D';
			ls_badtag := '0';
		ELSIF ls_status = 'B'	THEN
			ls_status := '0D';
			ls_badtag := '1';
		ELSE
			ls_status := '0A';
			ls_badtag := '0';
		END IF;
		ls_debug := 'value intright error!!!';
		IF ls_intright = 'A'	THEN
			ls_intright := '0';
		ELSE
			ls_intright := '1';
		END IF;

		ls_connspeed := '01';
		ls_content := ls_passwd || ' ' || ls_useracc || ' ' || ls_nodeno || ' ' ||
			ls_usertype || ' ' || ls_userclass || ' ' || ls_status || ' ' || 
			ls_intright || ' ' || ls_mail || ' ' || ls_badtag || ' ' || 
			ls_conntype || ' ' || ls_connspeed || ' ' || ls_accttype;
	ELSIF as_type = '12'	THEN
		ls_type := 'CP';
	--Chang_password
		ls_debug := 'Select password error!!!';
		SELECT PASSWORD,USER_ACCOUNT into ls_passwd,ls_useracc FROM DMS_CUST
		 WHERE CUST_ID = as_custid;
		ls_content := ls_passwd;
		ld_requdate :=sysdate;
	ELSIF as_type = '13'	THEN
		ls_type := 'DU';
	--Del_user
	ELSIF as_type = '14'	THEN	
	ls_type := 'SU';
	--Stop_user
	ELSIF as_type = '15'	THEN
		ls_type := 'OU';
	--Open_user
	ELSIF as_type = '16'	THEN
		ls_type := 'OM';
	--Open_mail
	ELSIF as_type = '17'	THEN
		ls_type := 'SM';
	--Stop_mail	
	ELSE
		--ai_respcode := '-1';
		--as_resptext := 'Input type error!!!';
		RETURN;
	END IF;

	ls_debug := 'sysdate error!!!';
	SELECT TO_CHAR(SYSDATE, 'DD') into ls_temp FROM DUAL;
	IF ls_temp < '21' AND ls_temp > '17'	THEN
		ld_requdate := TRUNC(SYSDATE, 'MON') + 20;
	ELSE
		ld_requdate := SYSDATE;
	END IF;
	ls_useracc := RTRIM(ls_useracc);

/*	ai_respcode := 123;
	as_resptext := ls_useracc || '*' || ls_type;
	return;*/

	ls_temp := NULL;
	OPEN c_slt_postdata;
	FETCH c_slt_postdata into ls_temp;
	CLOSE c_slt_postdata;
	
	IF ls_temp is NULL or ls_temp = ''	THEN
		ls_debug := 'Insert slt_postdata error!!!';
		INSERT INTO SLT_POSTDATA
	  		( USER_ACCOUNT, ACTION_CODE, DELI_DATE, READ_FLAG,
			  CONTENT, BMS_USER, TRAN_SITE, REQU_DATE )
	  	VALUES
			( ls_useracc, ls_type, sysdate, 'N', 
			  ls_content, as_bmsuser, as_transite, ld_requdate);
                ls_debug :='insert slt_postdata@gzlink error';
                insert into slt_postdata@gzlink
                   (select * from slt_postdata where user_account=ls_useracc);  			  
	ELSE
		ls_debug := 'Update sle_postdata error!!!';
		UPDATE SLT_POSTDATA 
		   SET DELI_DATE = sysdate, READ_FLAG = 'N', CONTENT = ls_content,
			BMS_USER = as_bmsuser, TRAN_SITE = as_transite,
			 REQU_DATE = ld_requdate, resp_code = null
		 WHERE USER_ACCOUNT = ls_useracc AND
			ACTION_CODE = ls_type;
                 ls_debug :='update slt_postdata@gzlink error';			
                 UPDATE slt_postdata@gzlink 
		   SET DELI_DATE = sysdate, READ_FLAG = 'N', CONTENT = ls_content,
			BMS_USER = as_bmsuser, TRAN_SITE = as_transite,
			 REQU_DATE = ld_requdate, resp_code = null
		 WHERE USER_ACCOUNT = ls_useracc AND
			ACTION_CODE = ls_type;
                   			
	END IF;
	COMMIT;

	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug||SQLERRM;
END;
/
show errors;