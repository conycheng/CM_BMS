-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--bp机营业点营业日报表
--Create by kevin 98.06.29
--last modify by kevin 98.07.06

CREATE OR REPLACE PROCEDURE sp_bp_daily (
   v_site       IN  VARCHAR2,
   v_coin_type  IN  VARCHAR2,
   v_b_date     IN  VARCHAR2,
   v_e_date     IN  VARCHAR2,
   v_err_code   OUT NUMBER,
   v_err_desc   OUT VARCHAR2
)
IS

   ls_err_code   NUMBER(10);
   ls_err_msg    VARCHAR2(100);
   i             NUMBER;
   ls_freq	VARCHAR2(10);
   ls_fee_type   VARCHAR2(10);
   ls_fee_desc   VARCHAR2(40);
   ls_report_sort VARCHAR2(10);
   report_type    VARCHAR2(2);
   report_flag    VARCHAR2(2):='0';
   ls_report_desc VARCHAR2(40);
   item_flag      BOOLEAN;
   del_row_flag   VARCHAR2(1) :='N';
   item_no        NUMBER:=1;
   item_in        VARCHAR2(3);
   ls_service_plan VARCHAR2(20);
   ls_model_code   VARCHAR2(20);
   ld_row_id          NUMBER :=1;
   ld_col_id          NUMBER :=1;
   ln_orig_fee        NUMBER;
   qty             NUMBER;
   amount          NUMBER;
   curr_price      NUMBER;
   ls_descript     VARCHAR2(40);
   report_sort     VARCHAR2(3);
   service_plan_desc VARCHAR2(60);
   item_flag_no    NUMBER:=1;
   pay_disc_dis        NUMBER;
   ld_pay_disc     NUMBER;
   pag_class       VARCHAR2(1);
   sin_amount      NUMBER(10,2);
   call_sin_price  NUMBER(10,2);
   mon_unit_qty    NUMBER(5);
   call_fee_amount NUMBER(10,2) :=0;
   orig_amount     NUMBER(10,2);

   CURSOR C_FEE_TYPE IS
	SELECT CODE, DESCRIPT, REPORT_SORT
	  FROM DATA_DICT, report_sales_temp
	 WHERE TYPE = 'FEE_TYPE' and 
			 currency = v_coin_type and
			 code = fee_type and
			 tran_site = v_site
	ORDER BY REPORT_SORT;
   CURSOR C_BP_FEE1 IS 
	SELECT COUNT(PAY_DET.PAY_TRAN_ID),   
	       PAY_DET.MODEL_CODE,PAY_DET.SERVICE_PLAN,SUM(AMOUNT),CURR_PRICE,DESCRIPT,
	       PAGER.FREQ1,model.report_sort
	FROM PAY_DET,PAY,PAGER_PRICE,MODEL,PAG_SER,PAGER
	WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) AND
	      ( PAGER_PRICE.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
	      ( PAGER_PRICE.CURRENCY = PAY.CURRENCY ) AND
	      ( MODEL.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
	      ( PAGER_PRICE.TYPE = '1' ) AND
	      ( PAY.CUST_ID = PAG_SER.CUST_ID ) AND
	      ( PAG_SER.SERIAL_NO = PAGER.SERIAL_NO ) AND
	      ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	      ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	      ( TRAN_SITE = v_site ) AND  
	      ( FEE_TYPE = '11' ) AND ( PAY.CURRENCY = v_coin_type )
	GROUP BY PAY_DET.MODEL_CODE,PAY_DET.SERVICE_PLAN,CURR_PRICE,DESCRIPT,PAGER.FREQ1,model.report_sort
	ORDER BY MODEL.REPORT_SORT;
    CURSOR C_BP_FEE2 IS
	SELECT COUNT(PAY_DET.PAY_TRAN_ID), SUM(AMOUNT), PAY_DISC
	FROM PAY_DET,PAY,PAG_SER,PAGER
	WHERE ( PAY.CUST_ID=PAG_SER.CUST_ID AND PAG_SER.SERIAL_NO=PAGER.SERIAL_NO) AND
              ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
	      ( PAY.TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	      ( PAY.TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	      ( PAY.TRAN_SITE = v_site ) AND
              ( PAGER.FREQ1 = ls_freq ) AND   
	      ( PAY_DET.FEE_TYPE = '11' ) AND ( PAY_DET.SERVICE_PLAN = ls_service_plan ) AND
	      ( PAY_DET.MODEL_CODE = ls_model_code) AND ( PAY.CURRENCY = v_coin_type )
	GROUP BY PAY_DET.PAY_DISC
	ORDER BY PAY_DET.PAY_DISC desc;

	CURSOR C2 IS  
	  SELECT PAY_DET.SERVICE_PLAN,PAGER_MODEL.PAGER_CLASS,SUM(AMOUNT),CURR_SUB_PRICE
	    FROM PAY_DET,PAY,PAGER_MODEL,COM_PRICE
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
				( PAY_DET.MODEL_CODE = PAGER_MODEL.MODEL_CODE ) AND
				( COM_PRICE.SERVICE_PLAN = PAY_DET.SERVICE_PLAN ) AND
				( COM_PRICE.PAGER_CLASS = PAGER_MODEL.PAGER_CLASS ) AND
				( COM_PRICE.CURRENCY = PAY.CURRENCY ) AND
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = '12' ) AND ( PAY.CURRENCY = v_coin_type )
		GROUP BY PAGER_MODEL.PAGER_CLASS, PAY_DET.SERVICE_PLAN,CURR_SUB_PRICE
		ORDER BY CURR_SUB_PRICE;
	CURSOR C2A IS  
	  SELECT PAY_DET.SERVICE_PLAN,PAGER_MODEL.PAGER_CLASS,SUM(AMOUNT),CURR_RENT_PRICE
	    FROM PAY_DET,PAY,PAGER_MODEL,COM_PRICE
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
				( PAY_DET.MODEL_CODE = PAGER_MODEL.MODEL_CODE ) AND
				( COM_PRICE.SERVICE_PLAN = PAY_DET.SERVICE_PLAN ) AND
				( COM_PRICE.PAGER_CLASS = PAGER_MODEL.PAGER_CLASS ) AND
				( COM_PRICE.CURRENCY = PAY.CURRENCY ) AND
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = '70' ) AND ( PAY.CURRENCY = v_coin_type )
		GROUP BY PAGER_MODEL.PAGER_CLASS, PAY_DET.SERVICE_PLAN,CURR_SUB_PRICE
		ORDER BY CURR_SUB_PRICE;

	CURSOR C21 IS
            SELECT SUM( round(MONTHS_BETWEEN(END_DATE,START_DATE)) - FREE_UNIT_QTY ),
			 SUM(AMOUNT), PAY_DISC
            FROM PAY_DET,PAY,PAGER_MODEL
            WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
		         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
		         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
		         ( TRAN_SITE = v_site ) AND  
		         ( FEE_TYPE = ls_fee_type ) AND
			( PAGER_MODEL.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
			( PAY_DET.SERVICE_PLAN = ls_service_plan) and
			( PAGER_MODEL.PAGER_CLASS = pag_class) AND ( CURRENCY = v_coin_type )
            GROUP BY PAY_DISC
            ORDER BY PAY_DISC DESC;
      CURSOR C3 IS
	SELECT COUNT(PAY_DET.PAY_TRAN_ID),SUM(AMOUNT),PAY_DISC
	  FROM PAY_DET,PAY
	WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	      ( TRAN_SITE = v_site ) AND  
     	      ( FEE_TYPE = ls_fee_type ) AND ( CURRENCY = v_coin_type )
        GROUP BY PAY_DISC ORDER BY PAY_DISC DESC;
	CURSOR C4 IS 
	  SELECT COUNT(PAY_DET.PAY_TRAN_ID),   
	         ORIG_AMOUNT,MODEL_CODE,SUM(AMOUNT)
	    FROM PAY_DET,PAY
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
   	      ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = ls_fee_type ) AND ( CURRENCY = v_coin_type )
		GROUP BY ORIG_AMOUNT, MODEL_CODE
		ORDER BY ORIG_AMOUNT, MODEL_CODE;
	CURSOR C41 IS
	  SELECT COUNT(PAY_DET.PAY_TRAN_ID), SUM(AMOUNT), PAY_DISC
	    FROM PAY_DET,PAY
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  ( MODEL_CODE = ls_model_code ) AND
	         ( FEE_TYPE = ls_fee_type ) AND ( ORIG_AMOUNT = ln_orig_fee ) AND
			   ( CURRENCY = v_coin_type )
		GROUP BY PAY_DISC
		ORDER BY PAY_DISC desc;
	CURSOR C5 IS  
	  SELECT COUNT(PAY_DET.PAY_TRAN_ID),   
	         ORIG_AMOUNT,SUM(AMOUNT)
	    FROM PAY_DET,PAY
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
   	      ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = ls_fee_type ) AND ( CURRENCY = v_coin_type )
		GROUP BY ORIG_AMOUNT
		ORDER BY ORIG_AMOUNT;
	CURSOR C51 IS
	   SELECT COUNT(PAY_DET.PAY_TRAN_ID), SUM(AMOUNT), PAY_DISC
	    FROM PAY_DET,PAY
	   WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = ls_fee_type ) AND ( ORIG_AMOUNT = orig_amount ) AND
			   ( CURRENCY = v_coin_type )
		GROUP BY PAY_DISC
		ORDER BY PAY_DISC desc;

