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
  cursor stn_cur (c_pagerid varchar2) is
	select stn_id,bms_code,tel_no
	from stn
	where instr(c_pagerid,ltrim(rtrim(tel_no)),1,1) = 1;
  cursor cust_cur (c_stn_id varchar2, c_page_no number) is
	select cust_id,status,repl_pass
	from pag_ser_det
	where stn_id = c_stn_id and page_no = c_page_no;
  cursor rtn_cur (v_cust_id varchar2) is
	select 	g.due_date,c.clubcard_no,
		ps.lic_date,ps.roam_balance
	from 	gen_ser g,cust c,pag_ser ps
	where	g.cust_id = v_cust_id
		and c.cust_id = v_cust_id
		and ps.cust_id = v_cust_id; 
  v_stn_id	stn.stn_id%TYPE;
  r_stn_id	stn.stn_id%TYPE;
  v_bms_code	stn.bms_code%TYPE;
  v_tel_no	stn.tel_no%TYPE;
  v_stn_type	stn.stn_type%TYPE;
  v_len		stn.len%TYPE;
  v_page_no	pag_ser_det.page_no%TYPE;
  v_pwd		pag_ser_det.repl_pass%TYPE;
  v_cust_id	pag_ser_det.cust_id%TYPE;
  v_card_id	cust.clubcard_no%TYPE;
  v_status	varchar2(1);
  v_ser    	date;
  v_lic    	date;
  v_roam_bal	pag_ser.roam_balance%TYPE;
  in_pagerid	varchar2(15);
  rtn_code	number:=1;
BEGIN
    in_pagerid := ltrim(rtrim(v_pagerid));
    open stn_cur (in_pagerid);
    loop
    	fetch stn_cur into v_stn_id,v_bms_code,v_tel_no;
	exit when stn_cur%NOTFOUND;

	dbms_output.put_line('station table OK.');
	r_stn_id := v_stn_id;
	v_tel_no := ltrim(rtrim(v_tel_no));
	if length(rtrim(substr(in_pagerid,length(v_tel_no)+1)))>7 then
           exit;
        end if;
	v_page_no := rtrim(substr(in_pagerid,length(v_tel_no)+1));

--	for stations with telephone # '9902', need another conversion 
	select stn_type,len into v_stn_type,v_len
	from stn where stn_id=v_stn_id;
	if v_stn_type = 'V' then
		v_stn_id := v_stn_id || substr(v_page_no,1,v_len);
	/*
	for future use (remote access...)
	we need BMS_CODE to decide which tables should be accessd,
	so the v_stn_id is very useful.
		select bms_code into v_bms_code from stn
		where stn_id = v_stn_id;
	*/
	end if;

	/* Here we presume GZDBS to be accessd, for future use we should
	   access databases depends on the BMS_CODE got above.
	   Pay attention to r_stn_id used here. stn_id in each tables
	   is in format of 'A' not 'Axx'. 'Axx' is only used to get BMS_CODE
	   in table STN.     */ 

	open cust_cur (r_stn_id,v_page_no);
	fetch cust_cur into v_cust_id,v_status,v_pwd;
	exit when cust_cur%NOTFOUND;

	dbms_output.put_line('cust table OK.');
	if v_pwd is NULL then v_pwd := '    ';
	else v_pwd := rpad(v_pwd,4,' ');
	end if;

	open rtn_cur (v_cust_id);
	fetch rtn_cur into v_ser,v_card_id,v_lic,v_roam_bal;
	exit when rtn_cur%NOTFOUND;
	dbms_output.put_line('OK....');

	rtn_code := 0;
	exit;   	/* unless there are same telephone # for stations
			in various cities.   */
    end loop; 
    if length(v_card_id)<9 then
       v_card_id := '         ';
    end if;
    if rtn_code = 0 then
	v_rtn := '0'||substr(v_status,1,1)||substr(v_pwd,1,4)||v_cust_id
	||nvl(v_card_id,'         ')||nvl(to_char(v_ser,'YYMMDD'),'      ')		||nvl(to_char(v_lic,'YYMMDD'),'      ')
	||substr(to_char(v_roam_bal,'999999'),2,6);
    else 
        v_rtn := '1                                        ';
    end if;

    close stn_cur;
END read_cus;
/
