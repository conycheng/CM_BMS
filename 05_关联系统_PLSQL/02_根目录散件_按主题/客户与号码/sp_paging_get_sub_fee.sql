-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_paging_get_sub_fee (                                               
	as_custid	IN	VARCHAR2,                                                         
	as_currency	IN	VARCHAR2,                                                       
	ai_subno	IN	NUMBER,                                                            
	ai_subprice	OUT	NUMBER,		--台费单价                                            
	ai_disc		OUT	NUMBER,		--台费折扣                                               
	ai_freemonth	OUT	NUMBER,		--送台费月数                                         
	ai_subfee	OUT	NUMBER,		--应交费总数                                            
	ai_licfee	OUT	NUMBER,		--年牌费总数                                            
	ai_balancefee	OUT	NUMBER,		--补台费差额                                        
	ai_oldbalance	OUT	NUMBER,		--客户旧余额                                        
	as_startdate	OUT	VARCHAR2,	--计算开始日期                                      
	as_status	OUT	VARCHAR2,	--客户状态                                             
	as_serviceplan	OUT	VARCHAR2,	--客户服务计划                                    
	ai_respcode	OUT	NUMBER                                                         
) IS                                                                            
ls_temp		VARCHAR2(40);                                                          
ls_serviceplan	VARCHAR2(20);                                                    
ls_pagclass	VARCHAR2(1);                                                        
ls_status	VARCHAR2(1);                                                          
ls_sub_redisc	VARCHAR2(1);                                                      
ls_type_redisc	VARCHAR2(1);                                                     
ls_fill_subfee	VARCHAR2(1);                                                     
ls_debug	VARCHAR2(100);                                                         
ln_sub_disc	NUMBER;                                                             
ln_type_disc	NUMBER;                                                            
ln_disc		NUMBER;                                                                
ln_temp		NUMBER;                                                                
ln_balancefee	NUMBER;                                                           
ln_oldbalance	NUMBER;                                                           
ln_subprice	NUMBER;                                                             
ln_licfee	NUMBER;                                                               
ln_late_sub	NUMBER;                                                             
ln_late_months	NUMBER;                                                          
ln_sub_other	NUMBER;                                                            
ln_sys_freemonths	NUMBER;                                                       
	CURSOR c_status IS                                                             
		SELECT STATUS FROM PAG_SER_DET WHERE CUST_ID = as_custid;                     
	CURSOR c_sub_disc IS                                                           
		SELECT DISC, RE_DISC FROM SUB_DISC                                            
		WHERE SERVICE_PLAN = service_plan AND MIN_MON =                               
		( SELECT MAX(MIN_MON) FROM SUB_DISC WHERE MIN_MON <= ai_subno AND             
				SERVICE_PLAN = ls_serviceplan );                                            
BEGIN                                                                           
/* 取是否补台费差额; */                                                         
	ls_debug := 'Select fill_sub_balance error!!!';                                
	SELECT PARM_VAL into ls_fill_subfee FROM SYS_PARM                              
	 WHERE PARM_SEG = 'SYSTEM' AND PARM_NAME = 'FILL_SUB_BALANCE' ;                
/* 取台费,年牌费单价和台费折扣; */                                              
	ls_debug := 'Select service_plan error!!!';                                    
	SELECT SERVICE_PLAN into ls_serviceplan FROM PAG_SER WHERE CUST_ID = as_custid;
                                                                                
                                                                                
	ls_debug := 'Select pager_class error!!!';                                     
	SELECT PAGER_CLASS into ls_pagclass                                            
	  FROM PAG_SER S, PAGER P, PAGER_MODEL M                                       
	 WHERE S.SERIAL_NO = P.SERIAL_NO AND M.MODEL_CODE = P.MODEL_CODE AND CUST_ID = 
