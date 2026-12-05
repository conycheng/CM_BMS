-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*
CREATE TABLE smsc_tran_log(
	log_date	date,
	tran_type	varchar2(2),
	com_id		varchar2(8),
	gsm_no		varchar2(11),
	pgno		varchar2(20),
	passwd		varchar2(6),
	ogsm_no		varchar2(11),
	opgno		varchar2(20),
	uname		varchar2(20),
	flag		varchar2(1),
	tran_date	date,
	stop_date	date,
	respcode	number(5))
*/
/*******************************************
Open GLOBAL CALL 
CREATED BY Windy 2001.04.18
********************************************/
CREATE OR REPLACE PROCEDURE sp_smsc_open(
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
a_pass		IN	VARCHAR2
)IS

ccust_id	varchar2(12);
n_seq		number(8);
s_stnid		varchar2(10);
cstn_id		varchar2(4);
npage_no	number(7);
os_stnid	varchar2(10);
ocstn_id	varchar2(4);
onpage_no	number(7);
d_opendate	date;
d_duedate	date;
c_callw		varchar2(40);
c_replw		varchar2(40);
ctran_id	varchar2(10);
nrespcode	number(5);
cresptxt	varchar2(100);
cuflag		varchar2(1);

BEGIN
  s_stnid := substr(apgno,1,Instr(apgno,'-')-1);
  npage_no := TO_NUMBER(substr(apgno,Instr(apgno,'-')+1));
  SELECT stn_id INTO cstn_id FROM smsc_stn WHERE tel_no=s_stnid;
  
  d_opendate := TO_DATE(atran_date,'yyyymmddhh24miss');
  d_duedate := TO_DATE(as_date,'yyyymmddhh24miss');
  -- Get tran id
  SELECT seq_smsc_tranid.nextval INTO n_seq FROM DUAL;
  ctran_id := 'SZ'||LPAD(TO_CHAR(n_seq),8,'0');
  
  IF atran_type='au' Then
   SELECT seq_smsc_custid.nextval INTO n_seq FROM DUAL;
   ccust_id := SUBSTR(acom_id,1,5) || LPAD(TO_CHAR(n_seq),7,'0');
  
   c_callw := 'ฤ๚บร';
   c_replw := 'ฤ๚บร';
   INSERT INTO smsc_cust 
   (cust_id,gsm_no,gsm_type,stn_id,page_no,repl_pass,com_id,cust_type,name,
    open_date,due_date,call_word,repl_word,cflag)  VALUES
   (ccust_id,agsm_no,'C',cstn_id,npage_no,a_pass,acom_id,'N',auname,
    d_opendate,d_duedate,c_callw,c_replw,auflag);
  
   INSERT INTO smsc_tran (
   smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES (ctran_id,ccust_id,agsm_no,'01',sysdate,'YD','BMS',null,d_opendate);
   
   UPDATE page_num SET status='E' WHERE stn_id=cstn_id AND page_no=npage_no;
   COMMIT;
   If auflag <> 'O' Then
    sp_smsc_write(cstn_id,npage_no,'YD',nrespcode,cresptxt);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
    Else
     UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
    END IF;
    COMMIT;
   End If;
   
  ElsIf atran_type='du' Then
    SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=agsm_no;
      
    INSERT INTO old_smsc_cust 
    (cust_id,name,gsm_no,gsm_type,stn_id,page_no,com_id,open_date,due_date)
    SELECT cust_id,name,gsm_no,gsm_type,stn_id,page_no,com_id,open_date,due_date
    FROM smsc_cust WHERE cust_id=ccust_id;
    
    INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
    VALUES (ctran_id,ccust_id,agsm_no,'08',sysdate,'YD','BMS',null,d_opendate);

    DELETE FROM smsc_cust WHERE cust_id=ccust_id;
    UPDATE page_num SET status='B' WHERE stn_id=cstn_id AND page_no=npage_no;
    
    COMMIT;
    UPDATE old_smsc_cust SET over_date=sysdate WHERE cust_id=ccust_id;
    COMMIT;
    If cuflag<>'O' Then
      SP_POST_DELETE(cstn_id,npage_no,'YD',nrespcode,cresptxt);
      IF nrespcode=0 Then
       UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
      Else
       UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
      END IF;
      COMMIT;
    End If;
  ElsIf atran_type='ms' Then
   SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=agsm_no;
   UPDATE smsc_cust SET status='S' WHERE cust_id=ccust_id;
   
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(ctran_id,ccust_id,agsm_no,'04',sysdate,'YD','BMS',NULL,d_opendate);
   COMMIT;
   If cuflag<>'O' Then
     SP_POST_MODIFY(cstn_id,npage_no,'S','L','YD',nrespcode,cresptxt);
     IF nrespcode=0 Then
       UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
     Else
       UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
     END IF;
     COMMIT;
   End If;
   
  ElsIf atran_type='mr' Then
   SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=agsm_no;
   UPDATE smsc_cust SET status='A' WHERE cust_id=ccust_id;
   
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(ctran_id,ccust_id,agsm_no,'05',sysdate,'YD','BMS',NULL,d_opendate);
   COMMIT;
   If cuflag <> 'O' Then
    SP_POST_MODIFY(cstn_id,npage_no,'S','A','YD',nrespcode,cresptxt);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
    Else
     UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
    END IF;
    COMMIT;
   End If;
   
  ElsIf atran_type='mu' Then
   SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=agsm_no;
   UPDATE smsc_cust SET name=auname WHERE cust_id=ccust_id;
   COMMIT;
   If cuflag <> 'O' Then
    sp_smsc_write_silent(cstn_id,npage_no,'YD',nrespcode,cresptxt);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
    Else
     UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
    END IF;
    COMMIT;
   End If;
  ElsIf atran_type='cg' Then
   SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=aogsm_no;
   UPDATE smsc_cust SET gsm_no=agsm_no WHERE cust_id=ccust_id;
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(ctran_id,ccust_id,agsm_no,'09',sysdate,'YD','BMS',NULL,d_opendate);
   COMMIT;
   If cuflag <> 'O' Then
    sp_smsc_write_silent(cstn_id,npage_no,'YD',nrespcode,cresptxt);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
    Else
     UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
    END IF;
    COMMIT;
   End If;
   
  ElsIf atran_type='cp' Then
   os_stnid := substr(aopgno,1,Instr(aopgno,'-')-1);
   onpage_no := TO_NUMBER(substr(aopgno,Instr(aopgno,'-')+1));
   SELECT stn_id INTO ocstn_id FROM smsc_stn WHERE tel_no=os_stnid;
   SELECT cust_id,cflag INTO ccust_id,cuflag FROM smsc_cust 
     WHERE stn_id=ocstn_id AND page_no=onpage_no AND gsm_no=agsm_no;
   If auflag <> 'O' Then
     SP_POST_DELETE(ocstn_id,onpage_no,'YD',nrespcode,cresptxt);
   End If;
   
   UPDATE smsc_cust SET stn_id=cstn_id,page_no=npage_no,cflag=auflag
    WHERE cust_id=ccust_id;
  
   UPDATE page_num SET status='B' WHERE stn_id=os_stnid AND page_no=onpage_no;
   UPDATE page_num SET status='E' WHERE stn_id=s_stnid AND page_no=npage_no;
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(ctran_id,ccust_id,agsm_no,'03',sysdate,'YD','BMS',NULL,d_opendate);
   COMMIT;
   If auflag <> 'O' Then
    sp_smsc_write_silent(cstn_id,npage_no,'YD',nrespcode,cresptxt);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=ctran_id;
    Else
     UPDATE smsc_tran SET flag='N' WHERE smsc_tran_id=ctran_id;
    END IF;
    COMMIT;
   End If;
   
  End If;
  
EXCEPTION
 WHEN OTHERS THEN
   rollback;
   INSERT INTO smsc_tran_log(log_date,tran_type,com_id,gsm_no,pgno,passwd,ogsm_no,
    opgno,uname,flag,tran_date,stop_date,respcode) VALUES
    (sysdate,atran_type,acom_id,agsm_no,apgno,a_pass,agsm_no,aopgno,auname,auflag,
    atran_date,as_date,nrespcode);
   COMMIT;
END;
/
