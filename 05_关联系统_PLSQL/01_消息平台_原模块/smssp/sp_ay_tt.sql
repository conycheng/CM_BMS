-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_ay_tt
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
--奥运知识有奖问答
--TT*第一题答案第二题答案第三题答案（如TT*ABC） 095801（移动）80181（联通）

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
    select upper(ltrim(rtrim(answer))) into ls_temp from mlogic_ay_tt_answer 
      where trunc(tran_date) = trunc(ld_sysdate);
    if substr(ls_out_act_code,4) = ls_temp then
      ls_flag := 'Y';
      ln_integral := 3;
    else
      ls_flag := 'N';
      ln_integral := 1;
    end if;
    insert into mlogic_ay_tt values(ls_gsm_no,ls_out_act_code,ls_flag,ld_sysdate);    
    begin    
      insert into mlogic_ay_integral values(ls_gsm_no,ln_integral);
    exception 
      when others then
      update mlogic_ay_integral set integral = integral + ln_integral where gsm_no =ls_gsm_no;
    end;    
 
    select integral into ln_integral from mlogic_ay_integral where gsm_no =ls_gsm_no;
    
    ls_out_content := '您的答案已记下！参加答题，每天都有精美奖品回礼，还可以积分哦！排名前一千，就有机会去抢超级汽车大奖啦！您已积'||to_char(ln_integral)||'分。询95803322'; 
    
    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费

/*  ls_fee_type := '02';
  ln_fee_code := 50;
  ls_servicetype := 'YXZB';
  ls_fee_user_type := '0';--对目的终端MSISDN计费*/

       
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        
    commit ;
end ;
/
show errors;