as_custid;                                                                      
                                                                                
	ls_debug := 'Select com_price error!!!';                                       
	SELECT NVL(CURR_SUB_PRICE,0), NVL(CURR_LIC_PRICE,0) into ln_subprice, ln_licfee
         FROM COM_PRICE                                                               
	 WHERE SERVICE_PLAN = ls_serviceplan AND                                       
		PAGER_CLASS = ls_pagclass AND                                                 
		CURRENCY = as_currency;                                                       
	ls_debug := 'Select csut_type error!!!';                                       
	SELECT SUB_DISC,RE_DISC into ln_type_disc,ls_type_redisc                       
	  FROM GEN_SER G,CUST_TYPE C                                                   
	 WHERE G.CUST_TYPE = C.CUST_TYPE AND                                           
		CUST_ID = as_custid;                                                          
	ln_sub_disc := 1;                                                              
	ls_sub_redisc := '';                                                           
	ls_debug := 'Open c_sub_disc error!!!';                                        
	OPEN c_sub_disc;                                                               
	ls_debug := 'Fetch c_sub_disc error!!!';                                       
	FETCH c_sub_disc into ln_sub_disc, ls_sub_redisc;                              
	ls_debug := 'Close c_sub_disc error!!!';                                       
	CLOSE c_sub_disc;                                                              
/* 是否补台费差额; */                                                           
	ls_debug := 'Open c_status error!!!';                                          
	OPEN c_status;                                                                 
	ls_debug := 'Fetch c_status error!!!';                                         
	FETCH c_status INTO ls_status;                                                 
	ls_debug := 'Close c_status error!!!';                                         
	CLOSE c_status;                                                                
	IF ls_status = 'L'	then                                                        
		IF ls_fill_subfee = '0'	THEN                                                  
			ls_debug := 'Select months_between(sysdate,due_date) error!!!';              
			SELECT MONTHS_BETWEEN(SYSDATE,DUE_DATE) into ln_late_sub                     
			  FROM GEN_SER WHERE CUST_ID = as_custid;                                    
			SELECT CEIL(ln_late_sub) into ln_late_months FROM DUAL;                      
			ls_debug := 'Select months_between(add(due_date),sysdate) error!!!';         
			SELECT MONTHS_BETWEEN(ADD_MONTHS(DUE_DATE,ln_late_months),SYSDATE) into ln_sub_other                                                                         
                          FROM GEN_SER WHERE CUST_ID = as_custid;                                    
			ln_sub_other := ln_sub_other + 0.5;                                          
		ELSE                                                                          
			ln_late_months := 0;                                                         
			ln_sub_other := 0;                                                           
		END IF;                                                                       
	ELSE                                                                           
		ln_late_months := 0;                                                          
		ln_sub_other := 0;                                                            
	END IF;                                                                        
/*补台费差额及应交金额（扣除BALANCE后）;*/                                        
	IF as_currency = 'R'	THEN                                                      
		ls_debug := 'Select rmb_balance error!!!';                                    
		SELECT NVL(RMB_BALANCE,0) INTO ln_oldbalance                                  
		  FROM PAG_SER WHERE CUST_ID = as_custid;                                     
	ELSE                                                                           
		ln_oldbalance := 0;                                                           
	END IF;                                                                        
	ln_balancefee := ROUND(ln_subprice*ln_sub_other);                              
	ls_debug := 'Select ad_startdate error!!!';                                    
	IF  ls_fill_subfee = '0'	THEN                                                  
		SELECT TO_CHAR(ADD_MONTHS(DUE_DATE, ln_late_months),'YYYY.MM.DD')             
		  into as_startdate                                                           
		  FROM GEN_SER WHERE CUST_ID = as_custid;                                     
	ELSE                                                                           
		IF ls_status = 'L'	then                                                       
			SELECT TO_CHAR(DUE_DATE + (TRUNC(SYSDATE) - TRUNC(STOP_DATE)),'YYYY.MM.DD')  
			  into as_startdate                                                          
			  FROM GEN_SER WHERE CUST_ID = as_custid;                                    
		ELSE                                                                          
			SELECT TO_CHAR(DUE_DATE, 'YYYY.MM.DD')                                       
			  into as_startdate                                                          
			  FROM GEN_SER WHERE CUST_ID = as_custid;                                    
		END IF;                                                                       
	END IF;                                                                        
