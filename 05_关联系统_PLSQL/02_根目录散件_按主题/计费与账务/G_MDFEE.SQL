-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_GSM_MODIFY_PRICE
*    Created by: Robert  97.07.08
*    Last Updated: kevin 98.9.5
*    当过户操作时，外地可户过给本地客户时，退保证金
*    本地客户过外地客户时，收保证金
**********************************************/
CREATE OR REPLACE PROCEDURE sp_gsm_modify_price(
	as_tran_type	IN	VARCHAR2,
	as_tran_site	IN	VARCHAR2,
	as_cust_id	IN	tmp_gsm_cust.cust_id%TYPE,
	as_debit_id	OUT	tmp_debit_note_det.debit_id%TYPE,
	ai_respcode	OUT	NUMBER,
	as_resptext	OUT	VARCHAR2
) IS
ls_debug	VARCHAR2(100);
ls_temp		VARCHAR2(20);
ls_debit_id	VARCHAR2(8);
ls_status	VARCHAR2(1);
ls_old_idd      VARCHAR2(1);
ls_gsm_no	VARCHAR2(10);
ls_gsm_no_old	VARCHAR2(10);
ls_serial_no	VARCHAR2(20);
ls_sim_id	VARCHAR2(22);
ls_hold_cardid	VARCHAR2(10);
ls_roaming	VARCHAR2(1);
ls_old_roam	VARCHAR2(1);
ls_idd		VARCHAR2(1);
ls_forward	VARCHAR2(1);
ls_shortnews	VARCHAR2(1);
ls_voice	VARCHAR2(1);
ls_model_code	VARCHAR2(15);
ls_hold_id	VARCHAR2(10);
ls_grt_cert_no  VARCHAR2(20);
ls_loca_type    VARCHAR2(1);

ln_temp_price	NUMBER;
ln_mob_price	NUMBER;
ln_fit_price	NUMBER;
ln_temp		NUMBER;
ld_fee          NUMBER;
ld_rate         NUMBER;
ld_fee_l        NUMBER;
ld_open_date    DATE;

ln_hkcust	VARCHAR2(60);

