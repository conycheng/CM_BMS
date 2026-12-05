-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************
Function: 后台进程,催台费, 不停机
          -- 所有客户欠费催交
CREATED DATE: 953H7H29 By Jonson
History:
-- 增加欠费12天客户的数字机留台
-- 增加对ext_day和股票台的处理
-- 增加10H21Hm_times = 99 的处理
-- Modified by Joan Bao at 1998.5.29 about stock pager
1998.09.18 增加对'I3'(内部员工只催费不停机)类型的客户的处理，每周二催费一次 by Joan                                                H
1999.01.26 skip stop when on holidays defined in holiday table
1999.02.12 mask stn_id='D' cust in cursor c_call
1999.03.18 提前十天催费
1999.07.01 到期前10,7,5,3,2,1天开始每天催1次 add by kevin
1999.09.03 所有台催费都用此程序，提前催费
1999.09.08 kevin19Hdify if page_class='D' then call 留台
1999.10.29 每月20~30不催到期前5，7天的客户 by Windy
******************************************/
CREATE OR REPLACE PROCEDURE send_all_call (
                send_num OUT NUMBER )IS

v_cust_id  VARCHAR2(12);
 v_cust_type VARCHAR2(2);
 s_due_date  VARCHAR2(10);
 v_due_date DATE;
 v_due_date_actual DATE;
 v_ext_day  NUMBER(3);
 v_alarm_times INTEGER(2);
 v_alarm_plan VARCHAR2(1);
 v_pager_class VARCHAR2(1);
 v_day  NUMBER(3);
 v_c_word VARCHAR2(80);
 v_d_word VARCHAR2(40);
 v_word VARCHAR2(80);
 v_stn_id  VARCHAR2(4);
 v_page_no NUMBER;
 v_resp    NUMBER;
 v_rtext   VARCHAR2(100);
 v_send_qty NUMBER;
-- added by joan at 1998.9.18
 v_day_number VARCHAR2(1);
 v_day_count NUMBER;
 v_stn_count NUMBER(3);
 ls_stn_id   varchar2(4);
 v_sys_day   varchar2(2);
--windy+ 2000/01/06
 v_get_no    number(7);
 
/*定义cursor 读取欠费客户资料 */
 CURSOR c_check IS
   SELECT cust_id, cust_type, due_date, ext_day,alarm_times,alarm_plan
   FROM chk_expire_service;
/*declare cursor get stations */
-- Jonson 99.2.12+
 CURSOR c_call IS
   SELECT stn_id, page_no FROM pag_ser_det
   WHERE cust_id = v_cust_id and stn_id <> 'D';
BEGIN
 /*读取holiday不停机日期*/
 SELECT COUNT(*) INTO v_day_count
   FROM holiday
    WHERE TO_CHAR(holiday,'yyyy.mm.dd') = TO_CHAR(sysdate,'yyyy.mm.dd');
 if v_day_count = 0 then
/*将欠费客户资料存入chk_expitre_service表中, 避免发生snapshot too oid */
   DELETE from chk_expire_service;
