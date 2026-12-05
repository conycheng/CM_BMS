-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_xq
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
--发XQ至09580501,09580502,8018501....两性
--in_act_code代表信息来源
--XQ-主动上行;N-嘉士伯欧洲杯短信竞猜;M-英超有奖问答;'XQF','XQZ','XQX','XQR','XQA','XQB','XQW','XQY'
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
  ls_resp_code varchar2(200);
  m_cust   mlogic_xq_cust%rowtype;
  m_xq_type mlogic_xq_type%rowtype;
  m_xq_temp mlogic_xq_temp%rowtype;
  ls_smscenterid varchar2(21);
  ln_seq_no number(3);
  ln_daily_no number(2);
  ld_sysdate date:= sysdate;
  ls_xq_type varchar2(4);
  ls_xq_name varchar2(20);
  ls_xq_type_new varchar2(4);
  ls_xq_name_new varchar2(20);
  ls_xq_intro varchar2(50);
  ls_xq_intro_new varchar2(50);
  ln_temp number(4);
  exception1 exception;
   
procedure get_belong
(in_gsm_no in varchar2,
 out_access_no out varchar2)
is
begin
  if substr(in_gsm_no,1,3) in ('130','131','132','133') then
    out_access_no := '8018';
  else
    out_access_no := '09580';
  end if;
end;
procedure get_xq_name
(in_xq_type in varchar2,
 out_xq_name out varchar2,
 out_xq_intro out varchar2)
is
begin
  select xq_name,xq_intro into out_xq_name,out_xq_intro from mlogic_xq_type
    where xq_type = in_xq_type;
end;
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
  NULL);
  COMMIT;
  
  if ls_out_act_code = '00000' or ls_out_act_code = '0000' 
    or (ls_out_act_code like 'QX%' and ls_out_act_code <> 'QXXQ')  then
    sp_mlogic_cancel_service(in_gsm_no,in_dst_no,in_act_code,out_resp_code);
    return;
  end if;
  
  if (substr(ls_gsm_no,1,3) in ('130','131','132','133')
      and ls_dst_no like '8018%')
    or (substr(ls_gsm_no,1,3) in ('134','135','136','137','138','139')
      and ls_dst_no like '09580%')  then
      null;
  else
    out_resp_code := 'ERROR1';
    return;
  end if;
  
  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;
  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
  end if;
  ls_xq_type := substr(ls_dst_no,-3);
  if ls_out_act_code in('XQ','N','M','XQF','XQZ','XQX','XQR','XQA','XQB','XQW',
    'XQY','XQC','84','XQL','XQS') then
    select * into m_xq_type from mlogic_xq_type where xq_type = ls_xq_type;
    if ls_out_act_code = 'XQ' then
      ls_temp := null;
    end if;
    if ls_out_act_code = 'N' then
      ls_temp := '短信点歌';
    end if;
    if ls_out_act_code = 'M' then
      ls_temp := '英超有奖问答';
    end if;
    if ls_out_act_code = 'XQF' then
      ls_temp := '法制报';
    end if;
    if ls_out_act_code = 'XQR' then
      ls_temp := '卖场屏幕广告';
    end if;
    if ls_out_act_code = 'XQX' then
      ls_temp := '新快报';
    end if;
    if ls_out_act_code = 'XQB' then
      ls_temp := '北行线';
    end if;
    if ls_out_act_code = 'XQA' then
      ls_temp := '宝安日报';
    end if;
    if ls_out_act_code = 'XQZ' then
      ls_temp := '折页';
    end if;
    if ls_out_act_code = 'XQW' then
      ls_temp := '中国游戏中心';
    end if;
    if ls_out_act_code = 'XQY' then
      ls_temp := '亚太经济时报';
    end if;
    if ls_out_act_code = 'XQC' then
      ls_temp := '中山国际网';
    end if;
    if ls_out_act_code = '84' then
      ls_temp := '巴士娱乐站';
    end if;
    if ls_out_act_code = 'XQL' then
      ls_temp := '爱屋网';
    end if;
    if ls_out_act_code = 'XQS' then
      ls_temp := '中山信息港';
    end if;
    
    begin
      select * into m_cust from mlogic_xq_cust  where gsm_no = ls_gsm_no
        and xq_type = ls_xq_type and status ='A';
    exception
      when others then
      begin
        insert into mlogic_xq_cust values(ls_gsm_no,ls_xq_type,0,ld_sysdate,0,ls_temp,'A');
      exception
        when others then
        update mlogic_xq_cust set status ='A' where gsm_no = ls_gsm_no
        and xq_type = ls_xq_type;
      end;
    end;
    if ( ls_dst_no in ('09580501','8018501','09580502','8018502') ) and 
       ( ls_out_act_code = '84' ) 
       then
       if ls_dst_no in ('09580501','8018501') then
          ls_out_content := '视联通巴士娱乐站欢迎您！这里的笑话18禁！把身份证现一下先。性趣笑话每天接收1~2条。0.5元/条。咨询95803322。发QXXQ取消。';    
       else
          ls_out_content := '视联通巴士娱乐站欢迎您！温馨提示：饭前便后要洗手。注：勿听笑话！恶心笑话每天接收1~2条。0.5元/条。咨询95803322。发QXXQ取消。'; 
       end if;   
    elsif ( ( ls_dst_no not in ('09580501','8018501','09580502','8018502') ) and 
       ( ls_out_act_code = '84' ) ) then
       ls_out_content := '用户输入错误:'||ls_out_act_code;
    else
        ls_out_content := m_xq_type.xq_intro||'欢迎使用'||m_xq_type.xq_name||'业务.每天接受'||to_char(m_xq_type.freq)||'条短信.资费'||to_char(to_number(m_xq_type.feevalue)/100,'0.9')||'元/条.咨询95803322.发QXXQ取消.';
    end if;    
    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
    ln_temp := 1;
    loop
      if ln_temp > m_xq_type.freq then
        exit;
      end if;
           begin
             select xq_detail into ls_out_content from mlogic_xq_detail
               where xq_type = ls_xq_type and seq_no = ln_temp;
           exception
             when others then
             ln_temp := 1;
           end;
