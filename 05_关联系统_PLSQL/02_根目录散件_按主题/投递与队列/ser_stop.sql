-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**************************************************
 后台进程, 欠费停机
 History:
 95.12.29 Created by Jonson
          add process respcode = 10 or respcode = 43
          增加对ext_day和股票台的处理
 98.02.24 add processing ext_day
 98.09.09 深圳资料室清理免费用户，需对其实施催费但不停机，增加cust_type-'I3'
 98.12.01 取消对post不同返回code的处理，避免pag_ser_det.status
          与gen_ser.status不一致.
 98.12.02 add process respcode = 28, then rewrite to stratus
 99.01.26 log stop cust into back_proc_log.
          skip stop when on holidays defined in holiday table
 99.03.23 add a record in ser_tran_value(ext_day=?)
 99.06.16 add trunc(due_date) and trunc(sysdate)
 99.09.03 modify trunc(due_date)<trunc(sysdate) -1(kevin)
**************************************************/ 
CREATE OR REPLACE PROCEDURE service_stop_5530 (
                stop_num OUT NUMBER )IS

 v_cust_id  VARCHAR2(12);
 v_cust_type VARCHAR2(2);
 v_due_date DATE;
 v_due_date_actual DATE;
 v_ext_day  NUMBER(3);
 v_alarm_times INTEGER(2);
 v_alarm_plan VARCHAR2(1);
 v_stn_id  VARCHAR2(4);
 v_page_no NUMBER;
 v_resp    NUMBER;
 v_rtext   VARCHAR2(100);
 v_ser_tran_id VARCHAR2(10);
 v_stop_qty NUMBER;
 v_bms_code VARCHAR2(2);
 v_day_count NUMBER;

 CURSOR c_check IS
    SELECT cust_id, cust_type, due_date, ext_day,alarm_times,alarm_plan
	    FROM stop_expire_5530;

/*declare cursor get stations */
 CURSOR c_call IS
     SELECT stn_id, page_no FROM pag_ser_det
        WHERE cust_id = v_cust_id;

BEGIN
 /*读取holiday不停机催费日期*/
 SELECT COUNT(*) INTO v_day_count
   FROM holiday
    WHERE TO_CHAR(holiday,'yyyy.mm.dd') = TO_CHAR(sysdate,'yyyy.mm.dd');
 if v_day_count = 0 then
   v_stop_qty := 0;
/* 将所有该欠费停机客户资料放入stop_expire_5530 表中 */

   DELETE from stop_expire_5530;
	INSERT INTO stop_expire_5530
     SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
				NVL(p.alarm_times,0),c.alarm_plan
      FROM gen_ser g, pag_ser p, cust_type c
       WHERE g.cust_id = p.cust_id AND
             substr(g.cust_id,1,5)<>'SZ1LT' AND  
             g.cust_type = c.cust_type AND
             g.cust_type not in ('I','I1','I3','S') AND
	    -- p.service_plan <> 'A16' AND
             g.ser_type = 'P' AND
             g.status = 'A' AND
             trunc(g.due_date) < trunc(sysdate) ;
  commit;

  INSERT INTO stop_expire_5530 
     SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
                                NVL(p.alarm_times,0),c.alarm_plan
     FROM gen_ser g, pag_ser p, cust_type c
     WHERE g.cust_id = p.cust_id AND
           substr(g.cust_id,1,5)='SZ1LT' AND  
           g.cust_type = c.cust_type AND
           g.cust_type not in ('I','I1','I3','S') AND
           -- p.service_plan <> 'A16' AND
           g.ser_type = 'P' AND
           g.status = 'A' AND
           trunc(g.due_date) < trunc(sysdate) AND
           rownum<=1500;
  commit;

  SELECT parm_val INTO v_bms_code FROM sys_parm WHERE parm_name = 'BMS_CODE';

  OPEN c_check;
LOOP
  v_stn_id := '';
  v_page_no := 0;
  FETCH c_check INTO v_cust_id,v_cust_type,v_due_date,
                            v_ext_day,v_alarm_times,v_alarm_plan;
  EXIT WHEN c_check%NOTFOUND;

 /*get pager class by cust_id */

  BEGIN
