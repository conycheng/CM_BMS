-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* 后台进程, 用于传呼机的预定恢复 */
-- CREATED  DATE: 95.12.12
-- MODIFIED DATE: 97.1.27
-- has taken one pager multi-station into consideration
CREATE OR REPLACE PROCEDURE reco_pager(reco_num OUT NUMBER)
IS
v_stn_id      VARCHAR2(4);
v_page_no     NUMBER;
v_ser_tran_id VARCHAR2(10);
v_stop_date   DATE;
v_reco_date   DATE;
v_g_status	  VARCHAR2(1);
v_g_stop_date DATE;
v_cust_id     VARCHAR2(12); 
v_resp	     NUMBER;
v_rtext       VARCHAR2(100);
v_reco_qty	  NUMBER;
v_bms_code    VARCHAR2(2);

-- define a cursor to fetch pager info which needs to reco service
CURSOR c_reco_pager IS 
   SELECT pd.stn_id,pd.page_no,pd.cust_id,c.stop_date,
			 c.reco_date,g.status,g.stop_date
		FROM pag_ser_det pd,cust_stop c, gen_ser g
           where g.cust_id = pd.cust_id and
					  pd.stn_id = c.stn_id and
					  pd.page_no = c.page_no and
					  c.stop_type = 'F' AND
                 c.flag = 'Y' AND
					  pd.status = 'S' AND
                 c.reco_date <= trunc(sysdate);

BEGIN
   v_reco_qty := 0;
   SELECT parm_val INTO v_bms_code FROM sys_parm WHERE parm_name = 'BMS_CODE';

   OPEN c_reco_pager;
   LOOP
      FETCH c_reco_pager INTO v_stn_id,v_page_no,v_cust_id,
				v_stop_date,v_reco_date,v_g_status,v_g_stop_date;
      EXIT WHEN c_reco_pager%NOTFOUND;
-- call procedure sp_post_modify to recover pager
		BEGIN
	      sp_post_modify(v_stn_id,v_page_no,'S','A','WAIT',v_resp,v_rtext);
         -- v_resp = 0, success, else error occurs

		   IF v_resp = 10 OR v_resp = 43 OR v_resp = 30 then
			-- process 10 and 43 error code 
				IF v_resp = 30 OR v_resp = 43 THEN
		           sp_post_modify(v_stn_id,v_page_no,'R','','WAIT',
      			                  v_resp,v_rtext);
				ELSIF v_resp = 10 THEN
		           sp_post_write(v_stn_id,v_page_no,'WAIT',v_resp,v_rtext);
				END IF;
   			/* open 机 */
            sp_post_modify(v_stn_id,v_page_no,'S','A','WAIT',
                        v_resp,v_rtext);
			END IF;

   	   IF v_resp = 0 THEN
      	  DELETE cust_stop
         	    WHERE stn_id = v_stn_id AND
                      page_no = v_page_no;
           UPDATE pag_ser_det
                SET status = 'A' 
                     WHERE stn_id = v_stn_id AND
                           page_no = v_page_no;

			  IF v_g_status = 'S' THEN
			  -- all stn has been stoped, consider to lengthen service
		           UPDATE gen_ser
  			           SET stop_date = '',status = 'A',
								due_date = ADD_MONTHS(due_date, 
								FLOOR(MONTHS_BETWEEN(trunc(v_reco_date),trunc(v_g_stop_date))))
      	   	      		 WHERE cust_id = v_cust_id;
				END IF;

			  /* 在ser_tran表中加入恢复记录 */
			  SELECT ser_tran_id_seq.nextval INTO v_ser_tran_id FROM dual;
			  INSERT INTO ser_tran VALUES (
				 v_bms_code||v_ser_tran_id,v_cust_id,'P','10',sysdate,
				 v_stn_id||to_char(v_page_no)||' 恢复传呼服务!',
				  'BMS','1RD','Y','','','');	
			  commit;
			  
           v_reco_qty := v_reco_qty + 1;
	     ELSE  -- 记录到结果表中
			  insert into chk_result values (
						sysdate,v_cust_id,v_stn_id,v_page_no,v_resp,v_rtext,'reco_pag');
			  commit;
      END IF;

			EXCEPTION
				WHEN NO_DATA_FOUND THEN
				  ROLLBACK;
				  insert into chk_result values (
						sysdate,v_cust_id,v_stn_id,v_page_no,'','NO_DATA_FOUND','reco_pag');
		   	WHEN OTHERS THEN
				  ROLLBACK;
				  insert into chk_result values (
						sysdate,v_cust_id,v_stn_id,v_page_no,'','OTHERS','reco_pag');
				  commit;
   END;
   END LOOP;
   CLOSE c_reco_pager;
   reco_num := v_reco_qty;
END;
/