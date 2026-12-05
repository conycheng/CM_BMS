-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_111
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
--发送111,1-9到09580或8018

is
  ls_gsm_no        	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);

  ls_dst_no      	varchar2(21);

  ls_temp      varchar2(140);
  ls_temp_str	      varchar2(140);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);

  ls_smscenterid varchar2(21);

  ls_resp_code varchar2(200);

  ls_gsm_no_dst varchar2(15);
  ld_sys date := sysdate;

  ls_opr varchar2(5);
  ln_gsm_no_dst number(20);
  ls_gsm_no_dst_temp varchar2(15);
  ls_dst_no_temp   	varchar2(21);  

begin

  out_resp_code := 'OK';

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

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
  null);
  COMMIT;

  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;

  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
  end if;

         ls_fee_type := '01';--按条计费
         ln_fee_code := 0;--每条0.1元
         ls_servicetype := 'PSW';
         ls_fee_user_type := '0';--对目的终端MSISDN计费        

  if ls_out_act_code ='111' then
    ls_out_content := '润迅动彩时空：
1 第二身份
2 心理测试
3 性趣笑话
4 恶心笑话
5 泡妞秘籍
6 恋爱表白
7 美容养颜
8 青涩情色';
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
    return;
  elsif ls_out_act_code ='1' then
    if ls_smscenterid = '09580' then
      ls_dst_no_temp :='095800';
    else
      ls_dst_no_temp := '801800';
    end if;    
    sp_saloon(ls_gsm_no,ls_dst_no_temp,'100',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;
  elsif ls_out_act_code ='2' then
    if ls_smscenterid = '09580' then
      ls_dst_no_temp :='0958055';
    else
      ls_dst_no_temp := '801855';
    end if;    
    sp_xl(ls_gsm_no,ls_dst_no_temp,'XL',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;
  
  elsif ls_out_act_code ='3' then  
    if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580501';
    else
      ls_dst_no_temp := '8018501';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  
  elsif ls_out_act_code ='4' then  
      if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580502';
    else
      ls_dst_no_temp := '8018502';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  

  elsif ls_out_act_code ='5' then  
      if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580503';
    else
      ls_dst_no_temp := '8018503';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  

  elsif ls_out_act_code ='6' then  
      if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580504';
    else
      ls_dst_no_temp := '8018504';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  

  elsif ls_out_act_code ='7' then  
      if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580506';
    else
      ls_dst_no_temp := '8018506';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  

  elsif ls_out_act_code ='8' then  
      if ls_smscenterid = '09580' then
      ls_dst_no_temp :='09580509';
    else
      ls_dst_no_temp := '8018509';
    end if;    
    sp_xq(ls_gsm_no,ls_dst_no_temp,'XQ',ls_resp_code);
    out_resp_code := ls_resp_code;
    return;  
  end if;  
  commit;
end ;
/
