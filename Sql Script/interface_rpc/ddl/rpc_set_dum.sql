-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/****************************************************************************
*  This function read related data from BMS tables according to the station
*  number and page number inputed
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/
CREATE OR REPLACE PROCEDURE read_cus 
 ( v_pagerid  IN     varchar2,
   v_rtn      OUT    varchar2)
IS 
  cursor stn_cur (v_pagerid varchar2) is
	select stn_id,bms_code,tel_no
	from stn
	where instr(v_pagerid,ltrim(rtrim(tel_no)),1,1) = 1;
  v_stn_id	stn.stn_id%TYPE;
  v_bms_code	stn.bms_code%TYPE;
  v_tel_no	stn.tel_no%TYPE;
  v_page_no	pag_ser_det.page_no%TYPE;
  v_pwd		pag_ser_det.repl_pass%TYPE;
  v_cust_id	pag_ser_det.cust_id%TYPE;
  v_card_id	cust.clubcard_no%TYPE;
  v_status	varchar2;

BEGIN
	v_rtn := 1;
END read_cus;
/