/*读取客户的最新台费有效期 */
  SELECT due_date INTO v_due_date_actual FROM gen_ser
		WHERE cust_id = v_cust_id;
	
  IF (v_due_date_actual = v_due_date) AND
	(trunc(v_due_date + v_ext_day ) < TRUNC(sysdate)) then
		   /* 停该客户的所有台 */
	
         OPEN c_call;
         LOOP
           FETCH c_call INTO v_stn_id,v_page_no;
           EXIT WHEN c_call%NOTFOUND;

	   /* 停机 */
           sp_post_modify(v_stn_id,v_page_no,'S','L','WAIT',
                        v_resp,v_rtext);

           IF v_resp = 10 OR v_resp = 30 OR v_resp = 43 OR v_resp=28 then
              IF v_resp = 43 or v_resp = 30 THEN
                   sp_post_modify(v_stn_id,v_page_no,'R','','WAIT',
                                  v_resp,v_rtext);
              ELSE
                   sp_post_write_silent(v_stn_id,v_page_no,'WAIT',v_resp,v_rtext);
              END IF;
                        /* 停机 */
              sp_post_modify(v_stn_id,v_page_no,'S','L','WAIT',
                        v_resp,v_rtext);
           END IF;

	   IF v_resp <> 0 THEN 
        	EXIT;  /* 一机多台用户处理 */
           ELSE  -- added by Jonson in 99.01.26 to log
		INSERT INTO back_proc_log VALUES (
		  sysdate,v_stn_id,v_page_no,'service_stop');
	   END IF;
         END LOOP;
         CLOSE c_call;

	 IF v_resp = 0  THEN						
	/* STRATUS 停机成功, 在BMS中停机 */
                UPDATE pag_ser_det
                   SET status = 'L' /* set status to later pay stop */
                          WHERE cust_id = v_cust_id;
   	   	UPDATE gen_ser
   	      	   SET status = 'S', stop_date = sysdate
      	      		  WHERE cust_id = v_cust_id;

	        DELETE FROM stop_expire_5530
   	         	  WHERE cust_id = v_cust_id;

		/* 在ser_tran表中加入客户欠费停机记录 */
	        SELECT ser_tran_id_seq.nextval INTO v_ser_tran_id FROM dual;
	        INSERT INTO ser_tran VALUES (
	             v_bms_code||v_ser_tran_id,v_cust_id,'P','80',
                         sysdate,'客户欠费停机!',
			 'BMS','1RD','Y','','','');
		/*在ser_tran_value表中加入记录延期天数*/	
	        INSERT INTO ser_tran_value VALUES (
	             v_bms_code||v_ser_tran_id,'GEN_SER','EXT_DAY',v_ext_day,
			NULL,NULL);	
	        COMMIT;
		v_stop_qty := v_stop_qty + 1;
         ELSE
	   	ROLLBACK;
	        INSERT INTO chk_result VALUES (
   	      	 sysdate,v_cust_id,v_stn_id,v_page_no,v_resp,v_rtext,'ser_stop');
		COMMIT;
         END IF;
   ELSE
	/*客户已缴费,删除客户催call资料*/
         DELETE FROM stop_expire_5530
		WHERE cust_id = v_cust_id;
	 COMMIT;
   END IF;
/* after exception arised, continue */
   EXCEPTION
	WHEN NO_DATA_FOUND THEN
             ROLLBACK;
	     INSERT INTO chk_result VALUES (
               sysdate,v_cust_id,v_stn_id,v_page_no,'','NO_DATA_FOUND','ser_stop');
	     COMMIT;
	WHEN OTHERS THEN
	     ROLLBACK;
	     INSERT INTO chk_result VALUES (
                sysdate,v_cust_id,v_stn_id,v_page_no,'','OTHERS','ser_stop');
             COMMIT;
    END;
 END LOOP;
 CLOSE c_check;
 stop_num := v_stop_qty;
else
 stop_num := 0;
  rollback;
  return;
end if;
END;
/
