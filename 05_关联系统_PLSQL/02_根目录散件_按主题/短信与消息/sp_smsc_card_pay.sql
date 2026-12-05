-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*******************************************
* 手机传呼预付费卡缴费
* Create by WINDY 2001.06.20
********************************************/
CREATE OR REPLACE PROCEDURE sp_smsc_card_pay(
	in_pgno		IN	varchar2,
	in_cardid	IN	varchar2,
	in_pass		IN	varchar2,
	ou_result	OUT	varchar2,
	ou_text		OUT	varchar2
) AS
v_pgno		number(7);
v_stnid		varchar2(4);
v_cardid	varchar2(10);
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
v_newdate	date;
v_content       varchar2(100);
v_gsmno		varchar2(11);
v_cflag         varchar2(1);

CURSOR c_card IS 
  SELECT passwd,term_date,status,lifetime,card_amount,card_disc
  FROM smsc_cards WHERE card_id=v_cardid;
  
BEGIN
  v_cardid := in_cardid;
  v_pgno := to_number(in_pgno);
  OPEN c_card;
  FETCH c_card INTO v_pass,v_termdate,v_status,v_life,v_amount,v_disc;
  CLOSE c_card;
  If v_pass IS NULL THEN
     ou_result := '202';
     ou_text := '您输入的卡号不能在本地使用';
     return;
  END IF;
  IF v_pass<>in_pass THEN
     ou_result := '201';
     ou_text := '卡号与密码不符';
     return;
  END IF;
  IF v_termdate<sysdate Then
     ou_result := '203';
     ou_text := '卡已过期';
     return;
  END IF;
  IF v_status<>'A' Then
     ou_result := '204';
     ou_text := '该卡已经被使用';
     return;
  END IF;
  SELECT COUNT(*) INTO v_count FROM smsc_cust 
  WHERE page_no=v_pgno;
  If v_count=0 Then
    ou_result := '205';
    ou_text := '无此传呼号';
    return;
  END IF;
  --kevin+ 2001.6.26
  select cflag into v_cflag from smsc_cust 
  where page_no=v_pgno;
  if v_cflag<>'2' then
     ou_result :='207';
     ou_text :='该用户不是预付费卡用户';
     return;
  end if;
     --end+
  IF v_count>1 Then
    ou_result := '205';
    ou_text := '其它错误';
    return;
  END IF;
  SELECT cust_id,status,due_date,gsm_type,stn_id,gsm_no
  INTO v_custid,v_status,v_duedate,v_gsmtype,v_stnid,v_gsmno
  FROM smsc_cust WHERE page_no=v_pgno;
  If v_status='A' Then
     v_newdate := ADD_MONTHS(v_duedate,v_life);
  Else
     v_newdate := ADD_MONTHS(sysdate,v_life);
  END IF;
  
  UPDATE smsc_cards SET status='E',open_date=sysdate
  WHERE card_id=v_cardid;

  UPDATE smsc_cust SET status='A',due_date=v_newdate
  WHERE page_no=v_pgno;
  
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
      amount,disc_man)
    VALUES(v_payid,'X2',v_amount,v_amount-v_fee,v_fee,'16');
  END IF;
  
  SELECT seq_smsc_tranid.nextval INTO v_seq from DUAL;
  v_tranid := 'CD'||LPAD(to_char(v_seq),8,'0');
  INSERT INTO smsc_tran (smsc_tran_id,cust_id,gsm_no,tran_type,
    tran_date,tran_site,opr,flag,open_date,pay_tran_id,receipt)
  VALUES (v_tranid,v_custid,v_gsmno,'02',sysdate,'TEL','TEL','Y',
    sysdate,v_payid,in_cardid);
  
  COMMIT;
  
  IF v_status<>'A' Then
     sp_post_modify(v_stnid,v_pgno,'S','A','TEL',v_code,v_text);
     If v_code<>0 Then
       UPDATE smsc_tran SET flag='E' WHERE smsc_tran_id=v_tranid;
       COMMIT;
     END IF;
  END IF;
  IF v_gsmtype='C' THEN
    v_content := '缴费成功,您的台费到期日为:'||to_char(v_newdate,'yyyy')||
    '年'||to_char(v_newdate,'mm')||'月'||to_char(v_newdate,'dd')||
    '日,如有疑问请致电润迅客服热线：9580395800';
  Else
    v_content := to_char(v_newdate,'yyyymmdd');
  END IF; 
  sp_post_page(v_stnid, TO_CHAR(v_pgno), v_content,
         'N', 'N', 'A', 'BMS', v_code, v_text);
  ou_result := '206*'||to_char(v_newdate,'yyyymmdd');         
  ou_text := '正常交费';
  
EXCEPTION
  WHEN OTHERS THEN
    ou_result := '205';
    ou_text := SQLERRM;
    rollback;
END sp_smsc_card_pay;
/
