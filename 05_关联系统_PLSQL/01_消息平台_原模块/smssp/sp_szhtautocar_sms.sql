-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_szhtautocar_sms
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
 
--移动用户发123到0958068，联通用户发123到801868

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
 
  exception1 exception; 

     
begin

  out_resp_code := 'OK';
  
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
   
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_dst_no   :=ltrim(rtrim(in_dst_no));
  
  ls_smscenterid := ls_dst_no;

  if (substr(ls_gsm_no,1,3) in ('130','131','132','133') 
      and ls_dst_no like '8018%')
    or (substr(ls_gsm_no,1,3) in ('134','135','136','137','138','139') 
      and ls_dst_no like '09580%')  then
      null;
  else
    out_resp_code := 'ERROR1';
    return;
  end if;
  
  if ls_out_act_code = '123' then
    begin
      select * into m_cust from mlogic_szhtautocar where gsm_no = ls_gsm_no; 
      ls_out_content := '您已经参与了答题,答案以第一次为准.';      
    exception
      when others then  
      ls_out_content := '经济型轿车猜猜猜,5万元大奖等你拿.请回复数字:1飞度2波罗3嘉年华4羚羊5雅酷6派利奥7千里马8赛欧.资费1元/条.咨询95803322.';         
    end;  

--      ls_fee_type := '01';
--      ln_fee_code := 0;
--      ls_servicetype := 'PSW';
    
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
    end if;

    if ((ls_out_act_code like '1%') or (ls_out_act_code like '2%') or
      (ls_out_act_code like '3%') or (ls_out_act_code like '4%') or
      (ls_out_act_code like '5%') or (ls_out_act_code like '6%') or
      (ls_out_act_code like '7%') or (ls_out_act_code like '8%') or 
      (ls_out_act_code in ('飞度','波罗','嘉年华','羚羊','雅酷','派利奥','千里马','赛欧'))) then
      
      begin
        select * into m_cust from mlogic_szhtautocar where gsm_no = ls_gsm_no; 
        ls_out_content := '您已经参与了答题,答案以第一次为准.';      
      exception
        when others then
        insert into mlogic_szhtautocar values(ls_gsm_no,ls_out_act_code);
        ls_out_content := '感谢您的参与,回答正确的用户可参加周末举行的现场抽大奖活动,现金大奖和礼品当场兑现.好运不要错过!';
      end;  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
      return;
    end if;
  
    raise exception1;
  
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

