-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************/
/*    SP_BAZAAR_OPEN                          */				 				
/*    Created by:  Cony Chen 2000.01.19       */
/*    传呼机百货化系统客户注册BMS调用开台程序 */	 
/**********************************************/
CREATE OR REPLACE PROCEDURE sp_bazaar_open(  
	v_stn_id		IN	VARCHAR2,	--客户输入的总台号  
	v_page_no		IN	NUMBER,		--客户输入的传呼号  
	v_password_in		IN	NUMBER,		--客户输入的初始密码  
	v_password_update	IN	NUMBER,		--客户输入的修改密码  
	as_due_date		OUT	VARCHAR2,	--计算的客户的台费有效期  
	v_return_flag		OUT	VARCHAR2,	  
	v_return_text		OUT	VARCHAR2
	)IS
	temp_flag		NUMBER(3);		--过程中调用的临时变量  
	as_cust_id		VARCHAR2(15);  
	as_cust_name		VARCHAR2(60);  
	as_stn_flag		VARCHAR2(1);		--客户一机多台的标志,1为是,0为否  
	as_stn_id_2		VARCHAR2(4);		--客户第二总台号  
	ai_page_no_2		NUMBER;			--客户第二传呼号  
	as_netplan_2		VARCHAR2(2);		--客户第二总台的网络计划  
	as_pager_serial_no	VARCHAR2(20);  
	ai_feemonths		NUMBER(2);		--客户交纳台费月数  
	ai_submonth		NUMBER(2);		--送客户台费月数  
	as_freq1		VARCHAR2(5);  
	as_capcode1		VARCHAR2(7);  
	as_serplan		VARCHAR2(20);  
	as_netplan		VARCHAR2(2);  
	as_stn_type		VARCHAR2(2);		--客户总台类型  
	as_pay_tran_id		VARCHAR2(15);  
	as_sto_tran_id		VARCHAR2(15);  
	as_ser_tran_id		VARCHAR2(15);  
	ai_pager_price		NUMBER(7,2);  
	ai_pager_disc		NUMBER(7,2);  
	ai_com_price		NUMBER(7,2);  
	ai_com_disc		NUMBER(7,2);  
	ai_amount		NUMBER(7,2);		--客户交易中应交纳的总金额  
	as_pager_class		VARCHAR2(1);  
	as_content		VARCHAR2(50);  
	as_model_code		VARCHAR2(6);  
	as_bazaar_code		VARCHAR2(3);		--传呼机百货化销售的百货商场代码  
	as_bms_code		VARCHAR2(2);		--BMS_CODE,系统的公司名称
	ai_respcode		NUMBER(10);  
	as_resptext		VARCHAR2(200);  
	ad_due_date		DATE;  
/*定义CURSOR传呼机百货化系统客户的资料*/  
CURSOR	c_bazaar IS  
	SELECT	stn_flag,cust_name,com_price,fee_month,sub_month,com_disc,freq1,capcode1,service_plan,  
		pager_serial_no,net_plan,pager_price,pager_disc,model_code,amount,bazaar_code
	FROM	bazaar_open_temp  
	WHERE	stn_id_1 = v_stn_id and page_no_1 = v_page_no and status = 'A';  
