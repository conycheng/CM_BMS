-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_smsc_open_gsm
(
atradeid    IN    VARCHAR2,
aotradeid    IN    VARCHAR2,
atran_type    IN    VARCHAR2,
atran_site    IN    VARCHAR2,
agsm_no        IN    VARCHAR2,
apgno        IN    VARCHAR2,
aogsm_no    IN    VARCHAR2,
aopgno        IN    VARCHAR2,
astatus        IN    VARCHAR2,
atran_date    IN    VARCHAR2,
oresult        OUT    VARCHAR2
)IS
s_stnid        varchar2(10);
cstn_id        varchar2(4);
npage_no    number(7);
sGsmno        varchar2(15);
nCount        number(2);
nSeq        number(8);
sCust_id    varchar2(12);
sTransite    varchar2(3);
dOpendate    date;
sTranid        varchar2(10);
sStatus        varchar2(1);
nrespcode        NUMBER;
sresptext       VARCHAR2(100);
soGsmno        varchar2(15);
costn_id    varchar2(4);
nopage_no    number(7);
CURSOR c_stnid(vstnid VARCHAR2) IS
  SELECT STN_ID FROM STN
  WHERE INSTR(vstnid, LTRIM(RTRIM(tel_no))) = 1 order by stn_id;  --kevin+ order by for fetch "H" 01/8/21
BEGIN
  s_stnid := substr(apgno,1,Instr(apgno,'-')-1);
  npage_no := TO_NUMBER(Rtrim(Ltrim(substr(apgno,Instr(apgno,'-')+1))));
  sTransite :=Rtrim(Ltrim(atran_site));
  dOpendate := TO_DATE(atran_date,'yyyymmddhh24miss');
  OPEN c_stnid(s_stnid);
  FETCH c_stnid INTO cstn_id;
  CLOSE c_stnid;
  If (cstn_id is null) OR cstn_id='' Then
    oresult := '01';
    UPDATE smsc_yd_data SET cflag='01' WHERE tradeid=atradeid;
    COMMIT;
    return;
  End If;
  sGsmno := RTRIM(LTRIM(agsm_no));
  INSERT INTO smsc_yd_data(tradeid,otradeid,tran_type,tran_site,
  gsm_no,ogsm_no,pgno,opgno,status,tran_date)
  VALUES(atradeid,aotradeid,atran_type,sTransite,agsm_no,aogsm_no,
    apgno,aopgno,astatus,atran_date);
  COMMIT;
  If atran_type='101' Then        --申请开户
    SELECT count(*) INTO nCount FROM page_num
    WHERE stn_id=cstn_id AND page_no=npage_no;
    If nCount=0 Then
      oresult := '01';            --传呼号不存在
      UPDATE smsc_yd_data SET cflag='01' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT count(*) INTO nCount FROM page_num
    WHERE stn_id=cstn_id AND page_no=npage_no AND status='A';
    If nCount=0 Then
      oresult := '02';            --传呼号不可用
      UPDATE smsc_yd_data SET cflag='02' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT count(*) INTO nCount FROM smsc_cust
    WHERE gsm_no=sGsmno;
    If nCount>0 Then
      oresult := '05';        --该手机已经开通此业务
      UPDATE smsc_yd_data SET cflag='05' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT seq_smsc_custid.nextval INTO nSeq FROM DUAL;
    sCust_id := 'YD'||LPAD(sTransite,3,'0')||LPAD(TO_CHAR(nSeq),7,'0');
    INSERT INTO smsc_cust
   (cust_id,gsm_no,gsm_type,stn_id,page_no,status,repl_pass,com_id,
   cust_type,name,open_date,due_date,call_word,repl_word,cflag) VALUES
   (sCust_id,sGsmno,'C',cstn_id,npage_no,'A','8888',sTransite,'N',null,
    dOpendate,null,'您好','您好','Y');
    SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
    sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
    INSERT INTO smsc_tran (smsc_tran_id,cust_id,gsm_no,
     tran_type,tran_date,tran_site,opr,flag,open_date)
    VALUES (sTranid,sCust_id,sGsmno,'01',sysdate,sTransite,'YDJ',
     'E',dOpendate);
    UPDATE page_num SET status='E' WHERE stn_id=cstn_id AND page_no=npage_no;
    COMMIT;
    sp_smsc_write_silent(cstn_id,to_char(npage_no),'BMS','N',nrespcode,sresptext);
    IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=sTranid;
     COMMIT;
    END IF;
  ElsIf atran_type='103' Then        --销户
    SELECT count(*) INTO nCount FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    IF nCount=0 Then
      oresult := '03';
      UPDATE smsc_yd_data SET cflag='03' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT cust_id INTO sCust_id FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    SP_POST_DELETE(cstn_id,npage_no,'YD',nrespcode,sresptext);
    INSERT INTO old_smsc_cust (cust_id,name,gsm_no,gsm_type,
     stn_id,page_no,com_id,open_date,due_date,over_date)
    SELECT cust_id,name,gsm_no,gsm_type,stn_id,page_no,com_id,
      open_date,due_date,sysdate
    FROM smsc_cust WHERE cust_id=sCust_id;
