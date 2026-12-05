-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_ay
(
 --客户终端号码
 in_gsm_no          in		varchar2,
 --客户接入号码
 in_dst_no          in		varchar2,
 --客户输入操作码
 in_act_code        in		varchar2,
 --客户输出操作码
 out_resp_code	    out		varchar2
 )

is
  ls_gsm_no        	varchar2(21);
  ls_dst_no      	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_resp_code varchar2(200);

begin

  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  ls_dst_no   :=ltrim(rtrim(in_dst_no));
  Insert into mlogic_mot_log
  (sid,
  gsm_no,
  mo_flag,
  service_type,
  msg_type,
  content,
  port_id,
  tran_date,
  memo)
  Values
  (m_motsid_seq.nextval,
  ls_gsm_no,
  '2',
  'PSW',
  '01',
  ls_out_act_code,
  ls_dst_no,
  SYSDATE,
  NULL);
  COMMIT;
  
  if substr(ls_out_act_code,1,2) = 'TT' then
    sp_ay_tt(in_gsm_no,in_dst_no,in_act_code,out_resp_code);
  elsif substr(ls_out_act_code,1,3) = 'NEW' 
    or substr(ls_out_act_code,1,4) = 'QNEW' 
    or ls_out_act_code = '00000' then  
    sp_ay_news(in_gsm_no,in_dst_no,in_act_code,out_resp_code);    
  end if;
end ;
/
