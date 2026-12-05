-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
 SP_STOCK
 Created by: Pony  97.12.12
 History:
 97.12.12 this procedure is used by sp_post_modify 
          and the back ground procedure to stop stock pager
 The format:
 1st capcode range           3rd capcode 
 0300000 - 0309999             0370016
 0310000 - 0319999             0370024
 0320000 - 0329999             0370032
 0330000 - 0339999             0370040
 0340000 - 0349999	       0370048
 0350000 - 0359999 	       0370056
 0360000 - 0369999	       0370064

 The control code is 
   due payment call    '1'
   cancel payment call '0'
   stop pager          '3'
   open pager          '2'
   then plus the last 4 bytes of the 1st capcode

***********************************************/
CREATE OR REPLACE PROCEDURE sp_stock(
      as_stnid  IN VARCHAR2,
      as_pageno IN VARCHAR2,
      as_type   IN VARCHAR2,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS

ls_capcode      VARCHAR2(10);
ls_capcode3	VARCHAR2(10);
ls_cust_id      VARCHAR2(12);
ls_freq		VARCHAR2(5);
li_cap_respcode NUMBER;
ls_cap_resptext VARCHAR2(100);
ls_cap_content  VARCHAR2(10);
ls_serial_no	VARCHAR2(12);

post_cont_out    postdata.content%TYPE;
post_respcode    VARCHAR2(2);
post_resp_out    VARCHAR2(2);

BEGIN

   if as_type < '0' or as_type > '3' then 
      return;
   end if;
   
   SELECT cust_id INTO ls_cust_id FROM pag_ser_det
      WHERE stn_id = as_stnid AND page_no = as_pageno;
   SELECT serial_no INTO ls_serial_no FROM pag_ser
      WHERE cust_id = ls_cust_id;
   SELECT freq1, capcode1
      INTO ls_freq, ls_capcode
      FROM pager
      WHERE serial_no = ls_serial_no;
   
   if    ls_capcode >= '0360000' then ls_capcode3 := '0370064';
   elsif ls_capcode >= '0350000' then ls_capcode3 := '0370056';
   elsif ls_capcode >= '0340000' then ls_capcode3 := '0370048';
   elsif ls_capcode >= '0330000' then ls_capcode3 := '0370040';
   elsif ls_capcode >= '0320000' then ls_capcode3 := '0370032';
   elsif ls_capcode >= '0310000' then ls_capcode3 := '0370024';
   else                               ls_capcode3 := '0370016';
   end if;

   ls_cap_content := as_type || SUBSTRB(ls_capcode, 4, 4);
   
   sp_post_page_capcode(ls_freq, ls_capcode3, 
      ls_cap_content, 'D', 'BMS',
      li_cap_respcode, ls_cap_resptext);
   ai_respcode := li_cap_respcode;
   as_resptext := ls_cap_resptext;
   return;


EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := 'sp_stock() exception';
END;
/
rem @sp_postm.sql





