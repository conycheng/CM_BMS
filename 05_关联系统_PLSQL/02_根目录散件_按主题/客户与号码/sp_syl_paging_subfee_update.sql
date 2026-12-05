-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    缴台费 
*    SP_SYL_PAGING_SUBFEE_UPDATE
*    Created by: Robert  98.09.06
*    Last Updated: Cony Chen For 深银联缴费	
**********************************************/

CREATE OR REPLACE PROCEDURE sp_syl_paging_subfee_update (
	ai_instring	IN	VARCHAR2,
	ai_outstring	OUT	VARCHAR2
) IS
ls_type		VARCHAR2(2);
ls_temp		VARCHAR2(40);
ls_custid	VARCHAR2(12);
ls_stnid	VARCHAR2(4);
ls_serviceplan	VARCHAR2(20);
ls_modelcode	VARCHAR2(20);
ls_currency	VARCHAR2(1);
ls_sysdate	VARCHAR2(14);
ls_startdate	VARCHAR2(10);
ls_old_duedate	VARCHAR2(20);
ls_new_duedate	VARCHAR2(20);
ls_status	VARCHAR2(1);
ls_payid	VARCHAR2(12);
ls_tranid	VARCHAR2(12);
ls_bmscode	VARCHAR2(2);
ls_xsd        varchar2(2);
ls_pagerclass	VARCHAR2(1);
ls_duedate	VARCHAR2(20);
ls_debug	VARCHAR2(100);
ln_pageno	NUMBER;
ln_all_amount	NUMBER;
ln_temp		NUMBER;
ln_payfee	NUMBER;
ln_amount	NUMBER;
ln_subno	NUMBER;
ln_licfee	NUMBER;
ln_disc		NUMBER;
ln_subprice	NUMBER;
ln_freemonth	NUMBER;
ln_balancefee	NUMBER;
ln_oldbalance	NUMBER;
ls_serviceplan_temp	varchar2(20);
ls_pagclass_temp	varchar2(1);
ls_date_temp		varchar2(14);
ln_subprice_temp	number;
v_resp		NUMBER;
v_rtxt		VARCHAR2(100);
ln_promotion	NUMBER(3);
	
CURSOR	c_stnid_pageno IS
	SELECT STN_ID, PAGE_NO FROM PAG_SER_DET WHERE CUST_ID = ls_custid;
	
