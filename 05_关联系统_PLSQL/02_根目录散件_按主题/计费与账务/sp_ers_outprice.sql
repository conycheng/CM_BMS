-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* **************************************
 * sp_get_out_price for ERS system 
 * create by kevin 99.5.24
 * last modify by :
 * ************************************ */
 CREATE OR REPLACE PROCEDURE sp_get_out_price
 ( v_transite    IN    VARCHAR2,
   v_eleid       IN    VARCHAR2,
   ad_code       OUT   NUMBER,
   ad_out_price  OUT   NUMBER, 
   ad_desc       OUT   VARCHAR2
)IS

    ldd_odate         DATE;
    ld_oprice         number;
    li_oqty           number;
    ls_trantype       varchar2(2);
    ls_ordertype      varchar2(2);
    ls_transite       varchar2(3);
    ls_serialno       varchar2(30);
    li_uqty           number;
    ld_uprice         number;
    li_allqty         number :=0;
    ld_allfee         number :=0;     
    ls_desc           varchar2(100);
    
    CURSOR c_sto_tran IS
      SELECT tran_type,qty,unit_price FROM ers_sto_tran
      WHERE  repair_site=ls_transite and serial_no=ls_serialno
             and tran_date>=ldd_odate and substr(tran_type,1)='1'; --»Îø‚≤≈Ω·À„
    
 BEGIN
    ls_transite :=v_transite;
    ls_serialno :=v_eleid;
    
       ls_desc :='select orig_qty,orig_price .. fail';
       Select orig_date,NVL(qty,0),NVL(orig_price,0.0)
       Into ldd_odate,li_oqty,ld_oprice
       From ers_sto where serial_no=ls_serialno and repair_site=ls_transite;

       OPEN c_sto_tran;
       loop
       Fetch c_sto_tran Into ls_trantype,li_uqty,ld_uprice;
		 EXIT WHEN c_sto_tran%NOTFOUND;
          li_allqty :=li_allqty + li_uqty;
          ld_allfee :=ld_allfee + (li_uqty * ld_uprice);
       end loop;
       close c_sto_tran;
		 if (li_oqty<>0) and (ld_oprice<>0) then
          li_allqty :=li_allqty + li_oqty;
          ld_allfee :=ld_allfee + (ld_oprice * li_oqty);
       end if;
       ad_out_price :=ld_allfee/li_allqty;
       ls_desc :='update ers_sto  fail ';
       update ers_sto set orig_qty=li_allqty,orig_price=ad_out_price,
           orig_date=sysdate
       where repair_site=ls_transite and serial_no=ls_serialno;
       commit;           
       ad_code :=0;
       ad_desc :='OK';
 EXCEPTION WHEN OTHERS THEN
    ROLLBACK;
    ad_code :=SQLCODE;
	 ad_desc :=ls_desc;
 END;
/   
