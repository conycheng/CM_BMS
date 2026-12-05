-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_COMMISSION
*    Created by:	Johnmen 2000.08.17
*    Last Updated:	Johnmen 2000.08.17
**********************************************/
CREATE OR REPLACE PROCEDURE sp_commission(
        ai_respcode OUT NUMBER,
        as_resptext OUT VARCHAR2
) IS

ls_debug    VARCHAR2(100);
ls_b_date   VARCHAR2(10);
ls_e_date   VARCHAR2(10);
ls_site     VARCHAR2(3);
v_respcode  NUMBER;
v_resptext  VARCHAR2(100);

Cursor c_commission_site is
   Select tran_site 
   from commission_site
   order by tran_site;
   
BEGIN
   select to_char((sysdate - 1),'yyyy.mm.dd') into ls_b_date from dual;
   select to_char(sysdate ,'yyyy.mm.dd') into ls_e_date from dual;
   
   ls_debug := 'Open c_commission_site Fales!';
   open c_commission_site;
   loop
      ls_debug := 'Fetch c_commission_site False!';
      Fetch c_commission_site into ls_site;
      EXIT WHEN c_commission_site%NOTFOUND;
      sp_brokerage(ls_b_date,ls_e_date,ls_site,v_respcode,v_resptext);
   end loop;
   close c_commission_site;

   ai_respcode := 0;
   as_resptext := 'OK';
	
EXCEPTION
   WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := SQLCODE;
	as_resptext := ls_debug;
END;
/