BEGIN  
 
 /*定义为深圳公司BMS系统*/
 as_bms_code := 'SZ';
  
 /*判断是否有满足条件的预录的资料，条件是输入的条件是否有如下条件的台号和传呼号的资料*/  
 /*serial_no 为传呼机百货化销售的预录序列号*/  
 
 SELECT COUNT(*)  INTO TEMP_FLAG FROM BAZAAR_OPEN_TEMP  
 WHERE STN_ID_1 = V_STN_ID AND PAGE_NO_1 = V_PAGE_NO AND STATUS = 'A';  

 if	temp_flag=0 then  
	V_RETURN_FLAG := '1';  
	V_RETURN_TEXT := '台号传呼号输入错误,无相应的预录资料!';  
	RETURN;  
 END IF;  

 /*判断客户输入的初始密码是否正确*/  
 SELECT COUNT(*) INTO TEMP_FLAG FROM BAZAAR_OPEN_TEMP  
 WHERE  STN_ID_1 = V_STN_ID AND PAGE_NO_1 = V_PAGE_NO AND PASSWORD = V_PASSWORD_IN;  

 IF	TEMP_FLAG = 0 THEN  
	V_RETURN_FLAG := '1';  
	V_RETURN_TEXT := '客户输入密码错误!';  
	RETURN;  
 END IF;
  
 OPEN c_bazaar;  

 FETCH	c_bazaar INTO  as_stn_flag,as_cust_name,ai_com_price,ai_feemonths,ai_submonth,ai_com_disc,as_freq1,as_capcode1,as_serplan,  
 	as_pager_serial_no,as_netplan,ai_pager_price,ai_pager_disc,as_model_code,ai_amount,as_bazaar_code;  
 CLOSE	c_bazaar;  
 
 /*Insert customer information to 客户表(cust);*/  
 
 /*取得新的客户编号*/  
 select cust_id_seq.nextval into as_cust_id from dual;  
 
 /*as_bms_code为深圳的BMS_CODE,as_bazaar_code为传呼机百货化销售的商场代码*/  
 as_cust_id :=  as_bms_code || as_bazaar_code || as_cust_id ;  
 
 /*CUST表需要增加内容需要考虑?*/  
 insert into cust (cust_id,type,name) VALUES (as_cust_id,'P',as_cust_name);  
 
 /*计算客户的台费有效期*/  
 /*计算公式为系统日期加客户台费月数再加上送客户台费月数*/  
 select add_months(sysdate,(ai_feemonths + ai_submonth)) into ad_due_date from dual;  
 
 /*Insert 总服务表(Gen_ser)*/  
 /*'B'代表传呼机百货化开台*/  
 INSERT INTO GEN_SER	( CUST_ID,SER_TYPE,OPEN_TYPE,CUST_TYPE,STATUS,OPEN_OPR,OPEN_SITE,OPEN_DATE,DUE_DATE)  
 VALUES			( as_cust_id,'P','P','N','A','BMS',as_bazaar_code,sysdate,ad_due_date );  
 
 /*判断传呼机是否可用或仓库数量是否正确*/  
 select count(*) INTO TEMP_FLAG FROM PAGER  
 WHERE ( FREQ1 = as_freq1 ) AND ( CAPCODE1 = as_capcode1 ) AND ( STATUS = 'A' ) AND ( LOCATION = as_bazaar_code );  
 
 IF	TEMP_FLAG = 0 THEN  
 	V_RETURN_FLAG := '1';  
 	V_RETURN_TEXT := '传呼机不可用!';  
 	ROLLBACK;
	RETURN;  
 END IF;

 SELECT NVL(QTY,0) INTO TEMP_FLAG FROM STO_MAS  
 WHERE ( MODEL_CODE = as_model_code ) AND ( SPEC1 = as_freq1 ) AND ( TYPE = 'N' ) AND ( LOCATION = as_bazaar_code );

 IF	TEMP_FLAG = 0 THEN  
  	V_RETURN_FLAG := '1';  
  	V_RETURN_TEXT := '传呼机库存数量不正确!';  
 	RETURN;  
 END IF;  
 
 /*传呼机相应标志位置为可用*/  
 UPDATE PAGER SET STATUS = 'E' WHERE ( FREQ1 = as_freq1 ) AND (CAPCODE1 = as_capcode1 ) AND ( STATUS = 'A' ) AND ( LOCATION = as_bazaar_code );  

 /*传呼机库存数量相应减少*/  
 /*传呼机类型为新机*/  
 UPDATE STO_MAS SET QTY = QTY - 1  
 WHERE (MODEL_CODE = as_model_code ) AND ( SPEC1 = as_freq1 ) AND ( TYPE = 'N' ) AND (LOCATION = as_bazaar_code) ;  

 /*Insert 传呼服务主表(Pag_ser)*/  
 INSERT INTO PAG_SER (CUST_ID,SERVICE_PLAN,SERIAL_NO,USE_DATE)  
 VALUES (as_cust_id,as_serplan,as_pager_serial_no,sysdate );  

 /*判断客户的台号传呼号是否可用*/  
 SELECT NVL(COUNT(*),0) INTO TEMP_FLAG FROM PAGE_NUM WHERE STN_ID = V_STN_ID AND PAGE_NO = V_PAGE_NO AND STATUS = 'A';  
 
 IF	TEMP_FLAG = 0 THEN  
  	V_RETURN_FLAG := '1';  
  	V_RETURN_TEXT := '客户所用第一台号传呼号不可用!';  
 	ROLLBACK;
	RETURN;  
 END IF;
  
 /*INSERT INTO 传呼服务细表(pag_ser_det)*/  
 INSERT INTO PAG_SER_DET ( CUST_ID,STN_ID,PAGE_NO,STATUS,NET_PLAN,REPL_PASS)  
 VALUES (as_cust_id,v_stn_id,v_page_no,'A',as_netplan,v_password_update );  

 UPDATE PAGE_NUM  SET STATUS = 'E' where STN_ID = V_STN_ID AND PAGE_NO = V_PAGE_NO AND STATUS = 'A';
 
 /*如果为秘书台则需要输入秘书台招呼语*/  
 SP_STNTYPE(v_stn_id,v_page_no,as_stn_type);  
 
 if	as_stn_type = '12' or as_stn_type = '22' then  
 	INSERT INTO SEC_SER  (STN_ID,PAGE_NO,SEC_SER_TYPE,LANGUAGE,CALL_WORD,REPL_WORD )  
 	VALUES ( v_stn_id,v_page_no,'01','1','请问哪位找?','请问有何贵干?' )  ;  
 end if;

 /*如果客户为一机多台的客户*/  
 IF AS_STN_FLAG = 1 THEN  
  /*取得客户的第二总台号和第二传呼号*/  
  select stn_id_2,page_no_2,net_plan_2 into as_stn_id_2,ai_page_no_2,as_netplan_2 from bazaar_open_temp  
  where  STN_ID_1 = V_STN_ID AND PAGE_NO_1 = V_PAGE_NO;
 
  /*判断客户的台号传呼号是否可用*/  
  SELECT NVL(COUNT(*),0) INTO TEMP_FLAG FROM PAGE_NUM WHERE STN_ID = AS_STN_ID_2 AND PAGE_NO = AI_PAGE_NO_2 AND STATUS = 'A';  

  IF	TEMP_FLAG = 0 THEN  
  	V_RETURN_FLAG := '1';  
  	V_RETURN_TEXT := '客户所用第二台号传呼号不可用!';  
  	RETURN;  
  END IF;
  
  /*INSERT INTO 传呼服务细表(pag_ser_det)*/  
  INSERT INTO PAG_SER_DET (CUST_ID,STN_ID,PAGE_NO,STATUS,NET_PLAN,REPL_PASS)  
  VALUES (as_cust_id,as_stn_id_2,ai_page_no_2,'A',as_netplan_2,v_password_update );  

  UPDATE PAGE_NUM  SET STATUS = 'E' where STN_ID = as_stn_id_2 AND PAGE_NO = ai_page_no_2 AND STATUS = 'A';	

  /*如果为秘书台则需要输入秘书台招呼语*/  
  SP_STNTYPE(as_stn_id_2,ai_page_no_2,as_stn_type);  

  if	as_stn_type = '12' or as_stn_type = '22' then  
  	INSERT INTO SEC_SER (STN_ID,PAGE_NO,SEC_SER_TYPE,LANGUAGE,CALL_WORD,REPL_WORD )  
  	VALUES ( as_stn_id_2,ai_page_no_2,'01','1','请问哪位找?','请问有何贵干?' )  ;  
  end if;  
 
 end if;  

 /*取得客户交易的费用交易号*/  
 select pay_tran_id_seq.nextval into as_pay_tran_id from dual;  
 as_pay_tran_id := as_bms_code || as_pay_tran_id ;  
 
 /*INSERT 费用主表pay*/  
 INSERT INTO PAY  
 (PAY_TRAN_ID,CUST_ID,FLAG,TRAN_DATE,TRAN_SITE,OPR,CURRENCY,PAY_TYPE1,AMOUNT1,PAY_NUM1,CARD_TYPE1,PAY_TYPE2,AMOUNT2,PAY_NUM2,CARD_TYPE2,MEMO )  
 VALUES ( as_pay_tran_id,as_cust_id,'N',sysdate,as_bazaar_code,'BMS','R','C',ai_amount,null,null,null,null,null,null,null )  ;  
 
 /*INSERT 费用细表pay_det*/  
 /*机价,折扣人为'SALES'*/  
 IF AI_PAGER_DISC <> 0 THEN
 	INSERT INTO PAY_DET (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO,DISC_MAN,FREE_UNIT_QTY,MODEL_CODE,SERVICE_PLAN ,MEMO)  
 	VALUES (as_pay_tran_id,'11',ai_pager_price,ai_pager_disc,(ai_pager_price - ai_pager_disc),null,'SALES',null,as_model_code,as_serplan,null)  ;  
 ELSE
 	INSERT INTO PAY_DET (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO,DISC_MAN,FREE_UNIT_QTY,MODEL_CODE,SERVICE_PLAN ,MEMO)  
 	VALUES (as_pay_tran_id,'11',ai_pager_price,ai_pager_disc,(ai_pager_price - ai_pager_disc),null,NULL,null,as_model_code,as_serplan,null)  ;  
 END IF;	
 
 /*台费  kevin+ 00/3/15 start_date & end_date*/  
 IF AI_COM_DISC <> 0 THEN
 	INSERT INTO PAY_DET (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO,DISC_MAN,FREE_UNIT_QTY,MODEL_CODE,SERVICE_PLAN,START_DATE,END_DATE,MEMO)  
 	VALUES (as_pay_tran_id,'12',(ai_com_price * ai_feemonths),ai_com_disc,( (ai_com_price * ai_feemonths) - ai_com_disc ),null,'SALES',ai_submonth,as_model_code,as_serplan,TRUNC(SYSDATE),TRUNC(ad_due_date),null)  ;  
 ELSE
 	INSERT INTO PAY_DET (PAY_TRAN_ID,FEE_TYPE,ORIG_AMOUNT,PAY_DISC,AMOUNT,INV_NO,DISC_MAN,FREE_UNIT_QTY,MODEL_CODE,SERVICE_PLAN,START_DATE,END_DATE,MEMO)  
 	VALUES (as_pay_tran_id,'12',(ai_com_price * ai_feemonths),ai_com_disc,( (ai_com_price * ai_feemonths) - ai_com_disc ),null,NULL,ai_submonth,as_model_code,as_serplan,TRUNC(SYSDATE),TRUNC(ad_due_date),null)  ;  
 END IF;	

 /*取得新的仓库交易号*/  
 select sto_tran_id_seq.nextval into as_sto_tran_id from dual;  
 as_sto_tran_id := as_bms_code || as_sto_tran_id ;  
 
 /*Insert 货仓交易表(STO_TRAN)*/  
 /*仓库交易类型为出库，新机卖出*/  
 INSERT INTO STO_TRAN (STO_TRAN_ID,TRAN_TYPE,TRAN_CLASS,SUB_TRAN_TYPE,MODEL_CODE,SERIAL_NO,QTY,LOCATION,TRAN_DATE,FLAG,SPEC1,OBJECT,OPR,PAY_TRAN_ID)  
 VALUES ( as_sto_tran_id,'O','N','51',as_model_code,as_pager_serial_no,1,as_bazaar_code,sysdate,'Y',as_freq1,as_cust_id,'BMS',as_pay_tran_id )  ;  

 /*Insert 服务交易表(ser_tran)*/  
 /*取得新的服务交易号*/  
 select ser_tran_id_seq.nextval into as_ser_tran_id from dual;  
 as_ser_tran_id := as_bms_code || as_ser_tran_id;  
 
 INSERT INTO "SER_TRAN" ( "SER_TRAN_ID","CUST_ID","SER_TYPE","TRAN_TYPE","TRAN_DATE","DESCRIPT","OPR","TRAN_SITE","FLAG","PAY_TRAN_ID","PAY_TRAN_ID2","TEL_OPR" )  
 VALUES ( as_ser_tran_id,as_cust_id,'P','21',sysdate,'百货化开台','BMS',as_bazaar_code,'Y',AS_PAY_TRAN_ID,NULL,NULL);  

 update bazaar_open_temp set status = 'E' WHERE  stn_id_1 = v_stn_id and page_no_1 = v_page_no and status = 'A';
 
 V_RETURN_FLAG := '0';  
 V_RETURN_TEXT := '恭喜百货化开台成功!';	 

 COMMIT;  
 
 /*客户资料传输置容错*/  
 sp_post_write(v_stn_id,v_page_no,'BMS',ai_respcode,as_resptext);  
 
 IF AI_RESPCODE <> 0 THEN
 	update ser_tran set flag = 'E' where cust_id = as_cust_id and tran_type = '21';
 END IF;	
 		
 /*如果客户为一机多台的客户*/  
 IF	AS_STN_FLAG = 1 THEN  
 	
 	sp_post_write(as_stn_id_2,ai_page_no_2,'BMS',ai_respcode,as_resptext);  
 	
 	IF AI_RESPCODE <> 0 THEN
 		update ser_tran set flag = 'E' where cust_id = as_cust_id and tran_type = '21';
 	END IF;
 	
 END IF;
  
 /*出CALL给客户台费有效期*/ 