BEGIN

	select to_char(sysdate,'yyyymmddhh24miss') into ls_date_temp from dual;
	
	ls_temp := f_get_stn_id(SUBSTRB(ai_instring, 66, 20));
	
	IF ls_temp = '0'	THEN
		--用户号总台错误；
		ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||SUBSTRB(ai_instring,66,20)||'99';
		RETURN;
	ELSE
		SELECT INSTR(ls_temp,'.') into ln_temp FROM DUAL;
		ls_stnid := SUBSTRB(ls_temp,1,ln_temp - 1);
		ln_pageno := TO_NUMBER(SUBSTRB(ls_temp, ln_temp + 1, LENGTH(ls_temp) - ln_temp ));
	END IF;
	
	BEGIN
		SELECT CUST_ID into ls_custid FROM PAG_SER_DET
		WHERE STN_ID = ls_stnid AND PAGE_NO = ln_pageno;
	EXCEPTION
		WHEN OTHERS THEN
			--用户号传呼号错误；
			ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||SUBSTRB(ai_instring,66,20)||'99';
		RETURN;
	END;
	
	SELECT SERVICE_PLAN into ls_serviceplan_temp FROM PAG_SER WHERE CUST_ID = ls_custid;
	
	SELECT PAGER_CLASS into ls_pagclass_temp FROM PAG_SER S, PAGER P, PAGER_MODEL M
	WHERE S.SERIAL_NO = P.SERIAL_NO AND M.MODEL_CODE = P.MODEL_CODE AND CUST_ID = ls_custid;
	
	SELECT NVL(CURR_SUB_PRICE,0) into ln_subprice_temp FROM COM_PRICE
	WHERE SERVICE_PLAN = ls_serviceplan_temp AND PAGER_CLASS = ls_pagclass_temp AND CURRENCY = 'R';
	
	--kevin+01/7/2
	ls_xsd := SUBSTRB(ai_instring,94,2);
	if substr(ls_xsd,2,1) = 'T' then
	   ls_xsd := substr(ls_xsd,1,1);
	end if;
	--end +
	ls_temp := SUBSTRB(ai_instring, 86, 7)||'.'|| ls_xsd;
	
	ln_payfee := TO_NUMBER(ls_temp,'0999999.99');
	
	select floor(ln_payfee/ln_subprice_temp) into ln_subno from dual;
	
	SP_PAGING_GET_SUB_FEE(ls_custid,'R',ln_subno,ln_subprice,ln_disc,
		ln_freemonth,ln_amount,ln_licfee,ln_balancefee,ln_oldbalance,
		ls_startdate,ls_status,ls_serviceplan,v_resp);
	
	IF v_resp = 0	THEN
	--windy+ 2000.11 
	/*old
	  If (ls_stnid in ('H','C','E','F','9991')) OR (ls_stnid >= '5501' and ls_stnid<'5525')
            Or (ls_stnid>='5526' and ls_stnid<='5533') OR (ls_stnid>='5541' and ls_stnid<='5550') then
  	    If ln_subno = 3 Then
     	      ln_promotion := 1;
    	    else
    	      ln_promotion := floor(ln_subno/6)*3;
    	    end if;
          elsif ls_stnid in ('I','H2','D6','D8','D9') THEN
    	    ln_promotion := floor(ln_subno/6)*1;
          elsif ls_stnid='D5' Then
    	    if ln_subno = 12 Then
    	      ln_promotion := 2;
    	    end if;
          elsif ls_stnid in ('A','5525') Then
            if ln_subno>=3 Then
              ln_promotion := ln_subno;
            end if;
          end if;
          */
      If (ls_stnid in ('H','C','E','F','9991','A')) OR (ls_stnid >= '5501' and ls_stnid<='5533')
         OR (ls_stnid>='5541' and ls_stnid<='5550') then
  	If ln_subno=3 Then
          ln_promotion := 1;
        ElsIf ln_subno >= 4 Then
     	 ln_promotion := floor(ln_subno/2);
    	end if;
      elsif ls_stnid in ('I','H2','D6','D8','D9') THEN
    	if ln_subno >= 6 Then
    	  ln_promotion := floor(ln_subno/2);
    	end if;
      end if;
   
          ln_freemonth := NVL(ln_freemonth,0) + NVL(ln_promotion,0);
          
		IF ln_amount <> ln_payfee	THEN
			--金额不符;
			ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||SUBSTRB(ai_instring,85,20)||'55';
			RETURN;
		END IF;
		/*Update Due_date,Lic_date,Balance,status*/
		ls_debug := 'Select old_due_date error!!!';
		SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_old_duedate
		FROM GEN_SER WHERE CUST_ID = ls_custid;
		ls_debug := 'Update due_date error!!!'|| ls_custid  ||'*' ||sqlcode|| '*' || ls_startdate ||'*' ||to_char(ln_payfee) || '*' ||to_char(ln_subprice_temp)||to_char(ln_subno);
		/*dbms_output.put_line(ls_startdate);*/
		UPDATE GEN_SER
		SET DUE_DATE = ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'),ln_subno + nvl(ln_freemonth,0))
		WHERE CUST_ID = ls_custid;
		ls_debug := 'Select new_due_date error!!!';
		SELECT TO_CHAR(DUE_DATE,'YYYY.MM.DD') INTO ls_new_duedate
		FROM GEN_SER WHERE CUST_ID = ls_custid;
		IF ln_oldbalance > 0	THEN
			ls_debug := 'Update rmb_balance error!!!';
			UPDATE PAG_SER SET RMB_BALANCE = RMB_BALANCE - ln_oldbalance
			WHERE CUST_ID = ls_custid;
		END IF;
		IF ln_licfee > 0	THEN
			ls_debug := 'Update lic_date error!!!';
			UPDATE PAG_SER SET LIC_DATE = ADD_MONTHS(LIC_DATE, 12) WHERE CUST_ID = ls_custid;
		END IF;
		IF ls_status = 'L' THEN
			ls_debug := 'Update pag_ser_det status error!!!';
			UPDATE PAG_SER_DET SET STATUS = 'A' WHERE CUST_ID = ls_custid;
			ls_debug := 'Update gen_ser status error!!!';
			UPDATE GEN_SER SET STATUS = 'A' WHERE CUST_ID = ls_custid;
		END IF;
		/*Insert Pay,pay_det,Ser_Tran,Ser_tran_value*/
		ls_debug := 'Select model_code error!!!';
		SELECT MODEL_CODE into ls_modelcode
		FROM PAG_SER S, PAGER P
		WHERE S.SERIAL_NO = P.SERIAL_NO AND CUST_ID = ls_custid;
		ls_debug := 'Select bms_code error!!!';
		SELECT PARM_VAL into ls_bmscode FROM SYS_PARM
		WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'BMS_CODE';
		ls_debug := 'Select pay_id error!!!';
		SELECT TO_CHAR(PAY_TRAN_ID_SEQ.NEXTVAL) into ls_payid FROM DUAL;
		ls_payid := ls_bmscode || ls_payid;
		ls_debug := 'Select tran_id error!!!';
		SELECT TO_CHAR(SER_TRAN_ID_SEQ.NEXTVAL) into ls_tranid FROM DUAL;
		ls_tranid := ls_bmscode || ls_tranid;
		ls_debug := 'Insert pay error!!!';
		INSERT INTO PAY
	    	( PAY_TRAN_ID, CUST_ID, FLAG, TRAN_DATE, TRAN_SITE, OPR, CURRENCY , PAY_TYPE1 , AMOUNT1 )
		VALUES ( ls_payid, ls_custid, 'L', sysdate, 'SYL', 'SYL', 'R', 'T', ln_amount);
		ls_debug := 'Insert pay_det_12 error!!!';
                if ln_disc<1 then
                   ln_all_amount :=ln_subprice*ln_subno*ln_disc;
                   ln_disc :=ln_subprice*ln_subno*(1 - ln_disc);
                elsif ln_disc>1 then
                   ln_all_amount:=ln_subprice*ln_subno - ln_disc;
                elsif ln_disc=1 then
                   ln_all_amount :=ln_subprice*ln_subno;
                   ln_disc :=0;
                end if;
		INSERT INTO PAY_DET
		( PAY_TRAN_ID, FEE_TYPE, ORIG_AMOUNT, PAY_DISC, AMOUNT, FREE_UNIT_QTY,
	 	  MODEL_CODE, SERVICE_PLAN , START_DATE, END_DATE, INV_NO)
		VALUES
		( ls_payid,'12',ln_subprice*ln_subno,ln_disc,
		  ln_all_amount,ln_freemonth,ls_modelcode,
		  ls_serviceplan,TO_DATE(ls_startdate,'YYYY.MM.DD'),
		  ADD_MONTHS(TO_DATE(ls_startdate,'YYYY.MM.DD'),(ln_subno+ln_freemonth)),
		  null);
		IF ln_licfee > 0	THEN
			ls_debug := 'Insert pay_det_14 error!!!';
			INSERT INTO PAY_DET
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)
			VALUES ( ls_payid,'14',ln_licfee,0,ln_licfee,null);
		END IF;
		IF ln_balancefee > 0 THEN
			ls_debug := 'Insert pay_det_35 error!!!';
			INSERT INTO PAY_DET
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)
			VALUES
			( ls_payid,'35',ln_balancefee,0,ln_balancefee,null);
		END IF;
		IF ln_oldbalance > 0	THEN
			ls_debug := 'Insert pay_det_61 error!!!';
 			INSERT INTO PAY_DET
			( PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO)
			 VALUES ( ls_payid,'61',-1*ln_oldbalance,
			0,-1*ln_oldbalance,null);
		END IF;
		ls_debug := 'Insert ser_tran error!!!';
		INSERT INTO SER_TRAN
		( SER_TRAN_ID,CUST_ID,SER_TYPE,TRAN_TYPE,TRAN_DATE,DESCRIPT,
		  OPR,TRAN_SITE,FLAG,PAY_TRAN_ID )
		VALUES
		( ls_tranid,ls_custid,'P','31',sysdate,'深银联缴台费','SYL',
		   'SYL','Y',ls_payid);
		ls_debug := 'Insert ser_tran_value error!!!';
		INSERT INTO SER_TRAN_VALUE
		( SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )
 		VALUES ( ls_tranid,'GEN_SER','DUE_DATE',ls_old_duedate,ls_new_duedate);
		IF ls_status = 'L'	THEN
			INSERT INTO SER_TRAN_VALUE
			( SER_TRAN_ID,TABLE_NAME,FIELD_NAME,OLD_VALUE,NEW_VALUE )
	 		VALUES ( ls_tranid,'PAG_SER_DET','STATUS','L','A');
		END IF;
		COMMIT;
		IF ls_status = 'L' THEN
			OPEN c_stnid_pageno;
			LOOP
				FETCH c_stnid_pageno into ls_stnid, ln_pageno;
				EXIT WHEN c_stnid_pageno%NOTFOUND;
		        sp_post_modify(ls_stnid,ln_pageno,'S','A','NOWAIT',v_resp,v_rtxt);
				IF v_resp <> 0	THEN
					UPDATE SER_TRAN SET FLAG = 'E' WHERE SER_TRAN_ID = ls_tranid;
				END IF;
			END LOOP;
			CLOSE c_stnid_pageno;
		END IF;
		COMMIT;
		ls_debug := 'Select duedate post error!!!';
		SELECT TO_CHAR(DUE_DATE,'YYYY MM DD') into ls_duedate FROM GEN_SER WHERE CUST_ID = ls_custid;
		ls_debug := 'Select pager_class error!!!';
		SELECT PAGER_CLASS into ls_pagerclass FROM PAG_SER S, PAGER P, PAGER_MODEL M
		WHERE CUST_ID = ls_custid AND S.SERIAL_NO = P.SERIAL_NO AND
		       M.MODEL_CODE = P.MODEL_CODE;
		IF ls_pagerclass = 'D'	THEN
			sp_post_page(ls_stnid,ln_pageno,'3388'||ls_duedate,'N','N','B','BMS',v_resp,v_rtxt);
		ELSE
			sp_post_page(ls_stnid,ln_pageno,'台费到期日'||ls_duedate,'N','N','B','BMS',v_resp,v_rtxt);
		END IF;
		
		ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'01';
		
	ELSE
	
		ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'99';
		
	END IF;
	
EXCEPTION

   WHEN OTHERS THEN
        dbms_output.put_line(sqlerrm);
	ROLLBACK;
	INSERT INTO DEBUG VALUES (SYSDATE, 'conychen'||ls_debug);
	COMMIT;
	ai_outstring := '0082'||SUBSTRB(ai_instring,5,12)||ls_date_temp||SUBSTRB(ai_instring,31,30)||SUBSTRB(ai_instring,66,20)||'99';
END;
/
show errors;
