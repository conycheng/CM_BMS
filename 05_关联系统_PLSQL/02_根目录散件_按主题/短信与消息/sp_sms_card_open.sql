-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_sms_card_open
(
	in_cardid	IN	varchar2,
	in_pass		IN	varchar2,
	in_gsmno	IN	varchar2,
	in_gsmtype	IN	varchar2,
	ou_result	OUT	varchar2,
	ou_text		OUT	varchar2
) AS
v_cardid	varchar2(10);
v_stnid		varchar2(4);
v_pgno		number(7);
v_pass		varchar2(8);
v_seq		number(10);
v_custid	varchar2(12);
v_termdate	date;
v_status	varchar2(1);
v_count		number(3);
v_life		number(2);
v_gsmtype	varchar2(1);
v_tranid	varchar2(10);
v_code		number(5);
v_text 		varchar2(600);
v_amount	number(7,2);
v_disc		number(6,2);
v_fee		number(6,2);
v_payid		varchar2(10);
v_duedate	date;
v_meg		varchar2(100);
v_content	varchar2(500);
v_discman	varchar2(20);
v_region	varchar2(6);
v_tone		varchar2(1);
v_tonetype	varchar2(1);
ntone		number(1);
CURSOR c_card IS
  SELECT stn_id,page_no,passwd,term_date,status,lifetime,nvl(card_amount,0),
   nvl(card_disc,0),card_site
  FROM smsc_cards WHERE card_id=v_cardid;
BEGIN
  v_cardid := in_cardid;
  OPEN c_card;
  FETCH c_card INTO v_stnid,v_pgno,v_pass,v_termdate,v_status,v_life,v_amount,v_disc,v_region;
  CLOSE c_card;
  IF v_stnid IS NULL THEN
     ou_result := '102';
     ou_text := '您输入的卡号不能在本地使用';
     return;
  END IF;
  IF v_pass<>in_pass THEN
     ou_result := '101';
     ou_text := '卡号与密码不符';
     return;
  END IF;
  IF v_termdate<sysdate Then
     ou_result := '103';
     ou_text := '卡已过期';
     return;
  END IF;
  IF v_status<>'A' Then
     ou_result := '104';
     ou_text := '该号码已开通';
     return;
  END IF;
  SELECT count(*) INTO v_count FROM smsc_cust
  WHERE (stn_id=v_stnid AND page_no=v_pgno);
  IF v_count>0 Then
     ou_result := '104';
     ou_text := '该传呼号码已开过，请重开';
     return;
  END IF;
  SELECT count(*) INTO v_count FROM smsc_cust
  WHERE gsm_no=in_gsmno;
  IF v_count>0 Then
     ou_result := '104';
     ou_text := '该手机号码已开过，请重输';
     return;
  END IF;
  If in_gsmtype='1' THen
    v_gsmtype := 'C';
  ElsIf in_gsmtype='2' Then
    v_gsmtype := 'E';
  Else
    ou_result := '105';
    ou_text := '其它错误';
    return;
  END IF;
  SELECT seq_smsc_custid.nextval INTO v_seq FROM dual;
  SELECT count(*) INTO v_count FROM bms_code WHERE bms_code=v_region;
  IF v_count>0 THEN
    v_custid := substr(v_region,1,2)||'TEL'||LPAD(to_char(v_seq),7,'0');
  ElSE
    v_custid := 'CDTEL'||LPAD(to_char(v_seq),7,'0');
  END IF;
  v_duedate := ADD_MONTHS(sysdate,v_life);
  INSERT INTO smsc_cust (cust_id,gsm_no,gsm_type,stn_id,page_no,
    status,repl_pass,com_id,cust_type,open_date,due_date,cert_no,cflag)
  VALUES(v_custid,in_gsmno,v_gsmtype,v_stnid,v_pgno,'A',SUBSTR(v_pass,5),
    v_region,'S1',sysdate,v_duedate,in_cardid,'2');
  UPDATE smsc_cards SET status='E',open_date=sysdate
  WHERE card_id=v_cardid;
  UPDATE page_num SET status='E'
  WHERE stn_id=v_stnid AND page_no=v_pgno;
  If v_disc>1 Then
    v_fee := v_amount - v_disc;
    v_discman := '16';
  ElsIf (v_disc=1 OR v_disc=0) Then
    v_fee := v_amount;
    v_discman := '';
  Else
    v_fee := v_amount * (1 - v_disc);
    v_discman := '16';
  END IF;
  IF v_amount >0 Then
    SELECT pay_tran_id_seq.nextval INTO v_seq FROM dual;
    v_payid := 'CD'||LPAD(TO_CHAR(v_seq),8,'0');
    INSERT INTO pay(pay_tran_id,cust_id,flag,tran_date,
     tran_site,opr,currency,pay_type1,amount1)
    VALUES(v_payid,v_custid,'L',sysdate,'TEL','TEL','R','C',v_fee);
    INSERT INTO pay_det(pay_tran_id,fee_type,orig_amount,pay_disc,
      amount,disc_man,start_date,end_date)
    VALUES(v_payid,'X1',v_amount,v_amount-v_fee,v_fee,v_discman,sysdate,v_duedate);
  END IF;
  SELECT seq_smsc_tranid.nextval INTO v_seq from DUAL;
  v_tranid := 'CD'||LPAD(to_char(v_seq),8,'0');
  INSERT INTO smsc_tran (smsc_tran_id,cust_id,gsm_no,tran_type,
    tran_date,tran_site,opr,flag,open_date,pay_tran_id,receipt)
  VALUES (v_tranid,v_custid,in_gsmno,'01',sysdate,'TEL','TEL','Y',
         sysdate,v_payid,in_cardid);
  COMMIT;
  sp_smsc_write_silent(v_stnid,v_pgno,'TEL','N',v_code,v_text);
  IF v_code = 0 Then
    If v_gsmtype='C' Then
      SELECT name_desc||parm_val INTO v_meg
       FROM sys_parm WHERE parm_name='SMSC_CARDS_TEL';
      v_content := '服务已开通，复台密码为:'||
      SUBSTR(v_pass,5)||',台费到期日:'||
      to_char(v_duedate,'yyyy')||'年'||to_char(v_duedate,'mm')||
       '月'||to_char(v_duedate,'dd')||'日,'||v_meg;
    Else
      v_content := to_char(v_duedate,'yyyymmdd')||'  '||SUBSTR(v_pass,5);
    END IF;
    v_tone := SUBSTR(in_gsmno,4,1);
    ntone := to_number(v_tone);
    if mod(ntone,4)='0' then
      v_tonetype := 'A';
    ElsIf mod(ntone,4)='1' Then
      v_tonetype := 'B';
    ElsIf mod(ntone,4)='2' Then
      v_tonetype := 'C';
    ElsIf mod(ntone,4)='3' Then
      v_tonetype := 'D';
    Else
      v_tonetype := 'A';
    End If;
    sp_post_page(v_stnid, to_char(v_pgno), v_content,
         'N', 'N', v_tonetype, 'BMS', v_code, v_text);
  ELSE
    UPDATE smsc_tran SET flag='E' WHERE smsc_tran_id=v_tranid;
    COMMIT;
  END IF;
  ou_result := '106*'||SUBSTR(v_pass,5)||'*'||to_char(v_duedate,'yyyymmdd');
  --ou_result := '106';
  ou_text := '正常开通';
EXCEPTION
  WHEN OTHERS THEN
     ou_result := '105';
     ou_text := SQLERRM;
     rollback;
END sp_smsc_card_open;
