-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/****************************************
Function: ºóÌ¨½ø³Ì,´ßÌ¨·Ñ, ²»Í£»ú
          -- ËùÓÐ¿Í»§Ç··Ñ´ß½»
CREATED DATE: 95.12.29 By Jonson
History:
-- Ôö¼ÓÇ··Ñ12Ìì¿Í»§µÄÊý×Ö»úÁôÌ¨
-- Ôö¼Ó¶Ôext_dayºÍ¹ÉÆ±Ì¨µÄ´¦Àí
-- Ôö¼Ó¶Ôalarm_times = 99 µÄ´¦Àí
-- Modified by Joan Bao at 1998.5.29 about stock pager
1998.09.18 Ôö¼Ó¶Ô'I3'(ÄÚ²¿Ô±¹¤Ö»´ß·Ñ²»Í£»ú)ÀàÐÍµÄ¿Í»§µÄ´¦Àí£¬Ã¿ÖÜ¶þ´ß·ÑÒ»´Î by Joan
1999.01.26 skip stop when on holidays defined in holiday table
1999.02.12 mask stn_id='D' cust in cursor c_call
1999.03.18 ÌáÇ°Ê®Ìì´ß·Ñ
1999.07.01 µ½ÆÚÇ°10,7,5,3,2,1Ìì¿ªÊ¼Ã¿Ìì´ß1´Î add by kevin
1999.09.03 ËùÓÐÌ¨´ß·Ñ¶¼ÓÃ´Ë³ÌÐò£¬ÌáÇ°´ß·ÑÑ88888        
******************************************/

CREATE OR REPLACE PROCEDURE send_all_call_test (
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

/*¶¨Òåcursor ¶ÁÈ¡Ç··Ñ¿Í»§×ÊÁÏ */
 CURSOR c_check IS
   SELECT cust_id, cust_type, due_date, ext_day,alarm_times,alarm_plan
   FROM chk_expire_5530;

/*declare cursor get stations */
-- Jonson 99.2.12+
 CURSOR c_call IS
   SELECT stn_id, page_no FROM pag_ser_det
   WHERE cust_id = v_cust_id AND stn_id <> 'D';

BEGIN
 /*¶ÁÈ¡holiday²»Í£»úÈÕÆÚ*/
 SELECT COUNT(*) INTO v_day_count
   FROM holiday
    WHERE TO_CHAR(holiday,'yyyy.mm.dd') = TO_CHAR(sysdate,'yyyy.mm.dd');
 if v_day_count = 0 then
/*½«Ç··Ñ¿Í»§×ÊÁÏ´æÈëchk_expitre_service±íÖÐ, ±ÜÃâ·¢Éúsnapshot too oid */
   DELETE from chk_expire_5530;

-- modified by Joan at 1998.9.18 for cust_type is 'I3'

   SELECT to_char(sysdate, 'D') INTO v_day_number FROM dual;

   IF v_day_number = '3' THEN   
    -- If today is Tuesday, send call to cust of I3
	INSERT INTO chk_expire_5530 
           SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
		NVL(p.alarm_times,0),c.alarm_plan
        FROM gen_ser g, pag_ser p,  cust_type c
            WHERE g.cust_id = p.cust_id AND	
                  g.cust_type = c.cust_type AND					
                  p.service_plan <> 'A14' AND  -- Joan 1998.5.29
	          c.alarm_plan <> 'N' AND  --  'N', internal custs
                  g.ser_type = 'P' AND
                  g.status = 'A' AND
                  g.due_date < trunc(sysdate) + 10;
	COMMIT;

   ELSE 
     INSERT INTO chk_expire_5530 
       SELECT g.cust_id, g.cust_type, g.due_date, NVL(g.ext_day,0),
	      NVL(p.alarm_times,0),c.alarm_plan
       FROM gen_ser g, pag_ser p, cust_type c,pag_ser_det d
       WHERE g.cust_id = p.cust_id AND	p.cust_id=d.cust_id and 
             g.cust_type = c.cust_type AND	
             g.cust_type not in ('I','I1','I3','S') AND
             g.ser_type = 'P' AND
             g.status = 'A' AND
             d.stn_id='D8' AND PAGE_NO='66666' AND 
             trunc(g.due_date) < trunc(sysdate) + 10;
	COMMIT; 
   END IF;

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
  BEGIN
    /*¶ÁÈ¡¿Í»§µÄ×îÐÂÌ¨·ÑÓÐÐ§ÆÚ */
    SELECT due_date INTO v_due_date_actual FROM gen_ser
    WHERE cust_id = v_cust_id;

    IF (v_due_date_actual = v_due_date) AND
	(v_due_date + v_ext_day < TRUNC(sysdate) + 10) then
        /* Ì¨·ÑÓÐÐ§ÆÚÎ´¸ü¸Ä, Ðè´ß·Ñ, ¿¼ÂÇ ext_day*/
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
	IF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) + 1<> 10) and  (trunc(v_due_date) - trunc(sysdate) <> 0) THEN
   	   v_word := 'ÄúµÄÌ¨·ÑÓÐÐ§ÆÚÎª'||substrb(s_due_date,1,4)||'Äê'||substrb(s_due_date,6,2)||
	       	'ÔÂ'||substrb(s_due_date,9,2)||'ÈÕ';
        ELSIF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) + 1= 10) then
   	   v_word := 'ÄúµÄÌ¨·ÑÓÐÐ§ÆÚÎª'||substrb(s_due_date,1,4)||'Äê'||substrb(s_due_date,6,2)||
	       	'ÔÂ'||substrb(s_due_date,9,2)||'ÈÕ,¿ÉÍ¨¹ýÕÐÉÌÒøÐÐ»òÖÐ¹úÒøÐÐ×ÔÖú½É·Ñ¡£';
        ELSIF (v_pager_class = 'C') and  (trunc(v_due_date) - trunc(sysdate) = 0) then
   	   v_word := 'ÇëÄú¾¡¿ì½»Ì¨·Ñ£¬Ã÷ÌìÏµÍ³½«×Ô¶¯Í£»ú¡£';

      	 ELSIF (v_pager_class='D') AND (trunc(v_due_date) - trunc(sysdate) + 1<> 10) and  (trunc(v_due_date) - trunc(sysdate) <> 0) then  /* pager_class = 'D' */
           v_word := '3388'||' '||substrb(s_due_date,1,4)||
		substrb(s_due_date,6,2)||substrb(s_due_date,9,2);
         ELSIF (v_pager_class = 'D') and  (trunc(v_due_date) - trunc(sysdate) + 1= 10) then
   	   v_word := '@000' ||'Ì¨·Ñ'||substrb(s_due_date,6,2)||'ÔÂ'||substrb(s_due_date,9,2)||'µ½ÆÚÕÐÐÐµç»°,ÖÐÐÐÓªÒµ²¿¿É½»';
        ELSIF (v_pager_class = 'D') and  (trunc(v_due_date) - trunc(sysdate) = 0) then
   	   v_word := '@000' ||'ÇëÄú¾¡¿ì½»Ì¨·Ñ£¬Ã÷ÌìÏµÍ³½«×Ô¶¯Í£»ú';

         
	 END IF;
		 
	 /* send alarm call to cust */
         OPEN c_call;