BEGIN

   ls_err_msg  :='INSERT INTO report_sales_temp select ... fail';
   INSERT INTO report_sales_temp(tran_site,currency,fee_type)
  	select pay.tran_site, pay.currency, pay_det.fee_type
	 from pay,pay_det
	where pay.pay_tran_id = pay_det.pay_tran_id and
			pay.tran_site = v_site and 
			pay.currency = v_coin_type and
         TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') AND  
         TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 
	group by pay_det.fee_type, pay.tran_site, pay.currency ;
   COMMIT;
   DELETE FROM bp_daily_report2 WHERE tran_site=v_site and currency=v_coin_type;
   DELETE FROM bp_daily_report WHERE  tran_site=v_site and currency=v_coin_type;
   COMMIT;
   OPEN C_FEE_TYPE;
   LOOP
   FETCH C_FEE_TYPE INTO ls_fee_type,ls_fee_desc,ls_report_sort;
   EXIT WHEN C_FEE_TYPE%NOTFOUND;
   item_flag :=True;
   report_type :=SUBSTR(ls_report_sort,1,1);
   item_in :=SUBSTR(ls_report_sort,2,2);
   If report_type != report_flag Then
      if del_row_flag='Y' and report_flag != '0' then
         ls_err_msg  :='DELETE FROM bp_daily_report1 WHERE flag=report_flag AND tran_site=v_site fail';
         DELETE FROM bp_daily_report3 WHERE flag=report_flag AND tran_site=v_site and currency=v_coin_type;
         DELETE FROM bp_daily_report2 WHERE flag=report_flag AND tran_site=v_site and currency=v_coin_type;
         DELETE FROM bp_daily_report1 WHERE flag=report_flag AND tran_site=v_site and currency=v_coin_type;
      end if;
      ls_err_msg  :='Select descript Into ls_report_desc From data_dict fail';
      Select descript Into ls_report_desc From data_dict
      Where type='REPORT_TYPE' and code=report_type;
      if report_type='6' then
         ls_err_msg  :='INSERT INTO bp_report_3 fail'||ld_row_id||report_type||v_site;
         INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site,memo)
            VALUES(ld_row_id,ls_report_desc,report_type,item_in,v_coin_type,v_site,'     其中');
      else
         ls_err_msg  :='INSERT INTO bp_report_3 fail'||ld_row_id||report_type||v_site;
         INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
            VALUES(ld_row_id,ls_report_desc,report_type,item_in,v_coin_type,v_site);
      end if;
      report_flag :=report_type;
      del_row_flag :='Y';
      item_flag_no :=item_flag_no + 1;
      ld_row_id :=ld_row_id + 1;
      item_no :=1;
   End if; 

   IF ls_fee_type='11' THEN
      OPEN C_BP_FEE1;
      LOOP
      FETCH C_BP_FEE1 INTO qty,ls_model_code,ls_service_plan,amount,curr_price,ls_descript,ls_freq,report_sort;
      EXIT WHEN C_BP_FEE1%NOTFOUND;
      ls_err_msg  :='SELECT DESCRIPT INTO service_plan_desc from SERVICE_PLAN fail'||ls_service_plan||ls_descript;
      begin
         SELECT DESCRIPT INTO service_plan_desc from SERVICE_PLAN
         WHERE SERVICE_PLAN = ls_service_plan;
         ls_descript := service_plan_desc || ls_descript || '(' || ls_freq || ')';
        EXCEPTION WHEN OTHERS THEN
         ls_descript :=ls_descript;
      end;
      if item_flag then
         ls_err_msg  :='INSERT INTO bp_daily_report3 机费 fail';
 
        INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
         VALUES(ld_row_id,to_char(item_no)||'.机费',report_type,item_in,v_coin_type,v_site); 
        item_flag :=false;
        ld_row_id :=ld_row_id + 1; 
        item_no :=item_no + 1;     
      end if;
      ls_err_msg  :='INSERT INTO bp_daily_report3 model_code fail';
      INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
         VALUES(ld_row_id,ls_descript,report_type,item_in,v_coin_type,v_site) ; 
      ls_err_msg  :='Select col_id into ld_pay_disc fail';
      begin 
      Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
         and currency=v_coin_type and pay_disc=2.00;
      EXCEPTION WHEN NO_DATA_FOUND THEN
         ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
         INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
         VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
         ld_pay_disc :=ld_col_id;
      end;
      ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

      INSERT INTO bp_daily_report1(unit_fee,qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
       VALUES(curr_price,qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
      del_row_flag :='N';
      OPEN C_BP_FEE2;
      LOOP
      FETCH C_BP_FEE2 INTO qty,amount,pay_disc_dis;
      EXIT WHEN C_BP_FEE2%NOTFOUND;
      begin
        ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
        Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
          and currency=v_coin_type and pay_disc=pay_disc_dis;
      EXCEPTION WHEN OTHERS THEN  --NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
      end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
      END LOOP;  
      CLOSE C_BP_FEE2;
      ld_row_id :=ld_row_id + 1;
      END LOOP;
      CLOSE C_BP_FEE1;
   ELSIF ls_fee_type='12' THEN
      OPEN C2;
      LOOP
         FETCH C2 INTO ls_service_plan,pag_class,amount,sin_amount;
         EXIT WHEN C2%NOTFOUND;
         ls_err_msg :='select nvl(call_price,0) from com_price fail';
         begin
         Select NVL(call_price,0) Into call_sin_price From com_price
	 WHERE ( SERVICE_PLAN = ls_service_plan ) AND
			( PAGER_CLASS = pag_class ) AND
			( COM_PRICE.CURRENCY = v_coin_type );
	 SELECT DESCRIPT INTO ls_descript FROM SERVICE_PLAN WHERE SERVICE_PLAN = ls_service_plan;
         if pag_class = 'C'	then
            ls_descript := ls_descript || '中文机';
         else
 	    ls_descript := ls_descript || '数字机';
	 end if;
	 SELECT SUM( round(MONTHS_BETWEEN(END_DATE,START_DATE)) - FREE_UNIT_QTY )
           INTO mon_unit_qty
  	   FROM PAY_DET, PAY, PAGER_MODEL
   	 WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
		( PAGER_MODEL.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
		( PAY_DET.SERVICE_PLAN = ls_service_plan ) AND
		( PAGER_MODEL.PAGER_CLASS = pag_class )	AND
                ( FEE_TYPE = '12' ) AND ( CURRENCY = v_coin_type );
         call_fee_amount :=call_fee_amount + call_sin_price * mon_unit_qty;
         exception when NO_DATA_FOUND then
              i :=1;
         end;
         if item_flag then
           ls_err_msg  :='INSERT INTO bp_daily_report3 台费收入 fail';
           INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site,memo)
           VALUES(ld_row_id,to_char(item_no)||'.台费',report_type,item_in,v_coin_type,v_site,'落柯费单价|带入数'); 
           item_flag :=false;
           ld_row_id :=ld_row_id + 1;  
           item_no :=item_no + 1;    
        end if; 
	SELECT COUNT(SER_TRAN_ID) INTO qty
	FROM PAY_DET,PAY,PAGER_MODEL,SER_TRAN
	WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
				( ( SER_TRAN.PAY_TRAN_ID = PAY.PAY_TRAN_ID ) or
				  ( SER_TRAN.PAY_TRAN_ID2 = PAY.PAY_TRAN_ID ) ) and
	         ( PAY.TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( PAY.TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( PAY.TRAN_SITE = v_site ) AND  
	         ( FEE_TYPE = '12' ) AND
			( TRAN_TYPE = '22' ) AND
			( PAGER_MODEL.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
			( PAY_DET.SERVICE_PLAN = ls_service_plan) and
			( PAGER_MODEL.PAGER_CLASS = pag_class) AND ( CURRENCY = v_coin_type); 
        ls_err_msg  :='INSERT INTO bp_daily_report3 model_code fail';
        INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site,memo)
         VALUES(ld_row_id,ls_descript,report_type,item_in,v_coin_type,v_site,RPAD(to_char(call_sin_price),14)||to_char(qty)); 
        ls_err_msg  :='Select col_id into ld_pay_disc fail';
        begin 
         Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=2.00;
        EXCEPTION WHEN NO_DATA_FOUND THEN
         ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
         INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
         VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
         ld_pay_disc :=ld_col_id;
       end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

        INSERT INTO bp_daily_report1(unit_fee,qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
        VALUES(sin_amount,mon_unit_qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
        del_row_flag :='N';
        OPEN C21;
        LOOP
        FETCH C21 INTO qty,amount,pay_disc_dis;
        EXIT WHEN C21%NOTFOUND;
        begin
          ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
          Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=pay_disc_dis;
        EXCEPTION WHEN OTHERS THEN  --NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
      END LOOP;  
      CLOSE C21;
      ld_row_id :=ld_row_id + 1;       
      END LOOP;
      CLOSE C2; 
      ls_err_msg :='insert into bp_daily_report3 落柯费 fail;';
      INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site,memo)
      VALUES(ld_row_id,'落柯费',report_type,item_in,v_coin_type,v_site,'落柯费' ||'   '|| to_char(call_fee_amount)); 
      call_fee_amount :=0;
   ELSIF ls_fee_type='70' THEN   --租机台费
      OPEN C2A;
      LOOP
         FETCH C2A INTO ls_service_plan,pag_class,amount,sin_amount;
         EXIT WHEN C2A%NOTFOUND;
         ls_err_msg :='select nvl(call_price,0) from com_price fail';
         begin
         Select NVL(call_price,0) Into call_sin_price From com_price
	 WHERE ( SERVICE_PLAN = ls_service_plan ) AND
			( PAGER_CLASS = pag_class ) AND
			( COM_PRICE.CURRENCY = v_coin_type );
	 SELECT DESCRIPT INTO ls_descript FROM SERVICE_PLAN WHERE SERVICE_PLAN = ls_service_plan;
         if pag_class = 'C'	then
            ls_descript := ls_descript || '中文机';
         else
 	    ls_descript := ls_descript || '数字机';
	 end if;
	 SELECT SUM( round(MONTHS_BETWEEN(END_DATE,START_DATE)) - FREE_UNIT_QTY )
           INTO mon_unit_qty
  	   FROM PAY_DET, PAY, PAGER_MODEL
   	 WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
	         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
	         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	         ( TRAN_SITE = v_site ) AND  
		( PAGER_MODEL.MODEL_CODE = PAY_DET.MODEL_CODE ) AND
		( PAY_DET.SERVICE_PLAN = ls_service_plan ) AND
		( PAGER_MODEL.PAGER_CLASS = pag_class )	AND
                ( FEE_TYPE = '70' ) AND ( CURRENCY = v_coin_type );
         call_fee_amount :=call_fee_amount + call_sin_price * mon_unit_qty;
         exception when NO_DATA_FOUND then
              i :=1;
         end;
         if item_flag then
           ls_err_msg  :='INSERT INTO bp_daily_report3 台费收入 fail';
           INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site,memo)
           VALUES(ld_row_id,to_char(item_no)||'.台费',report_type,item_in,v_coin_type,v_site,'落柯费单价|带入数'); 
           item_flag :=false;
           ld_row_id :=ld_row_id + 1;  
           item_no :=item_no + 1;    
        end if; 
        begin 
         Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=2.00;
        EXCEPTION WHEN NO_DATA_FOUND THEN
         ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
         INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
         VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
         ld_pay_disc :=ld_col_id;
       end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

        INSERT INTO bp_daily_report1(unit_fee,qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
        VALUES(sin_amount,mon_unit_qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
        del_row_flag :='N';
        OPEN C21;
        LOOP
        FETCH C21 INTO qty,amount,pay_disc_dis;
        EXIT WHEN C21%NOTFOUND;
        begin
          ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
          Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=pay_disc_dis;
        EXCEPTION WHEN OTHERS THEN  --NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
      END LOOP;  
      CLOSE C21;
      ld_row_id :=ld_row_id + 1;       
      END LOOP;
      CLOSE C2A; 

   ELSIF ls_fee_type='35' THEN
      BEGIN
	SELECT COUNT(PAY_DET.PAY_TRAN_ID),SUM(AMOUNT)
	  INTO qty, amount
	  FROM PAY_DET,PAY
	WHERE ( PAY.PAY_TRAN_ID = PAY_DET.PAY_TRAN_ID ) and  
         ( TRAN_DATE >= to_date(v_b_date,'YYYY-MM-DD') ) AND  
         ( TRAN_DATE < to_date(v_e_date,'YYYY-MM-DD') + 1 ) AND  
	      ( TRAN_SITE = v_site ) AND  
     	      ( FEE_TYPE = ls_fee_type ) AND ( CURRENCY = v_coin_type );
        if item_flag then
          ls_err_msg  :='INSERT INTO bp_daily_report3 补 fail'; 
          INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
          VALUES(ld_row_id,to_char(item_no)||'.'||ls_fee_desc,report_type,item_in,v_coin_type,v_site); 
          item_flag :=false;
          ld_row_id :=ld_row_id + 1;
          item_no :=item_no + 1;      
        end if;
        ls_err_msg  :='INSERT INTO bp_daily_report3 model_code fail';
        INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
           VALUES(ld_row_id,ls_descript,report_type,item_in,v_coin_type,v_site) ; 
        ls_err_msg  :='Select col_id into ld_pay_disc fail';
        begin 
          Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=2.00;
          EXCEPTION WHEN NO_DATA_FOUND THEN
            ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
            INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
            VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
            ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
        VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
        del_row_flag :='N';   
        OPEN C3;
        LOOP
        FETCH C3 INTO qty,amount,pay_disc_dis;
        EXIT WHEN C3%NOTFOUND;
        begin
          ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
          Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=pay_disc_dis;
        EXCEPTION WHEN OTHERS THEN  --NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
      END LOOP;  
      CLOSE C3;
      ld_row_id :=ld_row_id + 1;     
     EXCEPTION WHEN NO_DATA_FOUND THEN
        i :=1;
     END;
   ELSIF ls_fee_type='56' THEN
     OPEN C4;
     LOOP
        FETCH C4 INTO qty,orig_amount,ls_model_code,amount;
        EXIT WHEN C4%NOTFOUND;
        Select descript Into ls_descript From model Where model_code=ls_model_code;
        if item_flag then
           ls_err_msg  :='INSERT INTO bp_daily_report3 换机收入 fail';
           INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
           VALUES(ld_row_id,to_char(item_no)||'.'||ls_fee_desc,report_type,item_in,v_coin_type,v_site); 
           item_flag :=false;
           ld_row_id :=ld_row_id + 1; 
           item_no :=item_no + 1;     
        end if; 
      ls_err_msg  :='INSERT INTO bp_daily_report3 model_code fail';
      INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
         VALUES(ld_row_id,ls_descript,report_type,item_in,v_coin_type,v_site) ; 
      ls_err_msg  :='Select col_id into ld_pay_disc fail';
      begin 
      Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
         and currency=v_coin_type and pay_disc=2.00;
      EXCEPTION WHEN NO_DATA_FOUND THEN
         ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
         INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
         VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
         ld_pay_disc :=ld_col_id;
      end;
      ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

      INSERT INTO bp_daily_report1(unit_fee,qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
       VALUES(orig_amount,qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
      del_row_flag :='N';  
      ln_orig_fee :=orig_amount;
      OPEN C41;
      LOOP
        FETCH C41 INTO qty,amount,pay_disc_dis;
        EXIT WHEN C41%NOTFOUND;
        begin
          ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
          Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=pay_disc_dis;
        EXCEPTION WHEN NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
         
      END LOOP;  
      CLOSE C41;
      ld_row_id :=ld_row_id + 1;          
     END LOOP;
     CLOSE C4;
   ELSE
     OPEN C5;
     LOOP
        FETCH C5 INTO qty,orig_amount,amount;
        EXIT WHEN C5%NOTFOUND;
        if item_flag then
           ls_err_msg  :='INSERT INTO bp_daily_report3 其他 fail';
           INSERT INTO bp_daily_report3(row_id,descript,flag,item_flag,currency,tran_site)
           VALUES(ld_row_id,to_char(item_no)||'.'||ls_fee_desc,report_type,item_in,v_coin_type,v_site); 
           item_flag :=false;
           ld_row_id :=ld_row_id + 1; 
           item_no :=item_no + 1;     
        end if; 
      ls_err_msg  :='INSERT INTO bp_daily_report3 model_code fail';
      INSERT INTO bp_daily_report3(row_id,flag,item_flag,currency,tran_site)
         VALUES(ld_row_id,report_type,item_in,v_coin_type,v_site) ; 
      ls_err_msg  :='Select col_id into ld_pay_disc fail';
      begin 
      Select col_id into ld_pay_disc from bp_daily_report2 where tran_site=v_site
         and currency=v_coin_type and pay_disc=2.00;
      EXCEPTION WHEN NO_DATA_FOUND THEN
         ls_err_msg  :='INSERT INTO bp_daily_report2 fail';  
         INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
         VALUES(ld_col_id,2.00,report_type,item_in,v_coin_type,v_site);  --2.00合计
         ld_pay_disc :=ld_col_id;
      end;
      ls_err_msg  :='INSERT INTO bp_daily_report1 fail';  

      INSERT INTO bp_daily_report1(unit_fee,qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
       VALUES(orig_amount,qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);
      del_row_flag :='N';  
      OPEN C51;
      LOOP
        FETCH C51 INTO qty,amount,pay_disc_dis;
        EXIT WHEN C51%NOTFOUND;
        begin
          ls_err_msg  :='Select col_id into ld_pay_disc From bp_daily_report2 fail';  
          Select col_id into ld_pay_disc From bp_daily_report2 where tran_site=v_site
            and currency=v_coin_type and pay_disc=pay_disc_dis;
        EXCEPTION WHEN OTHERS THEN  --NO_DATA_FOUND THEN
           ld_col_id :=ld_col_id + 1;
           ls_err_msg  :='INSERT INTO bp_daily_report2 2 fail';  
           INSERT INTO bp_daily_report2(col_id,pay_disc,flag,item_flag,currency,tran_site)
           VALUES(ld_col_id,pay_disc_dis,report_type,item_in,v_coin_type,v_site);            
           ld_pay_disc :=ld_col_id;
        end;
        ls_err_msg  :='INSERT INTO bp_daily_report1 1 fail';  
        INSERT INTO bp_daily_report1(qty,amount,col_id,row_id,flag,item_flag,currency,tran_site)
          VALUES(qty,amount,ld_pay_disc,ld_row_id,report_type,item_in,v_coin_type,v_site);  
      END LOOP;  
      CLOSE C51;
      ld_row_id :=ld_row_id + 1;          
     END LOOP;
     CLOSE C5;
   END IF;
   END LOOP; 
   CLOSE C_FEE_TYPE;
   v_err_code :=0;
   COMMIT;
   sp_gen_daily_report(v_site,v_coin_type,ls_err_code,ls_err_msg);
   if ls_err_code<>0 then
      v_err_code := -1001;
      v_err_desc :=ls_err_msg;
      Return;
   end if;  
  Begin
       ls_err_msg  :='delete from report_sales_temp where tran_site=v_site fail';
       DELETE FROM report_sales_temp where tran_site=v_site and currency=v_coin_type;
       ls_err_msg  :='delete from bp_daily_report1 where tran_site=v_site fail';
       DELETE FROM bp_daily_report1 where tran_site=v_site and currency=v_coin_type;
       ls_err_msg  :='delete from bp_daily_report3 where tran_site=v_site fail';
       DELETE FROM bp_daily_report3 where tran_site=v_site and currency=v_coin_type;
       COMMIT;

   EXCEPTION WHEN OTHERS THEN
         i :=1;                  --when no_data_found ,skip exception
   End;

EXCEPTION 
   WHEN OTHERS THEN
   ROLLBACK;
   ls_err_code :=SQLCODE;
   v_err_code :=ls_err_code;
   v_err_desc :=ls_err_msg||SQLERRM;
   Delete From report_sales_temp Where tran_site=v_site and currency=v_coin_type;
   commit;
  
END;
/
