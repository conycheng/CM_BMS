-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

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
          select STATUS,PASSWORD,SER_DATE,LIC_DATE,BALANCE1,BALANCE2
   from customer 
   where pagerid = pag_id;
  v_status customer.status%TYPE;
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
