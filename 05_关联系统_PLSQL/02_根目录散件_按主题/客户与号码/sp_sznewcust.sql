-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--sp_sz_newcust   深圳区域各公司用户净增量
--create by kevin 2000.3.23
--last modify:

/* CREATE TABLE sz_newcust
(report_date     date not null,
 company         varchar2(20),
 new_vol         number(10),
 lost_vol        number(10),
 reopen_vol      number(10),
 total           number(10)
);
*/
CREATE OR REPLACE PROCEDURE sp_sz_newcust
(r_date	IN	VARCHAR2 DEFAULT TO_CHAR(sysdate-1,'yyyy.mm.dd'))
IS
ln_num     	NUMBER(8);
ls_company     	varchar2(10);
ln_total				NUMBER(8);

ai_respcode				NUMBER;
as_resptext        varchar2(100);
ls_sendinfo        varchar2(100);
Cursor c_cust is
  Select Company,Total From sz_newcust Where TO_CHAR(REPORT_DATE,'yyyy.mm.dd')=r_date
   Order by  total desc;
BEGIN
   BEGIN
   	DELETE FROM sz_newcust WHERE TO_CHAR(REPORT_DATE,'yyyy.mm.dd')=r_date;
   	COMMIT;
   END;
  
  ln_num :=1;

   INSERT INTO sz_newcust
	( REPORT_DATE,COMPANY,TOTAL)
   (Select report_date,company,total from xxb_addvol_order@dwlink 
     where TO_CHAR(REPORT_DATE,'yyyy.mm.dd')=r_date and
          company in ('深圳','广州','中山','佛山','东莞','惠州','汕头','顺德','韶关','湛江','江门','福建','江西')) ;

commit;
open c_cust;
while ln_num<7 loop
    fetch c_cust into ls_company,ln_total;
    ls_sendinfo :=ls_sendinfo ||','||ls_company||to_char(ln_total);
    ln_num :=ln_num + 1;
end loop;    
close c_cust; 
    sp_post_page('H','982266',ls_sendinfo,'N','N','A','NOWAIT',ai_respcode,as_resptext);  
    sp_post_page('E','408668',ls_sendinfo,'N','N','A','NOWAIT',ai_respcode,as_resptext);  

EXCEPTION WHEN OTHERS THEN
   ROLLBACK;
END;
/