-- modified by Joan at 1998.9.18 for cust_type is 'I3'
   SELECT to_char(sysdate, 'D') INTO v_day_number FROM dual;
   IF v_day_number = '3' THEN
    -- If today is Tuesday, send call to cust of I3
	INSERT INTO chk_expire_service
           SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
		NVL(p.alarm_times,0),c.alarm_plan
        FROM gen_ser g, pag_ser p,  cust_type c
            WHERE g.cust_id = p.cust_id AND
                  g.cust_type = c.cust_type AND
                  p.service_plan <> 'A14' AND  -- Joan 1998.5.29
	          c.alarm_plan <> 'N' AND  --  'N', internal custs
                  g.ser_type = 'P' AND
                  g.status = 'A' AND
                   trunc(g.due_date)-trunc(sysdate) in (0,1,2,5,7,10);
	COMMIT;
   ELSE
     SELECT to_char(sysdate,'DD') INTO v_sys_day FROM dual;
     If v_sys_day>='20' and v_sys_day<='30' Then
	INSERT INTO chk_expire_service
          SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
	      NVL(p.alarm_times,0),c.alarm_plan
          FROM gen_ser g, pag_ser p, cust_type c
          WHERE g.cust_id = p.cust_id AND
             g.cust_type = c.cust_type AND
             g.cust_type not in ('I','I1','I3','S') AND
             g.ser_type = 'P' AND
             g.status = 'A' AND
             trunc(g.due_date)-trunc(sysdate) in (0,1,2,10);
     Else
       INSERT INTO chk_expire_service
         SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
 	      NVL(p.alarm_times,0),c.alarm_plan
         FROM gen_ser g, pag_ser p, cust_type c
         WHERE g.cust_id = p.cust_id AND
             g.cust_type = c.cust_type AND
             g.cust_type not in ('I','I1','I3','S') AND
             g.ser_type = 'P' AND
             g.status = 'A' AND
             trunc(g.due_date)-trunc(sysdate) in (0,1,2,5,7,10);
     End IF;
     COMMIT; 
   END IF; 
   --Windy+ 2000/01/06
   SELECT COUNT(*) INTO v_get_no FROM chk_expire_service ;
   INSERT INTO  chk_result 
   VALUES (sysdate,null,null,v_get_no,null,'Be going to send_no','DAY_CALL');
   COMMIT;
     
   v_send_qty := 0;
   OPEN c_check;
