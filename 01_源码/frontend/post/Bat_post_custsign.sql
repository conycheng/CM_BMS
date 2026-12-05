-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    BAT_POST_MODIFY.SQL
*    Created by: Pony  96.12.31
*
*    Change to bat_post_custsign.sql by lauhwa at 1999/06/21
*         for batch post customer's sign
***********************************************/

/* ------------------------------------------------------------------------

DROP TABLE bat_post_save;
CREATE TABLE bat_post_save (
  stn_id  VARCHAR2(4),
  page_no NUMBER(7),
  net_plan VARCHAR2(1)
);

DROP TABLE bat_post_mon CASCADE CONSTRAINT;
CREATE TABLE bat_post_mon (
	curr     NUMBER(8),
	success  NUMBER(8),
	fail	  NUMBER(8)
);
INSERT INTO bat_post_mon VALUES(0,0,0);
COMMIT;

DROP TABLE bat_post_log CASCADE CONSTRAINT;
CREATE TABLE bat_post_log (
	post_date DATE,
	stn_id	 VARCHAR2(4),
	page_no  NUMBER(7),
        result   VARCHAR2(1),
	respcode NUMBER(6),
        resptext VARCHAR2(100)
);
-------------------------------------------------------------------*/

delete from bat_post_mon;
INSERT INTO bat_post_mon VALUES(0,0,0);
commit;
TRUNCATE TABLE bat_post_log;
TRUNCATE TABLE bat_post_save;

/* ******************************************************
*
*   please Change the where-clause in the following 
*   statement 'insert into ...' for your needs 
*   (which type of customers every time you want to post)
*
** *******************************************************/
/*
INSERT INTO bat_post_save
  SELECT stn_id, page_no, net_plan
    FROM pag_ser_det
    where stn_id = 'A' and net_pan in ('K','E','I'); 
COMMIT;
*/
--------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE bat_post_custsign(
      ai_respcode1 OUT NUMBER,
      as_resptext1 OUT VARCHAR2
) IS

ls_stnid   VARCHAR2(4);
ls_pageno  VARCHAR2(7);
ls_netplan VARCHAR2(1);
ls_name1   varchar2(40);
ls_name2   varchar2(40);
ls_channel varchar2(4);

async_ActName1 varchar2(40);
async_ActName2 varchar2(40);

ls_result  varchar2(1);

ls_sec_ser_type varchar2(2);
ls_language     VARCHAR2(8);
ls_call_word    varchar2(40);
ls_repl_word    varchar2(40);

ls_debug   VARCHAR2(150);
ls_temp    VARCHAR2(150);

ln_curr	   NUMBER(6);
ln_success NUMBER(6);
ln_fail    NUMBER(6);
ln_begin_page_no NUMBER(6);

ln_respcode NUMBER(4);
ls_resptext VARCHAR2(20);

  as_pagerid     varchar2(10);
  as_reg_pag_sys varchar2(4);
  as_post_sysid  varchar2(2);
  as_stn_type    varchar2(4);
  ai_respcode    number(4);
  as_resptext    varchar2(200);

post_string varchar2(600);
ret_content  varchar2(600);
ret_respcode varchar2(2);

c_sign varchar2(16);

CURSOR c1 IS
   SELECT stn_id, to_char(page_no), net_plan
      FROM bat_post_save
      ORDER BY stn_id, page_no;

cursor c2 (stnid varchar2, pageno varchar2) is 
  select name from cust where cust_id =
  (select cust_id from pag_ser_det where stn_id=stnid and page_no=pageno);

CURSOR c3(stnid varchar2, pageno number) IS
   SELECT sec_ser_type, language, LTRIM(RTRIM(call_word)),
          LTRIM(RTRIM(repl_word))
      FROM sec_ser
      WHERE stn_id = stnid  AND
            page_no = pageno;

cursor c4 (this_netplan varchar2) is 
   select identify from net_plan 
      where net_plan = this_netplan;

BEGIN
ln_begin_page_no := 0;

SELECT curr, success, fail 
  INTO ln_curr, ln_success, ln_fail
  FROM bat_post_mon;

OPEN c1;

<<LAB_1>>

FETCH c1 INTO ls_stnid, ls_pageno, ls_netplan;

if c1%NOTFOUND then    
   CLOSE c1;    
   ai_respcode1 := 0; 
   ls_temp := 'Curr:'||to_char(ln_curr)||
              ' Success:'||to_char(ln_success)||
              ' Fail:'||to_char(ln_fail);
   as_resptext1 := ls_temp;
   return;
