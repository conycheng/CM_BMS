-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    网上购机
*    SP_CMNET_UPDATE_PAGER
*    Created by: Robert  99.09.28
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_cmnet_update_pager (
	as_billno	IN	VARCHAR2,
	as_amount	IN	VARCHAR2,
	as_sysdate	IN	VARCHAR2,
	as_transite	IN	VARCHAR2,
	ai_respcode	OUT	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_temp		VARCHAR2(40);
ls_debug	VARCHAR2(100);
ls_stnid	VARCHAR2(12);
ls_pagno	VARCHAR2(8);
ls_pagmodel	VARCHAR2(40);
ls_netplan	VARCHAR2(20);

ln_amount	NUMBER;

v_resp		NUMBER;
v_rtxt		VARCHAR2(100);

	CURSOR c_net_pager IS
		SELECT STN_ID, PAGE_NO, MODEL_CODE, NET_PLAN
		FROM E_COMMERCE_PAGER_IDENT 
		WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '18' ) AND ( FLAG = 'N' ) AND 
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );

BEGIN

	ls_debug := 'PARM error!!!';
	OPEN c_net_pager;
	FETCH c_net_pager into ls_stnid, ls_pagno, ls_pagmodel, ls_netplan;
	IF c_net_pager%NOTFOUND THEN
		ai_respcode := -1;	
		ai_outstring := '非法输入参数1!!!';
		RETURN;
	END IF;
	CLOSE c_net_pager;

	UPDATE E_COMMERCE_PAGER_IDENT SET FLAG = 'Y'
	WHERE ( E_COMMERCE_ID = as_billno ) AND ( TRAN_TYPE = '18' ) AND ( FLAG = 'N' ) AND
			( TRUNC(TRAN_DATE) = TO_DATE(as_sysdate,'YYYYMMDD') );
	COMMIT;

	IF ln_amount <> TO_NUMBER(as_amount)	THEN
		ai_respcode := -1;	
		ai_outstring := '非法输入参数2!!!';
		RETURN;
	END IF;
	
	sp_post_page('H','1217718','网上购机:'||ls_netplan||'-'||ls_pagmodel,'N','N','B','NOWAIT',v_resp,v_rtxt);
        sp_post_page('E','408668','网上购机:'||ls_netplan||'-'||ls_pagmodel,'N','N','B','NOWAIT',v_resp,v_rtxt);
	ai_respcode := 0;	
	ai_outstring := '缴费成功!!!';
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := -1;	
	ai_outstring := '系统错误!!!'||ls_debug;
END;
/
show errors;
