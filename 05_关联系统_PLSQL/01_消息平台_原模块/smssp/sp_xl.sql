-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_xl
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

--发XL到0958055，801855
/*
新快报：X
北行线：B
折页：Z
宝安日报：A
法制报：F
卖场广告：R
中国游戏中心：W
亚太经济时报：Y
*/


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

  m_cust   mlogic_xl_cust%rowtype;

  ls_smscenterid varchar2(21);
  ln_seq_no number(3);
  ls_answer_flag varchar2(1);
  ls_content varchar2(200);

  ln_min_seq number(3);


begin

  out_resp_code := 'OK';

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


--  ls_smscenterid := ls_dst_no;
  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;

  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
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

  select min(seq_no) into ln_min_seq from mlogic_xl_question;

  if ls_out_act_code in ('XL','XLF','XLZ','XLX','XLR','XLA','XLB','XLW','XLY',
    'XLC','84','XQL','XQS') THEN
    begin
      select * into m_cust from mlogic_xl_cust where gsm_no = ls_gsm_no
        and access_no = ls_dst_no;
      ln_seq_no := m_cust.seq_no;
      ls_answer_flag := m_cust.answer_flag;
    exception
      when others then
      ln_seq_no := ln_min_seq;
      ls_answer_flag := 'N';

    if ls_out_act_code = 'XL' then
      ls_temp := null;
    end if;
    if ls_out_act_code = 'XLF' then
      ls_temp := '法制报';
    end if;
    if ls_out_act_code = 'XLR' then
      ls_temp := '卖场屏幕广告';
    end if;
    if ls_out_act_code = 'XLX' then
      ls_temp := '新快报';
    end if;
    if ls_out_act_code = 'XLB' then
      ls_temp := '北行线';
    end if;
    if ls_out_act_code = 'XLA' then
      ls_temp := '宝安日报';
    end if;
    if ls_out_act_code = 'XLZ' then
      ls_temp := '折页';
    end if;
    if ls_out_act_code = 'XLW' then
      ls_temp := '中国游戏中心';
    end if;
    if ls_out_act_code = 'XLY' then
      ls_temp := '亚太经济时报';
    end if;
    if ls_out_act_code = 'XLC' then
      ls_temp := '中山国际网';
    end if;
    if ls_out_act_code = '84' then
      ls_temp := '巴士娱乐站';
    end if;
    if ls_out_act_code = 'XLL' then
      ls_temp := '爱屋网';
    end if;
    if ls_out_act_code = 'XLS' then
      ls_temp := '中山信息港';
    end if;
    
    insert into mlogic_xl_cust values(ls_gsm_no,ls_dst_no,ln_seq_no,ls_answer_flag,sysdate,ls_temp);
    ls_out_content := '心理测试让你更了解你自己。你的性格特点、感情观、性爱关、社交能力......一一为你道破天机。接受短信0.5元/条。咨询95803322。';
  ls_fee_type := '01';
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
    end;
  end if;
  if ls_out_act_code in ('XL','XLF','XLZ','XLX','XLR','XLA','XLB','XLW','XLY','84',
    'XLC','XLL','XLS','N','R','Z') then --Z为上行报错激活
    select * into m_cust from mlogic_xl_cust where gsm_no = ls_gsm_no
      and access_no = ls_dst_no;
    ln_seq_no := m_cust.seq_no;
    ls_answer_flag := m_cust.answer_flag;
    if (ls_out_act_code = 'N'
      or (ls_out_act_code in('XL','XLF','XLZ','XLX','XLR','XLA','XLB','XLW','XLY',
        '84','XLC','XLL','XLS')
        and ls_answer_flag = 'Y')) then
      ln_seq_no := ln_seq_no + 1;
      update mlogic_xl_cust set seq_no = ln_seq_no,answer_flag = 'N'
        where gsm_no = ls_gsm_no and access_no = ls_dst_no;
    end if;
    if ls_out_act_code = 'R' then
      update mlogic_xl_cust set answer_flag = 'N'
        where gsm_no = ls_gsm_no and access_no = ls_dst_no;
    end if;
    begin
      select content into ls_content from mlogic_xl_question where seq_no = ln_seq_no;
    exception
      when others then
      ln_seq_no := ln_min_seq;
      select content into ls_content from mlogic_xl_question where seq_no = ln_seq_no;
      update mlogic_xl_cust set seq_no = ln_seq_no,answer_flag = 'N'
        where gsm_no = ls_gsm_no and access_no = ls_dst_no;
    end;
     if ls_out_act_code = 'Z' then
       ls_out_content := '请直接回复字母！'||ls_content||'N下一题';
     else
       ls_out_content := ls_content||' '||'N下一题';
     end if;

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
     commit;
     return;
   end if;
   if (ls_out_act_code like '%A%' or ls_out_act_code like '%B%'
     or ls_out_act_code like '%C%' or ls_out_act_code like '%D%'
     or ls_out_act_code like '%E%') then
     select * into m_cust from mlogic_xl_cust where gsm_no = ls_gsm_no
       and access_no = ls_dst_no;
     ln_seq_no := m_cust.seq_no;
     update mlogic_xl_cust set answer_flag = 'Y'
       where gsm_no = ls_gsm_no and access_no = ls_dst_no;
     select answer_desc into ls_temp from mlogic_xl_answer where seq_no = ln_seq_no
       and letter like ls_out_act_code;
     ls_out_content :=  ls_temp ||'发N做下一题；R重做此题';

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
     commit;
     return;
   end if;
   --用户的上行不能辨认
   select * into m_cust from mlogic_xl_cust where gsm_no = ls_gsm_no
     and access_no = ls_dst_no;
   ls_answer_flag := m_cust.answer_flag;
   if ls_answer_flag = 'Y' then--解说词状态上行不能辨认时默认为发N下一条
     sp_xl(ls_gsm_no,ls_dst_no,'N',ls_resp_code);
   else--其他时间上行不能辨认时提示用户'请直接回复字母！'并重发信息
     sp_xl(ls_gsm_no,ls_dst_no,'Z',ls_resp_code);
   end if;
exception
  when others then
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
      rollback;
      ls_out_content := '用户输入错误:'||ls_out_act_code;
    ls_fee_type := '01';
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
