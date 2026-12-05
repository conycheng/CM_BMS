-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*******************************************
Check data illegality of the GLOBAL CALL
CREATED BY Windy 2001.04.16
********************************************/
/* CREATE TABLE smsc_stn(
 	stn_id	varchar2(4),
 	tel_no	varchar2(8),
 	descript varchar2(20));
ALTER TABLE smsc_stn ADD (CONSTRAINT tel_no_pk PRIMARY KEY (tel_no)
	USING INDEX TABLESPACE indexes);
*/

CREATE OR REPLACE PROCEDURE sp_smsc_send_check(
atran_type	IN	VARCHAR2,
acom_id		IN	VARCHAR2,
agsm_no		IN	VARCHAR2,
apgno		IN	VARCHAR2,
aogsm_no	IN	VARCHAR2,
aopgno		IN	VARCHAR2,
auname		IN	VARCHAR2,
auflag		IN	VARCHAR2,
as_date		IN	VARCHAR2,
atran_date	IN	VARCHAR2,
d_result	OUT	VARCHAR2
)IS

s_stnid		varchar2(10);
s_pageno	varchar2(8);
s_stn		varchar2(4);
os_stnid	varchar2(4);
os_pageno	varchar2(8);
os_stn		varchar2(4);
l_count		number(4);
l_year		number(4);
l_mon		number(2);
l_day		number(2);
l_hour		number(2);
l_min		number(2);
l_sec		number(2);

BEGIN
  s_stnid := substr(apgno,1,Instr(apgno,'-')-1);
  s_pageno := substr(apgno,Instr(apgno,'-')+1);
  If Rtrim(as_date) <> '' Then
   l_year := to_number(substr(as_date,1,4));
   l_mon := to_number(substr(as_date,5,2));
   l_day := to_number(substr(as_date,7,2));
   If l_year<2000 OR (l_mon<1 OR l_mon>12) OR (l_day<1 OR l_day>31) Then
    d_result := '89';
    return;
   END IF;
  End If;
  
  l_year := to_number(substr(atran_date,1,4));
  l_mon := to_number(substr(atran_date,5,2));
  l_day := to_number(substr(atran_date,7,2));
  If l_year<2000 OR (l_mon<1 OR l_mon>12) OR (l_day<1 OR l_day>31) Then
    d_result := '89';
    return;
  END IF;
  l_hour := to_number(substr(atran_date,9,2));
  l_min := to_number(substr(atran_date,11,2));
  l_sec := to_number(substr(atran_date,13,2));
  If l_hour>24 OR l_min>60 OR l_sec>60 THEN
    d_result := '89';
    return;
  end if;
  SELECT COUNT(*) INTO l_count FROM smsc_stn WHERE tel_no=s_stnid;
  IF l_count=0 THEN
    d_result := '83';
    return;
  END IF;
  SELECT stn_id INTO s_stn FROM smsc_stn WHERE tel_no=s_stnid;
 
  SELECT count(*) INTO l_count FROM smsc_company WHERE com_id=acom_id;
  If l_count=0 Then
    d_result := '87';
    return;
  End If;
  If auflag<>'N' and auflag<>'O' Then
    d_result := '88';
    return;
  END IF;
  /*If auflag='N' Then
    SELECT count(*) INTO l_count FROM page_num 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND status='B';
    If l_count=0 Then
      d_result := '83';
      return;
    END IF;
  END IF;
*/
  If atran_type='au' Then
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE gsm_no=agsm_no AND stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) and status='A';
    IF l_count>0 Then
      d_result := '00';
      return;
    End If;
    SELECT count(*) INTO l_count FROM smsc_cust 
     WHERE gsm_no=agsm_no AND stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) and status='S';
    If l_count>0 Then
      d_result := '86';
      return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
     WHERE gsm_no=agsm_no;
    If l_count>0 Then
     d_result := '82';
     return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno);
    IF l_count>0 Then
      d_result := '85';
      return;
    END IF;
  Elsif atran_type='du' Then		--cancel service
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno);
    IF l_count=0 Then
      d_result := '83';
      return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no;
    If l_count=0 Then
      d_result := '83';
      return;
    END IF;
  ElsIf atran_type='ms' Then		--request stop
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no AND status='S';
    If l_count>0 Then
      d_result := '00';
      return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no;
    If l_count=0 Then
      d_result := '80';
      return;
    END IF;
  ElsIf atran_type='mr' then		--restore
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no AND status='A';
    If l_count>0 Then
      d_result := '00';
      return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no;
    If l_count=0 Then
      d_result := '80';
      return;
    END IF;
  ElsIf atran_type='mu' Then		-- Change name
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=agsm_no;
    If l_count=0 Then
      d_result := '80';
      return;
    END IF;
  ElsIf atran_type='cg' Then		--Change gsmno
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno) AND gsm_no=aogsm_no;
    If l_count=0 Then
      d_result := '81';
      return;
    END IF;
    SELECT count(*) INTO l_count FROM smsc_cust 
    WHERE gsm_no=agsm_no;
    If l_count>0 Then
      d_result := '82';
      return;
    END IF;
  ElsIf atran_type='cp' Then
dbms_output.put_line('ss');
    os_stnid := substr(aopgno,1,Instr(aopgno,'-')-1);
    os_pageno := substr(aopgno,Instr(aopgno,'-')+1);
    SELECT COUNT(*) INTO l_count FROM smsc_stn WHERE tel_no=os_stnid;
    IF l_count=0 THEN
      d_result := '84';
      return;
    END IF;
dbms_output.put_line(os_stnid||'-'||os_pageno);
   SELECT stn_id INTO os_stn FROM smsc_stn WHERE tel_no=os_stnid;
   SELECT count(*) INTO l_count FROM page_num 
   WHERE stn_id=os_stn AND page_no=TO_NUMBER(os_pageno);
   If l_count=0 Then
     d_result := '84';
     return;
   END IF;
   SELECT count(*) INTO l_count FROM smsc_cust
   WHERE stn_id=os_stn AND page_no=TO_NUMBER(os_pageno);
   IF l_count=0 Then
     d_result := '84';
     return;
   END IF;
   SELECT count(*) INTO l_count FROM smsc_cust
   WHERE stn_id=s_stn AND page_no=TO_NUMBER(s_pageno);
   If l_count>0 Then
     d_result := '85';
     return;
   END IF;
   If  LENGTH(RTRIM(aogsm_no))>0 THEN 	--Change GSM NO
     SELECT count(*) INTO l_count FROM smsc_cust
     WHERE gsm_no=agsm_no;
     If l_count>0 Then
       d_result := '82';
       return;
     END IF;
     SELECT count(*) INTO l_count FROM smsc_cust
     WHERE gsm_no=aogsm_no and stn_id=os_stn and page_no=TO_NUMBER(os_pageno);
     If l_count=0 Then
       d_result := '84';
       return;
     END IF;
   Else
     SELECT count(*) INTO l_count FROM smsc_cust
     WHERE gsm_no=agsm_no and stn_id=os_stn and page_no=TO_NUMBER(os_pageno);
     If l_count=0 Then
       d_result := '84';
       return;
     END IF;
   END IF;
 ELSE
   d_result := '86';
   return;

 END IF;
 d_result :='00';
EXCEPTION
  WHEN OTHERS THEN
    d_result := '99';
END;
/