/*Lic_Fee;*/                                                                    
	IF ln_licfee > 0	then                                                          
		ls_debug := 'Select lic_date error!!!';                                       
		SELECT MONTHS_BETWEEN(ADD_MONTHS(DUE_DATE, ln_late_months + ai_subno),LIC_DATE
)                                                                               
                                                                                
		  into ln_temp                                                                
		  FROM GEN_SER,PAG_SER                                                        
		 WHERE PAG_SER.CUST_ID = as_custid AND PAG_SER.CUST_ID=GEN_SER.CUST_ID;       
		IF ln_temp > 0	THEN                                                           
			ai_licfee := ln_licfee;                                                      

		ELSE                                                                          
			ln_licfee := 0;                                                              
			ai_licfee :=0;                                                               
		END IF;                                                                       
	ELSE                                                                           
		ai_licfee := 0;                                                               
	END IF;                                                                        
/*Free Months and Disc*/                                                        
	ai_freemonth := 0;                                                             
	ln_disc := 1;                                                                  
	ls_debug := 'Select sys_parm error!!!';                                        

	SELECT PARM_VAL into ln_sys_freemonths FROM SYS_PARM                           
 	WHERE PARM_NAME = 'FREE_MONTHS' AND PARM_SEG = 'SYSTEM';                      
	SELECT FLOOR(ai_subno/ln_sys_freemonths) into ln_sys_freemonths FROM DUAL;     
	ls_debug := 'Cal disc error!!!';                                               
	IF ls_sub_redisc = '' OR ls_sub_redisc IS NULL	THEN                            
		ls_debug := 'Cal disc1 error!!!';                                             
		ln_disc := ln_type_disc;                                                      
		IF ls_type_redisc = 'Y'	THEN                                                  
			ai_freemonth := ln_sys_freemonths;                                           
		END IF;                                                                       
	ELSIF ls_sub_redisc = 'N'	THEN                                                 

	ls_debug := 'Cal disc2 error!!!';                                             
		IF ln_sub_disc < 1	THEN                                                       
			IF ln_sub_disc < ln_type_disc	THEN                                           
				ln_disc := ln_sub_disc;                                                     
			ELSE                                                                         
				ln_disc := ln_type_disc;                                                    
			END IF;                                                                      
		ELSIF ln_sub_disc > 1	THEN                                                    
			SELECT FLOOR(ai_subno/ln_sub_disc) into ai_freemonth FROM DUAL;              
		END IF;                                                                       
	ELSE                                                                           

	ls_debug := 'Cal disc3 error!!!';                                             
		IF ls_type_redisc = 'Y'	THEN                                                  
			ai_freemonth := ln_sys_freemonths;                                           
		END IF;                                                                       
		IF ln_sub_disc < 1	THEN                                                       
			ln_disc := ln_sub_disc * ln_type_disc;                                       
		ELSIF ln_sub_disc > 1	THEN                                                    
			SELECT FLOOR(ai_subno/ln_sub_disc) into ln_temp FROM DUAL;                   
			ai_freemonth := ln_sys_freemonths + ln_temp;                                 
		END IF;                                                                       
	END IF;                                                                        

/* sum_amount */                                                                
	ls_debug := 'Cal all1 error!!!';                                               
	ai_subprice := ln_subprice;                                                    
	ls_debug := 'Cal all2 error!!!';                                               
	ai_disc := ln_disc;                                                            
	ls_debug := 'Cal all3 error!!!';                                               
	ai_balancefee := ln_balancefee;                                                
	ls_debug := 'Cal all4 error!!!';                                               
	ai_oldbalance := ln_oldbalance;                                                
	ls_debug := 'Cal all5 error!!!';                                               
	ai_subfee := ROUND(ln_subprice * ln_disc * ai_subno + ln_balancefee + ln_licfee - ln_oldbalance, 1);                                                           
        ls_debug := 'Cal all6 error!!!';                                               
	as_status := ls_status;                                                        
	ls_debug := 'Cal all7 error!!!';                                               
	as_serviceplan := ls_serviceplan;                                              
	ai_respcode := 0;                                                              
EXCEPTION                                                                       
   WHEN OTHERS THEN                                                             
	INSERT INTO DEBUG VALUES ( sysdate, ls_debug );                                
	COMMIT;
END;
/
show error