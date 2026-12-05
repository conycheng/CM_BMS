-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
rem *******************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************
DROP TABLE CUSTOMER
/
 
CREATE TABLE CUSTOMER (
 PAGERID    CHAR(10) NOT NULL,
 STATUS     CHAR(1),
 PASSWORD   CHAR(4),
 SER_DATE   DATE,
 LIC_DATE   DATE,
 BALANCE1   NUMBER(6),
 BALANCE2   NUMBER(6))
/

INSERT INTO CUSTOMER VALUES ('5510000001','E','0001','01-NOV-95','01-NOV-95', 1,1);
INSERT INTO CUSTOMER VALUES ('5510000002','E','0002','02-NOV-95','02-NOV-95', 2,2);
INSERT INTO CUSTOMER VALUES ('5510000003','E','0003','03-NOV-95','03-NOV-95', 3,3);
INSERT INTO CUSTOMER VALUES ('5510000004','E','0004','04-NOV-95','04-NOV-95', 4,4);
INSERT INTO CUSTOMER VALUES ('5510000005','E','0005','05-NOV-95','05-NOV-95', 5,5);

COMMIT
/

/****************************************************************************
*  The function take BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/
CREATE OR REPLACE PROCEDURE read_cus 
 ( v_pagerid  IN     customer.pagerid%TYPE,
   v_rtn      OUT    varchar2)
IS 
   cursor custcur (pag_id varchar2) is
          select STATUS,PASSWORD,SER_DATE,LIC_DATE,BALANCE1,BALANCE2
   from customer 
   where pagerid = pag_id;
  v_status customer.pagerid%TYPE;
  v_pwd    customer.password%TYPE;
  v_ser    customer.ser_date%TYPE;
  v_lic    customer.lic_date%TYPE;
  v_bal1   customer.balance1%TYPE;
  v_bal2   customer.balance2%TYPE;
BEGIN
    open custcur (v_pagerid);
    fetch custcur into v_status, v_pwd, v_ser, v_lic, v_bal1, v_bal2;
    if custcur%found then
       v_rtn := '0'|| substr(v_status,1,1)||substr(v_pwd,1,4)||to_char(v_ser, 'YYMMDD')||to_char(v_lic,'YYMMDD') || to_char(v_bal1, '999999') || to_char(v_bal2, '999999');
    else
       v_rtn := '1                              ';
    end if;
    close custcur;
END read_cus;   
/
