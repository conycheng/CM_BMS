-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_car_weekly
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

--深圳晚报汽车周刊讨论专区
--发TS到0958069（移动）或801869（联通）
--发TL到0958069（移动）或801869（联通）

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
  
  m_cust   mlogic_szhtautocar%rowtype;
  ls_smscenterid varchar2(21);
  
  ln_sid number(10);
 
  exception1 exception; 

     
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

  
  if ls_out_act_code like  'TS%' then
      select nvl(max(to_number(sid)),0) + 1  into ln_sid from mlogic_leave_word;
      insert into mlogic_leave_word values(to_char(ln_sid),ls_dst_no,ls_gsm_no,
        ls_out_act_code,'N',sysdate,'TS');
  
      ls_fee_type := '01';
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
    
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      
      ls_out_content := '欢迎来到汽车周刊短信投诉频道,您的疑难和投诉事宜我们帮您处理.资费每条0.5元,客服电话95803322,直接回复编辑投诉内容.本条免费.';      

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
  end if;

  if ls_out_act_code like  'TL%' then
      select nvl(max(to_number(sid)),0) + 1  into ln_sid from mlogic_leave_word;
      insert into mlogic_leave_word values(to_char(ln_sid),ls_dst_no,ls_gsm_no,
        ls_out_act_code,'N',sysdate,'TL');
  
      ls_fee_type := '01';
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
    
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      
      ls_out_content := '欢迎来到深圳晚报汽车周刊讨论专区,参与讨论短信每条0.50元,客服电话95803322,直接回复编辑讨论内容.本条免费.' ;     

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
  end if;
  

  select to_number(max(to_number(sid))) into ln_sid from mlogic_leave_word 
    where targetno = ls_gsm_no and msgtype in ('TS','TL');
  if ln_sid > 0 then   
    select msgtype into ls_temp from mlogic_leave_word where sid = to_char(ln_sid);
      select nvl(max(to_number(sid)),0) + 1 into ln_sid from mlogic_leave_word;
      insert into mlogic_leave_word values(to_char(ln_sid),ls_dst_no,ls_gsm_no,
        ls_out_act_code,'N',sysdate,ls_temp);
  
      --ls_fee_type := '01';
      --ln_fee_code := 0;
      --ls_servicetype := 'PSW';
      
      ls_fee_type := '02';
      ln_fee_code := 50;
      ls_servicetype := 'YXZB';
      
    
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      
      if ls_temp = 'TS' then
        ls_out_content := '您的问题和投诉我们收悉,我们将尽快回复您.请继续关注深圳晚报汽车周刊,谢谢!';      
      else
        ls_out_content := '您的意见和建议我们收悉,我们将选取有代表性的问题在报纸上刊登.敬请关注深圳晚报汽车周刊并继续参与讨论.';
      end if;
      
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
    else  
      ls_fee_type := '01';
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
    
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      
      ls_out_content := '请发TS(投诉)或发TL(讨论)到0958069(移动)或801869(联通)';     
     
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
    end if;
exception
  when others then
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm; 
      ls_out_content := '用户输入错误:'||ls_out_act_code;
      rollback;
      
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
show errors;

