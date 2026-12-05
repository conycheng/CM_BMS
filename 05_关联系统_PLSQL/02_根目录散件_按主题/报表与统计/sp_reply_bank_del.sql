-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    银行缴费删除
*    输入参数: as_stn(台号+传呼号/手机号),ai_fee(交费金额)
*              as_type(P柯机/M手机),as_source(请求来源)
*    输出参数: ai_respcode,as_resptext
*    Created by Windy 2000/03/13
**********************************************/
CREATE OR REPLACE PROCEDURE sp_reply_bank_del(
    as_stn		IN	VARCHAR2,
    ai_fee		IN	NUMBER,
    as_currency		IN 	VARCHAR2,
    as_type		IN	VARCHAR2,
    as_source		IN	VARCHAR2,
    ai_respcode		OUT	NUMBER,
    as_resptext		OUT	VARCHAR2
) IS
ls_temp		varchar2(40);
ls_stnid	varchar2(4);
ln_pageno	number(7);
ln_position	number(2);
ls_custid	varchar2(15);
ls_debug	VARCHAR2(200);

ls_pay_tranid	VARCHAR2(10);
ls_ser_tranid	VARCHAR2(10);
ls_tran_type	VARCHAR2(2);
ls_duedate	varchar2(20);
ls_latepay	VARCHAR2(40);

li_count	NUMBER(2);
ls_paytype1	VARCHAR2(1);
ls_paytype2	VARCHAR2(1);
ls_paynum1	VARCHAR2(16);
ls_paynum2	VARCHAR2(16);
li_amount	NUMBER(8,2);
li_chk_amount	NUMBER(10,2);
li_chk_balance	NUMBER(10,2);
li_balance_undo	NUMBER(10,2);
ls_receiptno	VARCHAR2(8);

CURSOR c_sertran IS
  SELECT ser_tran_id,pay_tran_id
  FROM ser_tran
  WHERE tran_site=as_source AND flag<>'N' AND tran_type='31' AND 
        tran_date>=TRUNC(sysdate) AND tran_date < TRUNC(sysdate+1) AND
        cust_id=ls_custid
  ORDER BY ser_tran_id DESC;
CURSOR c_check_status IS
  SELECT OLD_VALUE FROM SER_TRAN_VALUE
    WHERE SER_TRAN_ID = ls_ser_tranid AND TABLE_NAME = 'PAG_SER_DET';
CURSOR c_get_stn_pageno IS
    SELECT stn_id,page_no FROM pag_ser_det WHERE cust_id= ls_custid;
    
CURSOR C_pay_det_fee61 IS
    SELECT AMOUNT FROM PAY_DET 
    WHERE PAY_TRAN_ID = ls_pay_tranid AND FEE_TYPE = '61';

BEGIN
 If as_type='P' Then
  ls_temp := f_get_stn_id(as_stn);
  IF ls_temp = '0'	THEN
    --用户号总台错误；
    ai_respcode := -2001;
    as_resptext := '用户号总台错误'||ls_temp;
    RETURN;
  ELSE
    SELECT INSTR(ls_temp,'.') into ln_position FROM DUAL;
    ls_stnid := SUBSTRB(ls_temp,1,ln_position - 1);
    ln_pageno := TO_NUMBER(SUBSTRB(ls_temp,ln_position+1,LENGTH(ls_temp)-ln_position));
  END IF;
  
  ls_debug := 'Select cust_id...';
  SELECT cust_id INTO ls_custid FROM PAG_SER_DET 
    WHERE stn_id=ls_stnid AND page_no=ln_pageno;
  
  OPEN c_sertran;  