/*没必要
    SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
    sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
    INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
    VALUES (sTranid,sCust_id,sGsmno,'08',sysdate,sTransite,'BMS','Y',dOpendate);
*/
    DELETE FROM smsc_cust WHERE cust_id=sCust_id;
    UPDATE page_num SET status='A' WHERE stn_id=cstn_id AND page_no=npage_no;
    COMMIT;
  ElsIf atran_type='104' Then        --暂停服务
    SELECT count(*) INTO nCount FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    IF nCount=0 Then
      oresult := '03';
      UPDATE smsc_yd_data SET cflag='03' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT cust_id,status INTO sCust_id,sStatus FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    If sStatus<>'A' Then
      oresult := '00';
      UPDATE smsc_yd_data SET cflag='x' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
   UPDATE smsc_cust SET status='S' WHERE cust_id=sCust_id;
   SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
   sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(sTranid,sCust_id,sGsmno,'04',sysdate,sTransite,'YDJ','E',dOpendate);
   COMMIT;
   sp_post_modify(cstn_id,npage_no,'S','L','WAIT',nrespcode,sresptext);
   IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=sTranid;
     COMMIT;
   End If;
  ElsIf atran_type='105' Then        --重开服务
    SELECT count(*) INTO nCount FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    IF nCount=0 Then
      oresult := '03';
      UPDATE smsc_yd_data SET cflag='03' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT cust_id,status INTO sCust_id,sStatus FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=sGsmno;
    If sStatus='A' Then
      oresult := '00';
      UPDATE smsc_yd_data SET cflag='x' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    UPDATE smsc_cust SET status='A' WHERE cust_id=sCust_id;
   SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
   sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(sTranid,sCust_id,sGsmno,'05',sysdate,sTransite,'YDJ','E',dOpendate);
   COMMIT;
   sp_post_modify(cstn_id,npage_no,'S','A','WAIT',nrespcode,sresptext);
   IF nrespcode=0 Then
    UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=sTranid;
    COMMIT;
   END IF;
  ElsIf atran_type='106' Then        --改手机号码
    soGsmno := aogsm_no;
    SELECT count(*) INTO nCount FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=soGsmno;
    IF nCount=0 Then
      oresult := '03';
      UPDATE smsc_yd_data SET cflag='03' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT cust_id,status INTO sCust_id,sStatus FROM smsc_cust
    WHERE stn_id=cstn_id AND page_no=npage_no AND gsm_no=soGsmno;
    If sStatus<>'A' Then
      oresult := '04';
      UPDATE smsc_yd_data SET cflag='04' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
   UPDATE smsc_cust SET gsm_no=sGsmno WHERE cust_id=sCust_id;
   SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
   sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(sTranid,sCust_id,sGsmno,'09',sysdate,sTransite,'YDJ','E',dOpendate);
   COMMIT;
   sp_smsc_write_silent(cstn_id,to_char(npage_no),'BMS','N',nrespcode,sresptext);
   IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=sTranid;
     COMMIT;
   END IF;
  ElsIf atran_type='107' Then        --改传呼号码
   s_stnid := substr(aopgno,1,Instr(aopgno,'-')-1);
   OPEN c_stnid(s_stnid);
   FETCH c_stnid INTO costn_id;
   CLOSE c_stnid;
   If (cstn_id is null) OR cstn_id='' Then
    oresult := '01';
    UPDATE smsc_yd_data SET cflag='01' WHERE tradeid=atradeid;
    COMMIT;
    return;
   End If;
   nopage_no := TO_NUMBER(Rtrim(Ltrim(substr(aopgno,Instr(aopgno,'-')+1))));
   SELECT count(*) INTO nCount FROM smsc_cust
    WHERE stn_id=costn_id AND page_no=nopage_no AND gsm_no=sGsmno;
    IF nCount=0 Then
      oresult := '01';
      UPDATE smsc_yd_data SET cflag='01' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
    SELECT cust_id,status INTO sCust_id,sStatus FROM smsc_cust
    WHERE stn_id=costn_id AND page_no=nopage_no AND gsm_no=sGsmno;
    If sStatus<>'A' Then
      oresult := '04';
      UPDATE smsc_yd_data SET cflag='04' WHERE tradeid=atradeid;
      COMMIT;
      return;
    End If;
   UPDATE smsc_cust SET stn_id=cstn_id,page_no=npage_no
   WHERE cust_id=sCust_id;
   UPDATE page_num SET status='A' WHERE stn_id=costn_id AND page_no=nopage_no;
   UPDATE page_num SET status='E' WHERE stn_id=cstn_id AND page_no=npage_no;
   SELECT seq_smsc_tranid.nextval INTO nSeq FROM DUAL;
   sTranid := 'XM'||LPAD(TO_CHAR(nSeq),8,'0');
   INSERT INTO smsc_tran
    (smsc_tran_id,cust_id,gsm_no,tran_type,tran_date,tran_site,opr,flag,open_date)
   VALUES(sTranid,sCust_id,sGsmno,'03',sysdate,sTransite,'YDJ','E',dOpendate);
   COMMIT;
   SP_POST_DELETE(costn_id,nopage_no,'YD',nrespcode,sresptext);
   sp_smsc_write_silent(cstn_id,to_char(npage_no),'BMS','N',nrespcode,sresptext);
   IF nrespcode=0 Then
     UPDATE smsc_tran SET flag='Y' WHERE smsc_tran_id=sTranid;
     COMMIT;
   END IF;
  Else
    oresult := '06';
    UPDATE smsc_yd_data SET cflag='06' WHERE tradeid=atradeid;
    commit;
    return;
  End If;
  oresult := '00';
  UPDATE smsc_yd_data SET cflag='00' WHERE tradeid=atradeid;
  commit;
EXCEPTION
 WHEN OTHERS THEN
   rollback;
   oresult := '10';
END;


