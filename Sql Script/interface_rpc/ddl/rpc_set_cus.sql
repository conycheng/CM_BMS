-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
rem *******************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************
DROP TABLE CUSTOMER;
/
commit;   
CREATE TABLE CUSTOMER (
 PAGERID    CHAR(9) NOT NULL,
 STATUS     CHAR(1),
 PASSWORD   CHAR(4),
 CUST_ID    CHAR(6),
 SER_DATE   DATE,
 LIC_DATE   DATE,
 BALANCE1   NUMBER(6),
 BALANCE2   NUMBER(6));
/
commit;   
INSERT INTO CUSTOMER VALUES ('002280618','E','0005','325678','03-NOV-96','01-MAR-96',123756,1);
INSERT INTO CUSTOMER VALUES ('002283090','E','0006','876543','04-JAN-96','02-NOV-96', 1234,2);
INSERT INTO CUSTOMER VALUES ('002280001','E','0007','456789','05-MAR-96','05-NOV-96', 2121,2);
/
commit;   

/****************************************************************************
*  This function read related data from BMS tables according to the station
*  number and page number inputed
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/
CREATE OR REPLACE PROCEDURE read_cus 
 ( v_pagerid  IN     customer.pagerid%TYPE,
   v_rtn      OUT    varchar2)
IS 
   cursor custcur (pag_id varchar2) is
          select STATUS,PASSWORD,CUST_ID,SER_DATE,LIC_DATE,BALANCE1,BALANCE2
   from customer 
   where pagerid = pag_id;
  v_status customer.status%TYPE;
  v_pwd    customer.password%TYPE;
  v_cust   customer.cust_id%TYPE;
  v_ser    customer.ser_date%TYPE;
  v_lic    customer.lic_date%TYPE;
  v_bal1   customer.balance1%TYPE;
  v_bal2   customer.balance2%TYPE;
BEGIN
    open custcur (v_pagerid);
    fetch custcur into v_status, v_pwd, v_cust, v_ser, v_lic, v_bal1, v_bal2;
    if custcur%found then
       v_rtn := '0'|| substr(v_status,1,1)||substr(v_pwd,1,4) || substr(v_cust,1,6) ||to_char(v_ser, 'YYYYMMDD')||to_char(v_lic,'YYYYMMDD')||ltrim(to_char(v_bal1, '999999')) || to_char(v_bal2, '999999');
    else
       v_rtn := '1                              ';
    end if;
    close custcur;
END read_cus;   
/
commit;   