BEGIN

	SELECT LOCATION_TYPE,idd into ln_hkcust,ls_old_idd FROM GSM_CUST WHERE CUST_ID = as_cust_id;
	IF ln_hkcust = 'H' 	THEN
			ai_respcode := -1002;
			as_resptext := '该客户为香港客户，不允许异动!!!';
			return;
	END IF;

	IF as_tran_type <> '22'	THEN
		SELECT STATUS into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_temp = 'S'	THEN
			ai_respcode := -1002;
			as_resptext := '该客户已停机!!!';
			return;
		ELSIF ls_temp = 'L'	THEN
			ai_respcode := -1002;
			as_resptext := '该客户欠费停机!!!';
			return;
		END IF;
	END IF;

	IF as_tran_type = '21'		THEN
		ls_debug := 'Select status Error!!!';
		SELECT STATUS into ls_status FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_status = 'A' or ls_status = 'L'	THEN
			ai_respcode := -1002;
			as_resptext := '请选择正确停机种类!!!';
			return;
		END IF;
	ELSIF as_tran_type = '22'	THEN
		ls_debug := 'Select status Error!!!';
		SELECT STATUS into ls_status FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_status <> 'A' 	THEN
			ai_respcode := -1002;
			as_resptext := '请选择正常状态!!!';
			return;
		END IF;
		ls_debug := 'Select status Error!!!';
		SELECT STATUS into ls_temp FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_temp = 'A'	THEN
			ai_respcode := -1004;
			as_resptext := '该客户状态正常!!!';
			return;
		END IF;
		IF ls_temp = 'L'	THEN
			ls_debug := 'Select L-status amount Error!!!';
			SELECT NVL(SUM(amount),0) INTO ln_temp FROM DEBIT_NOTE
			 WHERE CUST_ID = as_cust_id AND SETTLE_FLAG = 'N' AND
			       DEBIT_TYPE = 'D' AND DEBIT_DATE < ADD_MONTHS(TRUNC(SYSDATE,'MON'),-1);
			IF ln_temp > 0	then
				ai_respcode := -1003;
				as_resptext := '请先付清所欠话费!!!';
				return;
			END IF;
		END IF;
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		/* 开机费 */
		ls_debug := 'Select price 27 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '27';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 27 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'27',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
	ELSIF as_tran_type = '23'	THEN
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		/* 过户费 */
		ls_debug := 'Select price 15 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '15';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 15 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'15',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
               /*ADD BY KEVIN 98.9.5 */
                ls_debug :='select  location_type from tmp_gsm_cust fail!';
	        SELECT NVL(location_type,'') into ls_loca_type FROM TMP_GSM_CUST
	        WHERE CUST_ID = as_cust_id;
                If (ls_loca_type='L' ) and (ln_hkcust='R' or ln_hkcust='F') and as_tran_site='M12' Then  --转为本地
                   ls_debug := 'Select old guarant_amount Error!!!';
	           SELECT NVL(GUARANT_AMOUNT,0),OPEN_DATE into ln_temp_price,ld_open_date
                   FROM GSM_CUST WHERE cust_id=as_cust_id;  
                   SELECT TO_NUMBER(parm_val) Into ld_rate FROM sys_parm
                     WHERE parm_seg='SYSTEM' AND parm_name='GSM_GUARANT_RATE'; --找利率
                  IF ln_temp_price > 0	THEN
                      --kevin add 98.11.5
                     ld_fee :=ln_temp_price*ld_rate/360 * Round((sysdate - ld_open_date)); --利息 
		     ls_debug := 'Insert tmp_debit_not_det Error!!!';
		     INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		       VALUES (ls_debit_id,'29',ln_temp_price,'个', 1,-ln_temp_price);

		     INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,QTY,FEE )  
		       VALUES (ls_debit_id,'28',ld_fee,1,-ld_fee);
	               UPDATE TMP_GSM_CUST SET GUARANT_AMOUNT = 0
		       WHERE CUST_ID = as_cust_id;
                  END IF;
                ElsIf (ls_loca_type='L' ) and (ln_hkcust='R' or ln_hkcust='F') and as_tran_site<>'M12' Then --kevin 11.30
	              ai_respcode := -51;
                      as_resptext := '该业务需在金威大厦7楼前台做!!!';
                      return;			
                End if;
                If (ln_hkcust='L') AND (ls_loca_type='R' or ls_loca_type='F')  Then --kevin 11.30 本地转外地
                    ls_debug :='select assure_fee error!!!';
                    --MODIFY BY KEVIN 98.11.5
	            --SELECT NVL(assure_price,0) into ln_temp_price FROM assure_price
	              --WHERE location_type=ls_loca_type;   
                      SELECT NVL(TO_NUMBER(parm_val),0) INTO ln_temp_price FROM SYS_PARM
                      WHERE parm_seg='GSM_GUARANT' and parm_name=ls_old_idd;  --是否开IDD
                      if ln_temp_price>0 then
                         ls_debug := 'Insert tmp_debit_not_det Error!!!';
	                 INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		          VALUES (ls_debit_id,'29',ln_temp_price,'个', 1,ln_temp_price);
	                  UPDATE TMP_GSM_CUST SET GUARANT_AMOUNT = ln_temp_price
        		       WHERE CUST_ID = as_cust_id;                  
                      end if;
               End if;
             /* end kevin */
	ELSIF as_tran_type = '24'	THEN
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		ls_debug := 'Select gsm_no Error!!!';
		SELECT GSM_NO into ls_gsm_no FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		/* 选号费 */
		ls_debug := 'Select choose_num_price Error!!!';
		SELECT NVL(CHOOSE_FEE,0), STATUS, TRAN_SITE into ln_temp_price, ls_status, ls_temp
		  FROM GSM_NUM WHERE GSM_NO = ls_gsm_no;
		IF ls_status <> 'A'	THEN
			ai_respcode := -1001;
			as_resptext := '该号码不可用!!!';
			return;
		END IF;
		IF ls_temp <> as_tran_site AND ls_temp <> 'ALL'	THEN
			ai_respcode := -1001;
			as_resptext := '该号码不属于该营业点!!!';
			return;
		END IF;
                --remove by kevin 98.8.21, asked for yang gong
		--SELECT GSM_NO into ls_gsm_no_old FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		--SELECT NVL(CHOOSE_FEE,0) into ln_temp FROM GSM_NUM WHERE GSM_NO = ls_gsm_no_old;
		--ln_temp_price := ln_temp_price - ln_temp;
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det choose_num_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'61',ln_temp_price,'个', 1,ln_temp_price);
		END IF;
		/* 改号费 */
		ls_debug := 'Select price 17 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '17';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 17 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'17',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
	ELSIF as_tran_type = '26'	THEN
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		/* 换机费 */
		ls_debug := 'Select price 10 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '10';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 15 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'10',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
	ELSIF as_tran_type = '27'	THEN
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		/* 机费, 检测费 */
		ls_debug := 'Select model_code Error!!!';
		SELECT MODEL_CODE, M.STATUS, M.TRAN_SITE into ls_model_code, ls_status, ls_temp
		  FROM TMP_GSM_CUST T,MOBILE M
		 WHERE T.SERIAL_NO = M.SERIAL_NO AND CUST_ID = as_cust_id;
		IF ls_status <> 'A'	THEN
			ai_respcode := -1002;
			as_resptext := '该手机不可售!!!';
			return;			
		END IF;
		IF ls_temp <> as_tran_site	THEN
			ai_respcode := -1002;
			as_resptext := '该手机不属于该营业点!!!';
			return;
		END IF;
		ls_debug := 'Select mobile_price Error!!!';
		SELECT NVL(MOB_PRICE,0), NVL(FIT_PRICE,0) into ln_mob_price, ln_fit_price
		  FROM MOBILE_PRICE WHERE MODEL_CODE = ls_model_code;
		IF ln_mob_price > 0	THEN
			ls_debug := 'Insert debit_not_det mob_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'01',ln_mob_price,'台', 1,ln_mob_price);
		END IF;
		IF ln_fit_price > 0	THEN
			ls_debug := 'Insert debit_not_det fitting_price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'07',ln_fit_price,'台', 1,ln_fit_price);
		END IF;
		/* 补机费 */
		ls_debug := 'Select price 09 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '09';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 09 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'09',ln_temp_price,'台', 1,ln_temp_price);
		END IF;
	ELSIF as_tran_type = '28' or as_tran_type = '29'	THEN
		ls_debug := 'Select gsm_no error!!!';
		SELECT GSM_NO into ls_gsm_no FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		ls_debug := 'SIM卡号错误!!!';
		SELECT MODEL_CODE, S.STATUS, S.TRAN_SITE into ls_model_code, ls_status, ls_temp
		  FROM TMP_GSM_CUST T,SIM S
		 WHERE T.SIM_ID = S.SIM_ID AND CUST_ID = as_cust_id;
		IF ls_status <> 'A'	THEN
			ai_respcode := -11;
			as_resptext := '该SIM卡不可用!!!';
			return;			
		END IF;
		IF ls_temp <> as_tran_site	THEN
			ai_respcode := -12;
			as_resptext := '该SIM卡不属于该营业点!!!';
			return;
		END IF;
		IF SUBSTRB(ls_model_code, 4) <> SUBSTRB(ls_gsm_no,1,6)	THEN
			ai_respcode := -13;
			as_resptext := '该SIM卡与号码段不符!!!'||ls_model_code;
			return;
		END IF;
		ls_debug := 'Select debit_id Error!!!';
		select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		/* 换卡费 */
		ls_debug := 'Select price 11 Error!!!';
		SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '11';
		IF ln_temp_price > 0	THEN
			ls_debug := 'Insert debit_not_det 11 price Error!!!';
			INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
			VALUES (ls_debit_id,'11',ln_temp_price,'次', 1,ln_temp_price);
		END IF;
	ELSIF as_tran_type = '30'   THEN
		ls_debug := 'Select roaming Error!!!';
		SELECT roaming into ls_roaming FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT roaming into ls_old_roam FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		SELECT IDD into ls_idd FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_idd <> 'Y' and ls_roaming = 'Y'	then
			ai_respcode := -1005;
			as_resptext := '漫游客户必须开国际长途!!!';
			return;
		END IF;
		IF ls_roaming = 'Y' AND ls_old_roam = 'N'	THEN
			ls_debug := 'Select debit_id Error!!!';
			select gsm_debit_id_seq.nextval into ls_debit_id from dual;
			/* 国际漫游登记费 */
			ls_debug := 'Select price 19 Error!!!';
			SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '19';
			IF ln_temp_price > 0	THEN
				ls_debug := 'Insert debit_not_det 19 price Error!!!';
				INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
				VALUES (ls_debit_id,'19',ln_temp_price,'次', 1,ln_temp_price);
			END IF;
                ELSE 
			select gsm_debit_id_seq.nextval into ls_debit_id from dual;
		END IF;
                --ADD KEVIN 98.11.5
                IF ln_hkcust<>'L' AND as_tran_site='M12' THEN  --非本地用户加IDD收保证金
                   SELECT NVL(GUARANT_AMOUNT,0) INTO ln_temp_price From GSM_CUST WHERE 
                         cust_id=as_cust_id;  --原保证金
                   SELECT NVL(TO_NUMBER(parm_val),0) INTO ld_fee FROM SYS_PARM
                     WHERE parm_seg='GSM_GUARANT' and parm_name=ls_idd; --应该交的保证金

                   if ld_fee - ln_temp_price>0 then  --需交保证金
                         ls_debug := 'Insert tmp_debit_not_det Error!!!';
	                 INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT,QTY,FEE )  
		          VALUES (ls_debit_id,'29','个', 1,-ln_temp_price);  --add kevin 98.12.3

                         ls_debug := 'Insert tmp_debit_not_det Error!!!';
	                 INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT,QTY,FEE )  
		          VALUES (ls_debit_id,'29','个', 1,ld_fee);
	                  UPDATE TMP_GSM_CUST SET GUARANT_AMOUNT = ld_fee
        		       WHERE CUST_ID = as_cust_id;                  
	
                   Elsif ld_fee - ln_temp_price<0 then  --需退保证金
                         Select open_date into ld_open_date from gsm_cust
                         where cust_id=as_cust_id;
                         SELECT TO_NUMBER(parm_val) Into ld_rate FROM sys_parm
                         WHERE parm_seg='SYSTEM' AND parm_name='GSM_GUARANT_RATE'; --找利率
                         IF ln_temp_price > 0	THEN
                            --kevin add 98.11.5
                           ln_temp :=ln_temp_price - ld_fee;
                           ld_fee_L :=ln_temp*ld_rate/360 * ROUND((sysdate - ld_open_date)); --利息 
		           ls_debug := 'Insert tmp_debit_not_det Error!!'||ls_debit_id;
		           INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE)  
		           VALUES (ls_debit_id,'29',ln_temp_price,'个',1,-ln_temp_price);
                            --退原保证金

                          ls_debug := 'Insert tmp_debit_not_det Error!!'||ls_debit_id;
		          INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
		          VALUES (ls_debit_id,'28',ld_fee_l,'次',1,-ld_fee_L); --退利息

                          ls_debug := 'Insert tmp_debit_not_det Error!!-';
		          INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE)  
		           VALUES (ls_debit_id,'29',ld_fee,'个',1,ld_fee);--交保证金

	                  UPDATE TMP_GSM_CUST SET GUARANT_AMOUNT = ld_fee
		          WHERE CUST_ID = as_cust_id;
	
	                END IF;
                  End If;
                ELSIF ln_hkcust<>'L' and as_tran_site<>'M12' THEN     --kevin 98.11.30
	              ai_respcode := -51;
                      as_resptext := '该业务需在金威大厦7楼前台做!!!';
                      return;			
                END IF;
                --END KEVIN
             
	ELSIF as_tran_type = '31'	THEN
		SELECT HOLD_CARD_ID into ls_hold_id FROM GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_hold_id is not null 	THEN
			ls_debug := 'Select debit_id Error!!!';
			select gsm_debit_id_seq.nextval into ls_debit_id from dual;
			/* 持机证费 */
			ls_debug := 'Select price 25 Error!!!';
			SELECT NVL(PRICE,0) into ln_temp_price FROM GSM_FEE_PRICE WHERE FEE_TYPE = '25';
			IF ln_temp_price > 0	THEN
				ls_debug := 'Insert debit_not_det 15 price Error!!!';
				INSERT INTO TMP_DEBIT_NOTE_DET (DEBIT_ID,FEE_TYPE,UNIT_FEE,UNIT,QTY,FEE )  
				VALUES (ls_debit_id,'25',ln_temp_price,'次', 1,ln_temp_price);
			END IF;
		END IF;
	ELSIF as_tran_type = '32'	THEN
		SELECT CALL_FORWARD,CALL_SHORTNEWS,CALL_VOICE
		 into ls_forward,ls_shortnews,ls_voice
		  FROM TMP_GSM_CUST WHERE CUST_ID = as_cust_id;
		IF ls_voice = 'Y'	THEN
			IF (ls_shortnews ='N') or ls_forward <> 'Y'  THEN
				ai_respcode := -11;
				as_resptext := '必须与呼叫转移+短信服务打包!!!';
				return;			
			END IF;
		END IF;
		IF (ls_shortnews = 'C') OR (ls_shortnews = 'H')	THEN
			IF  (ls_forward <> 'Y') THEN
				ai_respcode := -11;
				as_resptext := '必须与呼叫转移打包!!';
				return;			
			END IF;
		END IF;
		IF ls_shortnews = 'Y'	THEN
			IF ls_forward <> 'Y' or ls_voice <> 'Y' THEN
				ai_respcode := -11;
				as_resptext := '必须与呼叫转移+语音信箱打包!!!';
				return;			
			END IF;
		END IF;
	
	END IF;

	COMMIT;
	as_debit_id := ls_debit_id;
	ai_respcode := 0;
	as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug||SQLERRM;
END;
/