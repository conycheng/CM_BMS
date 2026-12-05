-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
-- 后台进程,催D台(股票台)台费, 不停机
-- CREATED DATE: 97.3.21
-- MODIFIED DATE: 97.8.18
-- 增加对alarm_times = 99 的处理
CREATE OR REPLACE PROCEDURE send_fina_call (
                send_num OUT NUMBER )IS

 v_cust_id  VARCHAR2(12);
 v_cust_type VARCHAR2(2);
 v_due_date DATE;
 v_due_date_actual DATE;
 v_ext_day  NUMBER(3);
 v_alarm_times INTEGER(2);
 v_alarm_plan VARCHAR2(1);
 v_pager_class VARCHAR2(1);
 v_day  NUMBER(3);
 v_c_word VARCHAR2(40);
 v_d_word VARCHAR2(20);
 v_word VARCHAR2(40);
 v_stn_id  VARCHAR2(4);
 v_page_no NUMBER;
 v_resp    NUMBER;
 v_rtext   VARCHAR2(100);
 v_send_qty NUMBER;
 v_freq1		VARCHAR2(5);
 v_capcode1 VARCHAR2(8);
 v_capcode3 VARCHAR2(8);

/*定义cursor 读取欠费客户资料 */
 CURSOR c_check IS
     SELECT cust_id, cust_type, due_date, ext_day,alarm_times,alarm_plan
				FROM chk_fina_service;

BEGIN

/*将欠费客户资料存入chk_fina_service表中, 避免发生snapshot too oid */
   DELETE from chk_fina_service;
	INSERT INTO chk_fina_service 
     SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
				NVL(p.alarm_times,0),c.alarm_plan
      FROM gen_ser g, pag_ser p, pag_ser_det pd, cust_type c
       WHERE g.cust_id = p.cust_id AND
				 p.cust_id = pd.cust_id AND
             g.cust_type = c.cust_type AND					
				 pd.stn_id = 'D' AND /*股票台客户 */
				 c.alarm_plan <> 'N' AND  --  'N', internal custs
             g.ser_type = 'P' AND
--           g.status = 'A' AND
             g.due_date < trunc(sysdate);
	COMMIT;

   v_send_qty := 0;

  OPEN c_check;
LOOP
  FETCH c_check INTO v_cust_id,v_cust_type,v_due_date,
                            v_ext_day,v_alarm_times,v_alarm_plan;
  EXIT WHEN c_check%NOTFOUND;

  BEGIN
	  /*读取客户的最新台费有效期 */
	  SELECT due_date INTO v_due_date_actual FROM gen_ser
			WHERE cust_id = v_cust_id;
	
	  IF (v_due_date_actual = v_due_date) AND
			(v_due_date + v_ext_day < TRUNC(sysdate)) then
	  /* 台费有效期未更改, 需催费, 考虑 ext_day*/
	       SELECT freq1, capcode1 INTO v_freq1, v_capcode1
				 FROM pager
					WHERE serial_no = (SELECT serial_no FROM pag_ser
         	        		WHERE cust_id = v_cust_id);

 			 /*根据第一地址码得出第三地址码*/

			IF TO_NUMBER(v_capcode1) >= 360000 THEN
					v_capcode3 := '0370064';
			ELSIF TO_NUMBER(v_capcode1) >= 350000 THEN
					v_capcode3 := '0370056';
			ELSIF TO_NUMBER(v_capcode1) >= 340000 THEN
					v_capcode3 := '0370048';
			ELSIF TO_NUMBER(v_capcode1) >= 330000 THEN
					v_capcode3 := '0370040';
			ELSIF TO_NUMBER(v_capcode1) >= 320000 THEN
					v_capcode3 := '0370032';
			ELSIF TO_NUMBER(v_capcode1) >= 310000 THEN
					v_capcode3 := '0370024';
			ELSE
					v_capcode3 := '0370016';
			END IF;
					
          /* CALL PROCEDURE TO SEND CALL */
	          sp_post_page_capcode(v_freq1,v_capcode3,
					'1'||substr(v_capcode1,4),'D','BMS',v_resp,v_rtext);
			 /*After paging, sleep 1s to evenly distribute paging */
			 DBMS_LOCK.SLEEP(1);

			 IF v_alarm_times = 99 THEN 
					v_alarm_times :=0;
			 END IF;
					
          UPDATE pag_ser
               SET alarm_times = v_alarm_times + 1
                     WHERE cust_id = v_cust_id;
				
 			/*催出后删除客户资料*/	
          DELETE FROM chk_fina_service
					WHERE cust_id = v_cust_id;

			 COMMIT;
			 /* 记录已催出的个数 */
			 v_send_qty := v_send_qty + 1;
	  ELSE
			/*客户已缴费,删除客户催call资料*/
             DELETE FROM chk_fina_service
						WHERE cust_id = v_cust_id;
				COMMIT;
     END IF;
			/* after exception arised, continue */
	  EXCEPTION
			WHEN NO_DATA_FOUND THEN
					ROLLBACK;
		         INSERT INTO chk_result VALUES (
	            	sysdate,v_cust_id,v_stn_id,v_page_no,NVL(v_alarm_times,0),'NO_DATA_FOUND','call_fina');
					COMMIT;
		  	WHEN OTHERS THEN
					ROLLBACK;
		         INSERT INTO chk_result VALUES (
	            	sysdate,v_cust_id,v_stn_id,v_page_no,NVL(v_alarm_times,0),'OTHERS','call_fina');
					COMMIT;
  END;
END LOOP;
CLOSE c_check;

/* 催费后TRUNCATE chk_fina_service */
-- TRUNCATE TABLE chk_fina_service;
 
  send_num := v_send_qty;
END;
