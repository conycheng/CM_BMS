-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_ay_news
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
--订制每天奥运快讯
--发送代码 NEW到095801（移动）80181（联通）。每日2-5条，视当日新闻多少而定。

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
  ls_smscenterid varchar2(21);
  ln_temp number(4);
  ln_integral number(4);
  ls_flag varchar2(1);
  ld_sysdate date := sysdate;  
  exception1 exception;

begin
  out_resp_code := 'OK';
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  ls_dst_no   :=ltrim(rtrim(in_dst_no));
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
  
    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费  
    
  if substr(ls_out_act_code,1,3) = 'NEW' then 
    begin
      insert into mlogic_ay_new values(ls_gsm_no,'A',ld_sysdate);
    exception
      when others then
      update mlogic_ay_new set status ='A',tran_date = ld_sysdate where gsm_no = ls_gsm_no;
    end;
        
    ls_out_content := '欢迎订阅奥运快讯，奥运最新动态，第一时间抢鲜送上！不让你错过任何一个精彩瞬间。每天2-5条，资费0.5元/条。本条免费。询95803322'; 
       
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

    ls_out_content := '看新闻还可以参加积分哦！排名前一千，就有机会去抢超级汽车大奖啦！每接受一条新闻就可积1分。发送QNEW取消订阅。本条免费'; 
       
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        
    commit ;
  end if;   
  if substr(ls_out_act_code,1,4) = 'QNEW' or ls_out_act_code ='00000' then 
    update mlogic_ay_new set status = 'S',tran_date = ld_sysdate where gsm_no =ls_gsm_no;
        
    ls_out_content := '您已成功取消了奥运快讯的订制业务。参加奥运短信活动，每天都有奖品送出，还可以积分赢取最后超级汽车大奖哦！快行动吧！询95803322'; 
       
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
  end if;   
end ;
/
show errors;