--	 <<fetch_next>>
         FETCH c_call INTO v_stn_id,v_page_no;
--	 IF v_stn_id = 'D' THEN   
	 /* have stock service, fetch its 5505 pageno*/
--	    GOTO fetch_next;
--	 END IF;
         CLOSE c_call;

            --add by kevin 99/7/1
            if (trunc(v_due_date) - trunc(sysdate) + 1= 10) or (trunc(v_due_date) - trunc(sysdate) + 1= 7)
               or (trunc(v_due_date) - trunc(sysdate) + 1 = 5) or (trunc(v_due_date) - trunc(sysdate) + 1 <4) then
               /* CALL PROCEDURE TO SEND CALL */
	           IF v_pager_class = 'D' THEN 
	                   --Êý×Ö»ú£¬ÁôÌ¨
	              sp_post_page(v_stn_id,v_page_no,v_word,'N','N',
	 	                  'A','BMS',v_resp,v_rtext); /*NOWAIT->BMS 98.05.24 pony */
	           ELSE
	             sp_post_page(v_stn_id,v_page_no,v_word,
		                  'N','N','A','NOWAIT',v_resp,v_rtext); /*NOWAIT->BMS 98.05.24 */
	           END IF;
               UPDATE pag_ser
                  SET alarm_times = v_alarm_times + 1
                     WHERE cust_id = v_cust_id;
              v_send_qty := v_send_qty + 1;
	    end if;
				
	       IF v_alarm_times = 99 THEN 
		       v_alarm_times := 0;
	       END IF;

 		/*´ß³öºóÉ¾³ý¿Í»§×ÊÁÏ*/	
         DELETE FROM chk_expire_5530
			WHERE cust_id = v_cust_id;
	       COMMIT;
	       /* ¼ÇÂ¼ÒÑ´ß³öµÄ¸öÊý */
	       --v_send_qty := v_send_qty + 1;
	  ELSE
		/*¿Í»§ÒÑ½É·Ñ,É¾³ý¿Í»§´ßcall×ÊÁÏ*/
         DELETE FROM chk_expire_5530
			WHERE cust_id = v_cust_id;
	       COMMIT;
     END IF;
 	/* after exception arised, continue */
	  EXCEPTION
         	WHEN NO_DATA_FOUND THEN
	           ROLLBACK;
	           INSERT INTO chk_result_5530 VALUES (
	       	           sysdate,v_cust_id,v_stn_id,v_page_no,
                           NVL(v_alarm_times,0),'NO_DATA_FOUND','call_a');
		   COMMIT;
	  	WHEN OTHERS THEN
	           ROLLBACK;
		   INSERT INTO chk_result_5530 VALUES (
	            	sysdate,v_cust_id,v_stn_id,v_page_no,
                             NVL(v_alarm_times,0),'OTHERS','call_a');
	           COMMIT;
  END;
END LOOP;
CLOSE c_check;

/* ´ß·ÑºóTRUNCATE chk_expire_5530 */
-- TRUNCATE TABLE chk_expire_5530;
 
  send_num := v_send_qty;
else
  send_num := 0;
  rollback;
  return;
end if;
END;
/