end if;

begin
   sp_stnid(ls_stnid,ls_pageno,as_pagerid,as_reg_pag_sys,
              as_post_sysid,as_stn_type,ai_respcode,as_resptext);
   ls_name1 := '';
   ls_name2 := '';
   open c2(ls_stnid,ls_pageno);
   fetch c2 into ls_name1;
   if c2%notfound then
      ls_name1 := '(国语)请问贵姓找机主？'; 
      ls_name2 := '(国语)您好';
   else
      ls_name2 := ls_name1;
   end if;
   close c2;
-----------------------------------------------------------------------
if as_stn_type = '12' then
   open c3(ls_stnid,ls_pageno);
   fetch c3 
      INTO ls_sec_ser_type, ls_language, ls_call_word, ls_repl_word;
   if c3%notfound then
      ls_call_word := '请问哪位找?';
      ls_repl_word := '请问有何吩咐?';
      ls_language  := '1';
      ls_sec_ser_type := '';
   elsif ls_call_word IS NULL AND ls_repl_word IS NULL then
      ls_call_word := '请问哪位找?';
      ls_repl_word := '请问有何吩咐?';
   elsif ls_call_word IS NULL OR ls_call_word = '' then
      ls_call_word := '请问哪位找?';
   elsif ls_repl_word IS NULL OR ls_repl_word = '' then
      ls_repl_word := '请问有何吩咐?';
   end if;

   close c3;

   if ls_language = '2' then
      ls_language := '粤语';
   else
      ls_language := '国语';
   end if;
   
   if Lengthb(ls_call_word) <= 34 then
      async_ActName1 := substrb('(' || ls_language || ')' || ls_call_word,1,40);
   else
      async_ActName1 := substrb(ls_call_word,1,40);
   end if;

   if Lengthb(ls_repl_word) <= 34 then
      async_ActName2 := substrb('(' || ls_language || ')' || ls_repl_word,1,40);
   else
      async_ActName2 := substrb(ls_repl_word,1,40);
   end if;

   ls_name1 := async_ActName1;
   ls_name2 := async_ActName2;

end if;
-----------------------------------------------------------------------
c_sign := '';
open c4(ls_netplan);
fetch c4 into c_sign;
close c4;

ls_name1 := rpad(ls_name1,40-lengthb(rtrim(c_sign))) || rtrim(c_sign);
ls_name2 := rpad(ls_name2,40-lengthb(rtrim(c_sign))) || rtrim(c_sign);

IF c_sign='' OR c_sign is null THEN
  IF ls_netplan = 'G' THEN
     IF as_stn_type= '11' THEN
        ls_name1 := substrb(ls_name1,1,32) || '广东全国';
        ls_name2 := substrb(ls_name2,1,32) || '广东全国';
     ELSIF as_stn_type= '12' THEN
        ls_name1 := substrb(ls_name1,1,30)||'广东全国HK';
        ls_name2 := substrb(ls_name2,1,30)||'广东全国HK';
     END IF;
  END IF;
  IF ls_netplan='O' THEN
     IF as_stn_type='11' THEN
        ls_name1 := substrb(ls_name1,1,32) || '广东中港';
        ls_name2 := substrb(ls_name2,1,32) || '广东中港';
     ELSIF as_stn_type= '12' THEN
        ls_name1 := substrb(ls_name1,1,30) || '广东中港HK';
        ls_name2 := substrb(ls_name2,1,30) || '广东中港HK';
     END IF;
  END IF; 
END IF;

post_string := ls_name1||ls_name2
               || rpad('$',458,'$');

post_tran(as_post_sysid,'M',as_pagerid,'BMS',
          post_string,'AA',ret_content,ret_respcode);

exception
   when others then
     ln_respcode := SQLCODE;
     ls_resptext := SQLERRM;
end;

ln_curr := ln_curr + 1;
if ret_respcode = '00' then
   ln_success := ln_success + 1;
   ls_result := '0';
   delete from bat_post_save where stn_id=ls_stnid
      and page_no=to_number(ls_pageno);
else
   ln_fail := ln_fail + 1;
   ls_result := '1';
end if;

INSERT INTO bat_post_log
   VALUES(sysdate, ls_stnid, ls_pageno, ls_result, ln_respcode, ls_resptext);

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
show error;