LOOP
  v_stn_id := '';
  v_page_no := 0;
  <<fetch_next>>
  FETCH c_check INTO v_cust_id,v_cust_type,v_due_date,
                  v_ext_day,v_alarm_times,v_alarm_plan;
  EXIT WHEN c_check%NOTFOUND;
  /* if stn_id = 'D' then skip send call */
  SELECT count(*) INTO v_stn_count
    FROM pag_ser_det
	WHERE cust_id=v_cust_id AND
              stn_id <> 'D';
  IF v_stn_count = 0 THEN
        GOTO fetch_next;
  END IF;
  OPEN c_call;
  loop
  FETCH c_call INTO v_stn_id,v_page_no;
   EXIT WHEN c_call%NOTFOUND;
   if v_stn_id = 'C' then
       ls_stn_id := 'C';
       exit;
   elsif v_stn_id = 'E' then
       ls_stn_id := 'E';
       exit;
   else
       ls_stn_id := v_stn_id;
   end if;
  end loop;
  CLOSE c_call;
  BEGIN
    /*读取客户的最新台费有效期 */
    SELECT due_date INTO v_due_date_actual FROM gen_ser
    WHERE cust_id = v_cust_id;
    IF (v_due_date_actual = v_due_date) AND
	(v_due_date + v_ext_day < TRUNC(sysdate) + 10) then
        /* 台费有效期未更改, 需催费, 考虑 ext_day*/
	SELECT pager_class INTO v_pager_class FROM pager_model
   	 WHERE model_code = (SELECT model_code FROM PAGER
      	    WHERE serial_no = (SELECT serial_no FROM pag_ser
               WHERE cust_id = v_cust_id));
	 /* get call word if it is time to sent due call
        SELECT c_word, d_word
        INTO v_c_word,v_d_word FROM alarm_plan
        WHERE alarm_plan = v_alarm_plan;
        */
	SELECT to_char(due_date,'yyyy.mm.dd') INTO s_due_date FROM gen_ser
	WHERE cust_id = v_cust_id;
        --MODIFY BY kevin 99.9.3
	IF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) + 1<> 10) and  (trunc(v_due_date) - trunc(sysdate) <> 0) 
           and (trunc(v_due_date) - trunc(sysdate) + 1 <> 5) THEN
   	   v_word := '您的台费有效期为'||substrb(s_due_date,1,4)||'年'||substrb(s_due_date,6,2)||
	       	'月'||substrb(s_due_date,9,2)||'日';
        ELSIF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) + 1= 10) then
   	   v_word := '您的台费有效期为'||substrb(s_due_date,1,4)||'年'||substrb(s_due_date,6,2)||
	       	'月'||substrb(s_due_date,9,2)||'日,可通过农行,招商行或中行自助缴费。';
        ELSIF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) = 0) then
   	   v_word := '请您尽快交台费，明天系统将自动停机。';
        ELSIF (v_pager_class = 'C') and (trunc(v_due_date) - trunc(sysdate) + 1 = 5) and (ls_stn_id = 'E' or ls_stn_id = 'C') then
	  		 v_word := '即日起,我司台费大调整,中文机60,数字机50';
      	ELSIF (v_pager_class='D') AND (trunc(v_due_date) - trunc(sysdate) + 1<> 10) and  (trunc(v_due_date) - trunc(sysdate) <> 0) 
               and (trunc(v_due_date) - trunc(sysdate) + 1 <> 5) then  /* pager_class = 'D' */
           v_word := '3388'||' '||substrb(s_due_date,1,4)||
		substrb(s_due_date,6,2)||substrb(s_due_date,9,2);
        ELSIF (v_pager_class = 'D') and  (trunc(v_due_date) - trunc(sysdate) + 1= 10) then
   	   v_word := '@000' ||'台费'||substrb(s_due_date,6,2)||'月'||substrb(s_due_date,9,2)||'到期招行电话,中行营业部可交';
        ELSIF (v_pager_class = 'D') and  (trunc(v_due_date) - trunc(sysdate) = 0) then
   	   v_word := '@000' ||'请您尽快交台费，明天系统将自动停机';
        ELSIF	(v_pager_class = 'D') and (trunc(v_due_date) - trunc(sysdate) + 1 = 5) and (ls_stn_id = 'E' or ls_stn_id = 'C') then
	   v_word := '@000' ||'即日起,我司台费大调整,中文机60,数字机50';
	END IF;
	 /* send alarm call to cust */
        OPEN c_call;
        FETCH c_call INTO v_stn_id,v_page_no;
        CLOSE c_call;
            if (trunc(v_due_date) - trunc(sysdate)) in (0,1,2,5,7,10) then --modify kevin 99.9.20    
           /* CALL PROCEDURE TO SEND CALL */
	        IF v_pager_class = 'D' THEN
	             --数字机，留台 kevin NOWAIT --->BMS
	           sp_postp_test(v_stn_id,v_page_no,v_word,'N','N',
	 	                'A','BMS',v_resp,v_rtext); /*NOWAIT->BMS 98.05.24 pony */
	        ELSE
	           sp_postp_test(v_stn_id,v_page_no,v_word,
		                'N','N','A','NOWAIT',v_resp,v_rtext); /*NOWAIT->BMS 98.05.24 */
	        END IF;
                IF v_alarm_times = 99 THEN
		       v_alarm_times := 0;
	        END IF;
                UPDATE pag_ser SET alarm_times = v_alarm_times + 1
                     WHERE cust_id = v_cust_id;
              /* 记录已催出的个数 */
              v_send_qty := v_send_qty + 1;
	    end if;
 		/*催出后删除客户资料*/
              DELETE FROM chk_expire_service
		WHERE cust_id = v_cust_id;
	      COMMIT;
	  ELSE
		/*客户已缴费,删除客户催call资料*/
           DELETE FROM chk_expire_service
	     WHERE cust_id = v_cust_id;
	   COMMIT;
         END IF;
 	/* after exception arised, continue */
	  EXCEPTION
         	WHEN NO_DATA_FOUND THEN
	           ROLLBACK;
	           INSERT INTO chk_result VALUES (
	       	           sysdate,v_cust_id,v_stn_id,v_page_no,
                           NVL(v_alarm_times,0),'NO_DATA_FOUND','call_a');
		   COMMIT;
	  	WHEN OTHERS THEN
	           ROLLBACK;
		   INSERT INTO chk_result VALUES (
	            	sysdate,v_cust_id,v_stn_id,v_page_no,
                             NVL(v_alarm_times,0),'OTHERS','call_a');
	           COMMIT;
  END;
END LOOP;
CLOSE c_check;
  send_num := v_send_qty;
else
  send_num := 0;
  rollback;
  return;
end if;
--WINDY+ 2000/01/06
INSERT INTO chk_result VALUES (sysdate,null,null,send_num,null,'Finally send_call_no','DAY_CALL');
COMMIT;
END;
/
