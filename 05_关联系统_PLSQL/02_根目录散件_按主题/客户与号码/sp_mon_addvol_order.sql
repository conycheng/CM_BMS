-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*drop table mon_addvol_order;
CREATE TABLE mon_addvol_order
( report_date   DATE              NOT NULL,
  company		 VARCHAR2(20)       NOT NULL,
  new_vol       NUMBER(10),
  lost_vol      NUMBER(10),
  reopen_vol    NUMBER(10),
  total     	 NUMBER(10)	
) tablespace report
storage (initial 256k next 256k
         minextents 1 maxextents 121 pctincrease 0);*/

CREATE OR REPLACE PROCEDURE sp_mon_addvol_order
(
   r_date	IN	date default trunc(sysdate-1)
) IS

r_month				date;
respcode				NUMBER;


BEGIN

   select trunc(r_date,'month')
   into   r_month
   from   dual;
   
   delete from mon_addvol_order where trunc(report_date,'mm') = r_month;

   begin

     insert into mon_addvol_order
		( REPORT_DATE,COMPANY,NEW_VOL,LOST_VOL,REOPEN_VOL,TOTAL)
     select r_date,company,sum(new_vol),sum(lost_vol),sum(reopen_vol),sum(total)
     from   xxb_addvol_order
     where  report_date <= r_date and report_date >= r_month
     group by company;
     
     exception
        when others then
          respcode := 0;

   end;

  commit;

end;
/
show error
   
   

  	
	
