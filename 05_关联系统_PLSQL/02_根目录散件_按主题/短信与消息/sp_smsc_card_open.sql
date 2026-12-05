-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*******************************************
* 手机传呼预付费卡开户
* Create by WINDY 2001.06.20
********************************************/
CREATE OR REPLACE PROCEDURE sp_smsc_card_open(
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
v_content	varchar2(500);

CURSOR c_card IS 
  SELECT stn_id,page_no,passwd,term_date,status,lifetime,nvl(card_amount,0),nvl(card_disc,0)
  FROM smsc_cards WHERE card_id=v_cardid;
BEGIN
  v_cardid := in_cardid;
  OPEN c_card;
  FETCH c_card INTO v_stnid,v_pgno,v_pass,v_termdate,v_status,v_life,v_amount,v_disc;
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
  WHERE (stn_id=v_stnid AND page_no=v_pgno) OR gsm_no=in_gsmno;
  IF v_count>0 Then
     ou_result := '104';
     ou_text := '该号码已开通';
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
  v_custid := 'CDTEL'||LPAD(to_char(v_seq),7,'0');
  v_duedate := ADD_MONTHS(sysdate,v_life);
  INSERT INTO smsc_cust (cust_id,gsm_no,gsm_type,stn_id,
    page_no,status,repl_pass,cust_type,open_date,due_date,cert_no,cflag)
  VALUES(v_custid,in_gsmno,v_gsmtype,v_stnid,v_pgno,'A',SUBSTR(v_pass,5),
    'S1',sysdate,v_duedate,in_cardid,'2');
  
  UPDATE smsc_cards SET status='E',open_date=sysdate
  WHERE card_id=v_cardid;
  
  UPDATE page_num SET status='E' 
  WHERE stn_id=v_stnid AND page_no=v_pgno;
  
  If v_disc>1 Then
    v_fee := v_amount - v_disc;
  ElsIf v_disc=1 Then
    v_fee := v_amount;
  Else
    v_fee := v_amount * (1 - v_disc);
  END IF;
  
  IF v_amount >0 Then
    SELECT pay_tran_id_seq.nextval INTO v_seq FROM dual;
    v_payid := 'CD'||LPAD(TO_CHAR(v_seq),8,'0');
    
    INSERT INTO pay(pay_tran_id,cust_id,flag,tran_date,
     tran_site,opr,currency,pay_type1,amount1)
    VALUES(v_payid,v_custid,'L',sysdate,'TEL','TEL','R','C',v_fee);
    INSERT INTO pay_det(pay_tran_id,fee_type,orig_amount,pay_disc,
      amount,disc_man,start_date,end_date)
    VALUES(v_payid,'X1',v_amount,v_amount-v_fee,v_fee,'16',sysdate,v_duedate);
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
      v_content := '服务已开通，复台密码为:'||
      SUBSTR(v_pass,5)||',台费到期日:'||
      to_char(v_duedate,'yyyy')||'年'||to_char(v_duedate,'mm')||
       '月'||to_char(v_duedate,'dd')||
       '日,客服热线：9580395800';
    Else
      v_content := to_char(v_duedate,'yyyymmdd')||'  '||SUBSTR(v_pass,5);
    END IF; 
    sp_post_page(v_stnid, to_char(v_pgno), v_content,
         'N', 'N', 'A', 'BMS', v_code, v_text);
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
/
	
