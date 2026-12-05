-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_CHECK    Created by: Pony  96.10.7
* Modification Records:
* 96.10.15: because the alex's post sometimes pass the
            '口纪录%' records to me, that's invalid, mask them.
  96.12.11: change parameters, only a as_content
  97.04.09: change name to sp_check, call by sp_scan
  97.04.10: tune the location of specific fields
  97.04.11: fix the mistake of function SUBSTR, now use SUBSTRB
  98.01.06: fix read capcode 10bytes, not 9bytes(jonson)
            call sp_stnid() to get stratus pagerid in sp_scan()
            change RTRIM to LTRIM in fetching capcode1
***********************************************/
CREATE OR REPLACE PROCEDURE sp_check(
      as_bms_stnid  IN VARCHAR2,
      as_bms_pageno IN VARCHAR2,
      as_pagerid    IN VARCHAR2,
      as_content    IN VARCHAR2,
      ai_respcode   OUT NUMBER,
      as_resptext   OUT VARCHAR2
) IS

-- ls_temp_stn_id  VARCHAR2(4);
ls_stn_id 	VARCHAR2(4);
ls_page_no	VARCHAR2(8);
ll_page_no	NUMBER(8);
--li_len		NUMBER(1);
--li_len2         NUMBER(1);
ls_cust_id      pag_ser_det.cust_id%TYPE;

ls_pag_name     cust.name%TYPE;
ls_pag_capcode1	pager.capcode1%TYPE;
ls_pag_channel  channel.channel%TYPE;
ls_pag_passwd	pag_ser_det.repl_pass%TYPE;
ls_pag_status	pag_ser_det.status%TYPE;

ls_bms_name     cust.name%TYPE;
ls_bms_capcode1	pager.capcode1%TYPE;
ls_bms_passwd	pag_ser_det.repl_pass%TYPE;
ls_bms_status	pag_ser_det.status%TYPE;

ls_freq         channel.freq%TYPE;
ls_debug        VARCHAR2(100);

BEGIN

-- decode as_content
--- 40+40+2+10+10+10+8+2+32+8+8+256+8+1+1+(40)+8 + 1...
--- name    capcode             chan           pw  status
--- 1...    83...               171...         477.485...
ls_pag_name := RTRIM(SUBSTRB(as_content, 1, 40));
ls_pag_capcode1 := LTRIM(SUBSTRB(as_content, 83, 10));
ls_pag_channel := SUBSTRB(as_content, 171, 4);
ls_pag_passwd  := RTRIM(SUBSTRB(as_content, 477, 4));
ls_pag_status := SUBSTRB(as_content, 485, 1);

/*
-- decode pagerid 
ls_temp_stn_id := RTRIM(SUBSTRB(as_pagerid, 1, 4));
li_len2 := LENGTH(ls_temp_stn_id);

SELECT len INTO li_len FROM stn
   WHERE stn_id = ls_temp_stn_id;

if li_len > 0 then     
   ls_stn_id  := SUBSTRB(ls_temp_stn_id, 1, li_len2 - li_len);        
   ll_page_no := TO_NUMBER(SUBSTRB(as_pagerid, li_len2 - li_len + 1, li_len) ||
                 SUBSTRB(as_pagerid, 5+li_len, LENGTH(as_pagerid) - 4));
else -- normal station   
   ls_stn_id := ls_temp_stn_id;
   ll_page_no := TO_NUMBER(SUBSTRB(as_pagerid, 5, LENGTH(as_pagerid) - 4));
end if;
*/
ls_stn_id := as_bms_stnid;
ls_page_no := as_bms_pageno;
ll_page_no := TO_NUMBER(ls_page_no);

BEGIN   
   ls_debug := 'sp_check(): select pag_ser_det...';
   SELECT cust_id, status, repl_pass
      INTO ls_cust_id, ls_bms_status, ls_bms_passwd
      FROM pag_ser_det
      WHERE stn_id = ls_stn_id AND page_no = ll_page_no;
   DELETE scan WHERE stn_id = ls_stn_id AND page_no = ll_page_no;
   if ls_bms_status <> ls_pag_status and 
         NOT (ls_pag_status = 'S' and ls_bms_status = 'L') then
      INSERT INTO scan (
         scan_time, stn_id, page_no, scan_type, scan_sub_type, 
         pag_value, bms_value)
         VALUES(sysdate, ls_stn_id, ll_page_no, 'D', 'S', ls_pag_status, ls_bms_status);
   end if;
   if LTRIM(RTRIM(ls_pag_passwd)) <> LTRIM(RTRIM(ls_bms_passwd)) then
      INSERT INTO scan (
         scan_time, stn_id, page_no, scan_type, scan_sub_type, 
         pag_value, bms_value)
         VALUES(sysdate, ls_stn_id, ll_page_no, 'D', 'P', ls_pag_passwd, ls_bms_passwd);
   end if;

   BEGIN
      SELECT p.capcode1 
         INTO ls_bms_capcode1 
         FROM pag_ser ps, pager p
         WHERE ps.cust_id = ls_cust_id AND ps.serial_no = p.serial_no;
      if TO_NUMBER(ls_bms_capcode1) <> TO_NUMBER(ls_pag_capcode1) then
         -- capcode mismatch!
         INSERT INTO scan (
            scan_time, stn_id, page_no, scan_type, scan_sub_type, 
            pag_value, bms_value)
            VALUES(sysdate, ls_stn_id, ll_page_no, 'D', 'C', 
                   LPAD(ls_pag_capcode1, 7, '0'), ls_bms_capcode1);
      end if;   
      EXCEPTION  
         WHEN NO_DATA_FOUND then
         -- pager's record not found
         INSERT INTO scan (
            scan_time, stn_id, page_no, scan_type)
            VALUES(sysdate, ls_stn_id, ll_page_no, 'P');
         COMMIT;
      WHEN OTHERS then
         ai_respcode := SQLCODE;
         as_resptext := ls_debug;  
         return;
   END;

   ai_respcode := 0;
EXCEPTION
   WHEN NO_DATA_FOUND then
      DELETE scan WHERE stn_id = ls_stn_id AND page_no = ll_page_no;
      if SUBSTRB(ls_pag_name, 1, 6) <> '口纪录' then
         BEGIN
            SELECT DISTINCT freq INTO ls_freq 
               FROM channel WHERE channel = ls_pag_channel;
            INSERT INTO scan (
               scan_time, stn_id, page_no, scan_type,  
               pag_value, bms_value)
               VALUES(sysdate, ls_stn_id, ll_page_no, 'N', 
                  ls_pag_name, ls_freq||' '||LPAD(ls_pag_capcode1,7,'0') );
         EXCEPTION
            WHEN NO_DATA_FOUND then
               INSERT INTO scan (
                  scan_time, stn_id, page_no, scan_type,  
                  pag_value, bms_value)
	          VALUES(sysdate, ls_stn_id, ll_page_no, 'N', 
                     ls_pag_name, '?'||ls_pag_channel||
                     ' '||LPAD(ls_pag_capcode1,7,'0') );
         END;
      end if;
      COMMIT;
      ai_respcode := 0;
      as_resptext := 'OK';

   WHEN OTHERS then
      DELETE scan WHERE stn_id = ls_stn_id AND page_no = ll_page_no;
      INSERT INTO scan (
         scan_time, stn_id, page_no, scan_type)
         VALUES (sysdate, ls_stn_id, ll_page_no, 'O');
      COMMIT;
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
      return;
END;
END;
/
alter procedure sp_scan compile;

