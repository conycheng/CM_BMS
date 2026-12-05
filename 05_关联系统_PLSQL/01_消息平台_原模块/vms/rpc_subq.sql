-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    查询缴台费结果
*    SP_PAGING_SUB_FEE_QUERY_RESULT
*    Created by: Robert  98.09.06
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_paging_sub_fee_query_result (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);
ls_packid	VARCHAR2(20);

	CURSOR c_log IS
		SELECT CM_PACKDATA FROM CMB_SOCKET_PACK_LOG WHERE PACK_ID = ls_packid;

BEGIN

	ls_type := SUBSTR(ai_instring,1,2);

	IF ls_type <> '44'	THEN		--系统错误；
		ai_outstring := SUBSTR(ai_instring,1,150)||'20'||SUBSTR(ai_instring,153,157);
		RETURN;
	END IF;

	ls_packid := SUBSTR(ai_instring, 75, 12);

	OPEN c_log;
	FETCH c_log into ai_outstring;
	CLOSE c_log;	

EXCEPTION
   WHEN OTHERS THEN
	ai_outstring := SUBSTR(ai_instring,1,150)||'20'||SUBSTR(ai_instring,153,157);
	ROLLBACK;
END;
/
show errors;
@rpc_subf;