-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    BAT_POST.SQL
*    Created by: Pony  96.12.31
* 96.12.31 Use this script to modify stratus a/c in batch.
* 97.03.12 modify to resend all '5505' account.
* 97.08.13 ...
***********************************************/
/*
DROP TABLE bat_post_save;
CREATE TABLE bat_post_save (
  stn_id VARCHAR2(4),
  page_no NUMBER(8)
);

DROP TABLE bat_post_mon CASCADE CONSTRAINT;
CREATE TABLE bat_post_mon (
	curr     NUMBER(6),
	success  NUMBER(6),
	fail	  NUMBER(6)
);
INSERT INTO bat_post_mon VALUES(0,0,0);
COMMIT;

DROP TABLE bat_post_log CASCADE CONSTRAINT;
CREATE TABLE bat_post_log (
	post_date DATE,
	stn_id	 VARCHAR2(4),
	page_no  NUMBER(7),
        net_plan VARCHAR2(2),
	respcode NUMBER(6),
	resptext VARCHAR2(100)
);

TRUNCATE TABLE bat_post_save;

INSERT INTO bat_post_save
SELECT STN_ID, PAGE_NO
FROM PAG_SER_DET
WHERE cust_id in
(select st.cust_id
from ser_Tran st
WHERE st.tran_date >= to_date('1998.08.22','yyyy.mm.dd') and
      st.tran_date < to_date('1998.08.23','yyyy.mm.dd') and
      st.flag <> 'N' and
      st.tran_type in ('21','22'));
COMMIT;
*/


CREATE OR REPLACE PROCEDURE bat_post(
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_stnid   VARCHAR2(4);
ls_pageno  VARCHAR2(7);
ls_netplan VARCHAR2(2);
ls_debug   VARCHAR2(150);
ls_temp    VARCHAR2(150);

ln_curr	   NUMBER(6);
ln_success NUMBER(6);
ln_fail    NUMBER(6);
ln_begin_page_no NUMBER(6);

ln_respcode NUMBER(4);
ls_resptext VARCHAR2(20);

CURSOR c1 IS
   SELECT stn_id, to_char(page_no)
      FROM bat_post_save
      ORDER BY stn_id, page_no;
BEGIN
ls_debug := 'Select bat_post_log...';
SELECT max(page_no) INTO ln_begin_page_no
  FROM bat_post_log;

ls_debug := 'Select bat_post_mon...';
SELECT curr, success, fail 
  INTO ln_curr, ln_success, ln_fail
  FROM bat_post_mon;

ls_debug := 'Open c1...';
OPEN c1;
<<LAB_1>>
ls_debug := 'Fetch cursor c1...';
FETCH c1 INTO ls_stnid, ls_pageno;

if c1%NOTFOUND then    
   CLOSE c1;    
   ai_respcode := 0; 
   ls_temp := 'Curr:'||to_char(ln_curr)||
              ' Success:'||to_char(ln_success)||
              ' Fail:'||to_char(ln_fail);
   as_resptext := ls_temp;
   insert into debug (debug_time, msg) values (sysdate, ls_debug);
   commit;
   return;
end if;

ls_debug := 'call sp_psot_write() ...'; --'call sp_post_modify() ...';
begin
   sp_post_modify(ls_stnid, ls_pageno, 'R', '', 
     'POST', ln_respcode, ls_resptext);
/*
   sp_post_write_silent(ls_stnid, ls_pageno, 'POST', ln_respcode, ls_resptext);
*/
exception
   when others then
     ln_respcode := -100;
     ls_resptext := 'sp_post_write fail!'; --'sp_post_modify fail!';
end;

ln_curr := ln_curr + 1;
if ln_respcode = 0 then
   ln_success := ln_success + 1;
else
   ln_fail := ln_fail + 1;
end if;
ls_debug := 'Insert bat_post_log...';
INSERT INTO bat_post_log 
   VALUES(sysdate, ls_stnid, ls_pageno, ls_netplan, ln_respcode, ls_resptext);
ls_debug := 'Update bat_post_mon...';
UPDATE bat_post_mon 
   SET curr = ln_curr, success = ln_success, fail = ln_fail;
COMMIT;
goto LAB_1;
EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := TO_CHAR(ln_begin_page_no) ||
       ' Exception:'||ls_debug||to_char(ln_respcode)||ls_resptext;
END;
/
