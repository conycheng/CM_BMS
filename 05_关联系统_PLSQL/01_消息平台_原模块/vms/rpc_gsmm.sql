-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    查询台费应缴金额
*    SP_gsm_SUB_FEE_QUERY_AMOUNT
*    Created by: Steele  99.02.03
*    Last Updated:
**********************************************/

CREATE OR REPLACE PROCEDURE sp_gsm_sub_fee_query_amount (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS

ls_type		VARCHAR2(2);

ls_temp		VARCHAR2(40);
ls_t1		VARCHAR2(20);
ls_t2		VARCHAR2(20);
ls_custid	VARCHAR2(12);

ls_currency	VARCHAR2(1);
ls_sysdate	VARCHAR2(14);
ls_gsmno        varchar2(20);
ln_temp		NUMBER;
ln_amount	NUMBER;
ln_unuse_amount number;
ln_subno	NUMBER;
ln_t1		NUMBER;
ln_t2		NUMBER;
ln_t3		NUMBER;
ln_t4		NUMBER;
ln_t5		NUMBER;
ln_t6		NUMBER;
ln_respcode	NUMBER;

BEGIN

/*取客户资料及交费参数;*/
	ls_type := SUBSTRB(ai_instring,1,2);
	IF ls_type <> '88'	THEN
		--系统错误；
		ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,157);
		RETURN;
	END IF;

	ls_gsmno := rtrim(substrb(ai_instring,40,20));
	IF LENGTH(ls_gsmno) = 10	THEN
		ls_gsmno := substrb(ls_gsmno,1,3)||'0'||substrb(ls_gsmno,4,7);
	END IF;

	BEGIN
		SELECT CUST_ID into ls_custid FROM gsm_cust 
		 WHERE gsm_no = ls_gsmno;
	EXCEPTION
		WHEN OTHERS THEN
			ai_outstring := SUBSTRB(ai_instring,1,150)||'03'||SUBSTRB(ai_instring,153,157);
			RETURN;		
	END;

	begin
	select NVL(sum(amount),0)
	into ln_amount 
	from debit_note
	where cust_id = ls_custid 
	and   debit_type = 'D'
	and   settle_flag= 'N';
	
	exception
	when others then
		ai_outstring := substrb(ai_instring,137,14)||'20'||substrb(ai_instring,153,157);
		return;
	end;	
	begin
	select nvl(unuse_amount,0) 
	into ln_unuse_amount
	from gsm_cust
	where cust_id = ls_custid;

	exception
	when others then
		ai_outstring := substrb(ai_instring,137,14)||'20'||substrb(ai_instring,153,157);
                return;
 	end;       
	
	IF ln_unuse_amount > 0	THEN
		ln_amount :=ln_amount-ln_unuse_amount;
	END IF;
	
	IF ln_amount < 0	THEN
		ln_amount := 0;
	END IF;
		
        SELECT TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS') into ls_sysdate
        FROM DUAL;
        SELECT LTRIM(TO_CHAR(ln_amount,'09999999999.99')) into ls_temp From dual;
	insert into debug values ( sysdate, ls_temp);

	ls_temp := SUBSTRB(ls_temp,1,11) || SUBSTRB(ls_temp,13,2);
	ai_outstring := SUBSTRB(ai_instring,1,59)||ls_temp||SUBSTRB(ai_instring,73,50)||ls_sysdate||substrb(ai_instring,137,14)||'99'||substrb(ai_instring,153,157);
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_outstring := SUBSTRB(ai_instring,1,150)||'20'||SUBSTRB(ai_instring,153,154);
END;
/

--@rpc_subf;
show errors;
