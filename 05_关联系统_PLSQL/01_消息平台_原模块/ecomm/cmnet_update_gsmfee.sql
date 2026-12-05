-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上缴手机话费
*    SP_CMNET_UPDATE_GSMFEE
*    Created by: Robert  99.09.28
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_update_gsmfee (
	as_billno	IN	VARCHAR2,
	as_amount	IN	VARCHAR2,
	as_sysdate	IN	VARCHAR2,
	as_transite	IN	VARCHAR2,
	ai_respcode	OUT	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(16);
ls_receiptno	VARCHAR2(16);
ls_debug	VARCHAR2(100);

ln_temp		NUMBER;
ln_amount	NUMBER;

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

	CURSOR c_net_gsmfee IS
		SELECT CUST_ID, AMOUNT
		FROM E_COMMERCE_GSM_IDENT 
		WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '02' ) AND ( FLAG = 'N' ) AND 
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );

BEGIN

	ls_debug := 'PARM error!!!';
	OPEN c_net_gsmfee;
	FETCH c_net_gsmfee into ls_custid, ln_amount;
	IF c_net_gsmfee%NOTFOUND THEN
		ai_respcode := -1;
		ai_outstring := '非法输入参数1!!!';
		RETURN;
	END IF;
	CLOSE c_net_gsmfee;

	UPDATE E_COMMERCE_GSM_IDENT SET FLAG = 'Y'
	WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '02' ) AND ( FLAG = 'N' ) AND
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );
	COMMIT;

	IF ln_amount <> TO_NUMBER(as_amount)	THEN
		ai_respcode := -1;	
		ai_outstring := '非法输入参数2!!!';
		RETURN;
	END IF;

	ls_debug := 'select gsm_receipt_no_seq error';
        select gsm_receipt_no_seq.nextval
        into ls_receiptno
        from dual;

        ls_debug := 'insert tmp_receipt error';
	INSERT INTO TMP_RECEIPT
		( RECEIPT_NO, CUST_ID, PAY_TYPE, AMOUNT, FLAG, TRAN_DATE, TRAN_SITE, OPR )  
        values(ls_receiptno, ls_custid, 'N', ln_amount, 'C', sysdate, as_transite, '999');

        sp_gsm_receipt(ls_custid, v_resp, v_rtxt);
        if v_resp = 0 then
		ai_respcode := 0;	
		ai_outstring := '缴费成功!!!';
        else
		ai_respcode := -1;	
		ai_outstring := '缴费不成功!!!';
        end if;

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!'||ls_debug;
END;
/
show errors;
