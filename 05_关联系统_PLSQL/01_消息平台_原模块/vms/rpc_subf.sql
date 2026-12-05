-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*	FOR SOCKET -- RPC 
*	CALL OTHER SUB_SP
*    SP_PAGING_SUB_FEE
*    Created by: Robert  98.09.06
*    Last Updated:	99.05.26
**********************************************/

CREATE OR REPLACE PROCEDURE sp_paging_sub_fee (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);
ls_comid	VARCHAR2(6);
ls_outstring	VARCHAR2(400);
ls_packid	VARCHAR2(12);
ls_notype	VARCHAR2(2);

ln_packlen	NUMBER;

BEGIN

	ln_packlen := LENGTHB(ai_instring);
	IF ln_packlen <> 309	THEN
		ls_outstring := ai_instring;
		ai_outstring := ls_outstring;
		ls_packid := TO_CHAR(ln_packlen);
		IF ai_instring IS not NULL	THEN
			INSERT INTO CMB_SOCKET_PACK_LOG ( TRAN_DATE, CMB_PACKDATA, CM_PACKDATA, PACK_ID )
			VALUES ( SYSDATE, ai_instring, ls_outstring, ls_packid ); 
			commit;
		END IF;		
		RETURN;
	END IF;

	ls_type := SUBSTRB(ai_instring,1,2);
	ls_outstring := ai_instring;

	ls_comid := SUBSTR(ai_instring,3,6);
	ls_notype := ltrim(rtrim(substr(ai_instring,40,2)));

	IF ls_notype <> '13' AND ls_comid = '000505'	THEN
		ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
		RETURN;		
	END IF;

	IF ls_notype = '13' AND ls_comid = '000505'	THEN
		IF ls_type = '88'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			SP_GSM_SUB_FEE_QUERY_AMOUNT(ai_instring, ls_outstring);
		ELSIF ls_type = '89'	THEN
			ls_outstring := ai_instring;
		ELSIF ls_type = '12'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			sp_gsm_pay_amount(ai_instring, ls_outstring);
		ELSIF ls_type = '55'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			sp_gsm_sub_fee_requistion(ai_instring, ls_outstring);
		ELSIF ls_type = '44'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
--			SP_PAGING_SUB_FEE_QUERY_RESULT(ai_instring, ls_outstring);
		END IF;
	ELSE
		IF ls_type = '88'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			SP_PAGING_SUB_FEE_QUERY_AMOUNT(ai_instring, ls_outstring);
		ELSIF ls_type = '89'	THEN
			ls_outstring := ai_instring;
		ELSIF ls_type = '12'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			SP_PAGING_SUB_FEE_UPDATE(ai_instring, ls_outstring);
		ELSIF ls_type = '55'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			SP_PAGING_SUB_FEE_REQUISTION(ai_instring, ls_outstring);
		ELSIF ls_type = '44'	THEN
			ls_packid := SUBSTR(ai_instring, 75, 12);
			SP_PAGING_SUB_FEE_QUERY_RESULT(ai_instring, ls_outstring);
		END IF;
	END IF;	

	ai_outstring := ls_outstring;
	INSERT INTO CMB_SOCKET_PACK_LOG ( TRAN_DATE, CMB_PACKDATA, CM_PACKDATA, PACK_ID )
	VALUES ( SYSDATE, ai_instring, ls_outstring, ls_packid ); 

	commit;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
END;
/
show errors;