--           update mlogic_xq_cust set seq_no = ln_temp,tran_date = ld_sysdate,
--             daily_no = ln_temp where gsm_no = ls_gsm_no and xq_type = ls_xq_type;
           update mlogic_xq_cust set seq_no = ln_temp,
             daily_no = ln_temp where gsm_no = ls_gsm_no and xq_type = ls_xq_type;
           select xq_detail into ls_out_content from mlogic_xq_detail
             where xq_type = ls_xq_type and seq_no = ln_temp;
           get_belong(ls_gsm_no,ls_dst_no);
           ls_smscenterid := ls_dst_no;
           ls_dst_no := ls_dst_no ||ls_xq_type;
/*           ls_servicetype := m_xq_type.service_id;
           ls_fee_type := '02';--按条计费
           ln_fee_code := to_number(m_xq_type.feevalue);
           ls_fee_user_type := '0';--对目的终端MSISDN计费*/
           
     if ls_smscenterid = '09580' then
        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'QTQTZX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
     else     
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
     end if;

           
           Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
           Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
           0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
           ln_temp := ln_temp +1;
    end loop;
    commit ;
    return;
  end if;
  if ls_out_act_code = 'QXXQ' then
     select * into m_cust from mlogic_xq_cust where gsm_no = ls_gsm_no
        and xq_type = ls_xq_type;
      get_xq_name(ls_xq_type,ls_xq_name,ls_xq_intro);
      begin
        select xq_type into ls_xq_type_new from mlogic_xq_type where xq_type not in
          (select xq_type from mlogic_xq_cust where gsm_no =ls_gsm_no) and rownum = 1;
      exception
        when others then
        ls_xq_type_new := ls_xq_type;
      end;
      get_xq_name(ls_xq_type_new,ls_xq_name_new,ls_xq_intro_new);
      delete from mlogic_xq_temp where gsm_no = ls_gsm_no;
      insert into mlogic_xq_temp values(ls_gsm_no,ls_xq_type,ls_xq_type_new);
      ls_out_content := '您确认要取消'||ls_xq_name||'业务吗?确认请发Y.发XQ至'||ls_smscenterid||ls_xq_type_new||',使用'||ls_xq_name_new||'业务-'||ls_xq_intro_new;
      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
  end if;
  if ls_out_act_code = 'Y' then
      select * into m_xq_temp from mlogic_xq_temp where gsm_no = ls_gsm_no;
--      delete from mlogic_xq_cust where gsm_no = ls_gsm_no and xq_type = m_xq_temp.qxxq_type;
      update mlogic_xq_cust set status ='S' where gsm_no = ls_gsm_no and xq_type = m_xq_temp.qxxq_type;
      get_xq_name(m_xq_temp.qxxq_type,ls_xq_name,ls_xq_intro);
      get_xq_name(m_xq_temp.new_xq_type,ls_xq_name_new,ls_xq_intro_new);
      ls_out_content := '您已取消'||ls_xq_name||'业务.您可以发XQ至'||ls_smscenterid||m_xq_temp.new_xq_type||',使用'||ls_xq_name_new||'业务-'||ls_xq_intro_new;
      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit;
      return;
  end if;
  raise exception1;
exception
  when others then
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
      ls_out_content := '用户输入错误:'||ls_out_act_code;
      rollback;
      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
end ;
/