--  LOOP
    FETCH c_sertran INTO ls_ser_tranid,ls_pay_tranid;
    CLOSE c_sertran;
    IF ls_pay_tranid='' THEN
      ai_respcode := -1;
      as_resptext :='无交易可删除';
      RETURN;
    END IF;
    SELECT amount1 INTO li_amount FROM pay 
    WHERE pay_tran_id=ls_pay_tranid AND currency=as_currency;
    IF li_amount<>ai_fee THEN
      ai_respcode := -2002;
      as_resptext := '金额不符，不能作废';
      return;
    END IF;
    
    UPDATE SER_TRAN SET FLAG='N', pay_tran_id=NULL
      WHERE SER_TRAN_ID = ls_ser_tranid;

    SELECT OLD_VALUE INTO ls_duedate FROM SER_TRAN_VALUE
    WHERE ser_tran_id=ls_ser_tranid AND table_name = 'GEN_SER';
  
    UPDATE GEN_SER SET DUE_DATE = TO_DATE(ls_duedate,'yyyy.mm.dd')
    WHERE CUST_ID = ls_custid;
  
    ls_latepay := '';
    OPEN c_check_status;
    FETCH c_check_status INTO ls_latepay;
    CLOSE c_check_status;
    IF ls_latepay <> '' THEN
      UPDATE pag_ser_det SET status = 'L' WHERE cust_id = ls_custid;
      UPDATE gen_ser SET status = 'S' WHERE cust_id = ls_custid;
    END IF;

    SELECT COUNT(*) INTO li_count 
    FROM PAY_DET WHERE PAY_TRAN_ID = ls_pay_tranid AND FEE_TYPE = '14';
    If li_count > 0 THEN
      UPDATE PAG_SER SET LIC_DATE = ADD_MONTHS(lic_date,-12) WHERE cust_id=ls_custid;
    END IF;

    SELECT PAY_TYPE1,PAY_TYPE2,PAY_NUM1,PAY_NUM2
     INTO ls_paytype1,ls_paytype2,ls_paynum1,ls_paynum2 FROM PAY
     WHERE PAY_TRAN_ID = ls_pay_tranid;

    IF ls_paytype1 = 'Q' THEN
      SELECT amount1 INTO li_amount FROM pay WHERE pay_tran_id=ls_pay_tranid;

      SELECT chk_amount, chk_balance INTO li_chk_amount, li_chk_balance
      FROM chk WHERE chk_id=ls_paynum1;
			
      IF li_chk_amount>=li_amount+li_chk_balance THEN
	UPDATE CHK SET chk_balance=li_chk_balance + li_amount
	 WHERE CHK_ID=ls_paynum1;
      ELSE
	UPDATE CHK SET chk_balance = li_chk_amount
	 WHERE CHK_ID = ls_paynum1;
      END IF;
    ELSIF ls_paytype1 = 'P' THEN
      UPDATE PREPAY SET STATUS='N' WHERE PREPAY_ID=ls_paynum1;
    END IF;
    IF ls_paytype2 = 'Q' THEN
      SELECT amount2 INTO li_amount FROM pay WHERE pay_tran_id=ls_pay_tranid;

      SELECT chk_amount, chk_balance INTO li_chk_amount,li_chk_balance
       FROM chk WHERE chk_id = ls_paynum2;

      IF li_chk_amount >= li_amount + li_chk_balance THEN
 	UPDATE CHK SET chk_balance = li_chk_balance + li_amount
	 WHERE CHK_ID= ls_paynum2;
      ELSE
	UPDATE CHK SET chk_balance = li_chk_amount
	 WHERE CHK_ID = ls_paynum2;
      END IF;
    ELSIF ls_paytype2 = 'P' THEN
      UPDATE PREPAY SET STATUS='N' WHERE PREPAY_ID=ls_paynum2;
    END IF;

    li_balance_undo := 0;
    OPEN C_pay_det_fee61;
    FETCH C_pay_det_fee61 INTO li_balance_undo;
    CLOSE C_pay_det_fee61;
    IF li_balance_undo <> 0 then
      UPDATE PAG_SER SET RMB_BALANCE = RMB_BALANCE - li_balance_undo
	WHERE CUST_ID = ls_custid;
    end if;

    DELETE FROM PAY_DET WHERE PAY_TRAN_ID=ls_pay_tranid;

    DELETE FROM PAY WHERE PAY_TRAN_ID = ls_pay_tranid;
    COMMIT;
   
    ai_respcode := 0;
    as_resptext := '作废成功!!!';
    ls_stnid:='';
 /*   IF ls_latepay = 'L' THEN
      OPEN c_get_stn_pageno;
      FETCH c_get_stn_pageno INTO ls_stnid,ln_pageno;
      CLOSE c_get_stn_pageno;
      IF ls_stnid<>'' THEN
        sp_post_modify (ls_stnid,ln_pageno,'S','L','WAIT',ai_respcode,as_resptext);
        IF ai_respcode < 0 THEN
	  UPDATE ser_tran SET flag='E' WHERE cust_id= ls_custid and
	  tran_date >= TRUNC(sysdate);
	  commit;
	  ai_respcode := -1;
	  as_resptext := '传呼机资料传送不成功!!!';
        ELSE
          ai_respcode := 0;
	  as_resptext := '资料传送成功!!!';
        END IF;
      END IF;
    END IF;*/
 -- END LOOP;
 ELSIF as_type='M' Then
   SELECT count(*) into li_count FROM GSM_CUST WHERE gsm_no=as_stn;
   IF li_count <= 0  Then
    ai_respcode := -2001;
    as_resptext := '用户号总台错误';
   END IF;
   SELECT cust_id into ls_custid FROM GSM_CUST WHERE gsm_no=as_stn;
   SELECT receipt_no INTO ls_receiptno FROM RECEIPT
   WHERE ( CUST_ID=ls_custid and flag = 'C' ) AND 
         (TRAN_DATE >= (select max(tran_date) from receipt 
         where cust_id = ls_custid and flag = 'C' ) );
   sp_gsm_delete_receipt(ls_custid,ls_receiptno,'BMS',as_source,ai_respcode,as_resptext);
   IF ai_respcode=0 THEN
     as_resptext := 'OK';
   ELSE
     as_resptext :='Error sp_gsm_delete_receipt...';
   END IF;
 END IF;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK;
    ai_respcode := -1;
    as_resptext := ls_debug || SQLERRM;
  WHEN OTHERS THEN
    ROLLBACK;
    ai_respcode := -1;
    as_resptext := ls_debug || ':' || SQLERRM;
END;
/
SHOW ERRORS; 
