-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_football_award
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
--中英超现场汽车抽奖
--发送YC到0958088或801888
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
  
  exception1 exception;

  ls_fee_flag varchar2(1);
  ls_id varchar2(6);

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
  
    if substr(ls_gsm_no,1,3) in ('130','131','132','133') then
      ls_fee_flag := '2';
    else
      begin
        select gsm_range into ls_temp from mlogic_gsm_range 
          where gsm_range =substr(ls_gsm_no,1,6); --动感地带
        ls_fee_flag := '2';  
      exception
        when others then  
        ls_fee_flag := '1';
      end;
    end if;
    
    --if ls_fee_flag = '1' then  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
    --end if;

/*      if ls_fee_flag = '2' then      
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;*/

  
  /*ls_fee_type := '01';--免费
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费*/
  
    
--  if ls_out_act_code ='YC' then
      loop
        ls_id := to_char(trunc(dbms_random.value(100000,999999)));
        begin
          insert into mlogic_football_award values(ls_id,ls_gsm_no,ls_id||ls_gsm_no,sysdate,'N');
          exit;
        exception 
          when others then
          ls_id := to_char(trunc(dbms_random.value(100000,999999)));
        end;    
      end loop;  
      
      ls_out_content := '您的编号是'||ls_id||'，比赛结束后的汽车大抽奖中，一辆汽车将送给现场短信抽奖的用户！记住自己的编号，等着尖叫吧！';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

/*      ls_out_content := '多发多机会！您可重新发送YC到'||ls_smscenterid||'88，无限个抽奖编号想抢几个抢几个！次数不限，让你占尽先机！询95803322。';    

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);*/
      
      commit ;
--  end if;
end ;
/
