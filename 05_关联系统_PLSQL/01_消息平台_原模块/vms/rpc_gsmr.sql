-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*****************************************
*    申请银行缴费
*    SP_GSM_SUB_FEE_REQUISTION
*    Created by: Steele 99.02.03
*    Last Updated:
******************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_sub_fee_requistion (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);
ls_custid       varchar2(16);
ls_gsmno	varchar2(20);

BEGIN

        ls_type := SUBSTRB(ai_instring,1,2);
	IF ls_type <> '55' THEN
		--系统错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;

        ls_gsmno := rtrim(substrb(ai_instring,40,20));
        IF LENGTH(ls_gsmno) = 10        THEN
                ls_gsmno := substrb(ls_gsmno,1,3)||'0'||substrb(ls_gsmno,4,7);
        END IF;

	begin

	SELECT CUST_ID into ls_custid FROM gsm_cust
        WHERE gsm_no = ls_gsmno;

	EXCEPTION
		WHEN OTHERS THEN
			ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
			RETURN;		
	END;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'99'||SUBSTRB(ai_instring,153,157);

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
END;
/

@rpc_gsmf;
show errors;