--kevin modify 2000/3/15 'yyyy.mm.dd'--->'yyyymmdd' for pager_class='D' 
 select to_char(due_date, 'yyyymmdd'), pager_class 
 into as_due_date,as_pager_class  
 from gen_ser g, pag_ser s, pager p, pager_model m  
 where g.cust_id = s.cust_id and s.serial_no = p.serial_no and  
 p.model_code = m.model_code and g.cust_id = as_cust_id;  
 
 if as_pager_class = 'C' then  
   as_content := '您的台费有效期为'||substrb(as_due_date,1,4)||'年'||substrb(as_due_date,5,2)||
	       	'月'||substrb(as_due_date,7,2)||'日';  --kevin+ 00/3/15
 else  
   as_content := '3388 ' || as_due_date;  
 end if;  
 
 sp_post_page(v_stn_id,v_page_no,as_content,'N','N','A','NOWAIT',ai_respcode,as_resptext);  
 
 IF AI_RESPCODE <> 0 THEN
 	update ser_tran set flag = 'E' where cust_id = as_cust_id and tran_type = '21';
 END IF;
 
 COMMIT;
 
EXCEPTION  
 WHEN NO_DATA_FOUND THEN  
  ROLLBACK;  
  V_RETURN_FLAG := '1';  
  V_RETURN_TEXT := '数据错误!';  
  RETURN;  
 WHEN OTHERS THEN  
  ROLLBACK;  
  V_RETURN_FLAG := '1';  
  V_RETURN_TEXT := '其它错误!';  
  RETURN;  
END;
/
