-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_paper_sales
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
--深圳晚报业务购物节活动
--发送身份证号码到0958088或801888
is
  ls_gsm_no        	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);
  ls_dst_no      	  varchar2(21);
  ls_temp           varchar2(140);
  ls_temp_str	      varchar2(140);
  ls_fee_type       varchar2(10);
  ln_fee_code       number(8);
  ls_servicetype    varchar2(20);
  ls_fee_user_type  varchar2(1);
  ls_resp_code      varchar2(200);
  ls_smscenterid    varchar2(21);
  ln_temp           number(4);
  ln_temp_max       number(8);
  ls_dst_no_temp    varchar2(21);
  ls_msg            varchar2(140);

  ls_win varchar2(140);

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
/*  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
    ls_fee_type := '02';
    ln_fee_code := 10;
    ls_servicetype := 'QTQTZX';
    ls_fee_user_type := '0';--对目的终端MSISDN计费
  end if;
  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
    ls_fee_type := '02';
    ln_fee_code := 50;
    ls_servicetype := 'YXZB';
    ls_fee_user_type := '0';--对目的终端MSISDN计费
  end if;*/
  
         ls_fee_type := '01';--按条计费
         ln_fee_code := 0;--每条0.1元
         ls_servicetype := 'PSW';
         ls_fee_user_type := '0';--对目的终端MSISDN计费        

     ls_msg := '本界购物节有奖活动已经结束，谢谢参与！了解我们更多的节目及活动，请随时关注《深圳晚报》，或发送信息111到09580（联通8018）';
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
     data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
     Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_msg,ls_smscenterid,
     0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
commit;
return;

  if ( ls_out_act_code like '13%' and
       length(ls_out_act_code) = 11
     )
     then
     ls_msg := '召集成功!我们马上邀您朋友参与本活动,召集不受限制,机会要与朋友分享。继续召集直接回复朋友手机号码。';
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
     data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
     Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_msg,ls_smscenterid,
     0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

     ls_fee_type := '01';
     ln_fee_code := 0;
     ls_servicetype := 'PSW';
     ls_fee_user_type := '0';--对目的终端MSISDN计费
     ls_msg := '您朋友'||ls_gsm_no||'召集您参与深圳晚报主办的“购物节短信疯狂中大奖”活动，回复身份证号码即可参与，咨询95803322。本条免费';

     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
     data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
     Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_out_act_code,ls_msg,ls_smscenterid,
     0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

     commit;

      return;

  end if;
  if ( length(ls_out_act_code) = 15 or length(ls_out_act_code) = 18 ) then
       select to_char(max(TO_NUMBER(cust_id)) + 1) into ls_temp
       from mlogic_paper_sales ;

       if ((substr(ls_temp,-3) in ('999','666')) or (substr(ls_temp,-2) in ('88','33','11'))) then
         select to_char(max(TO_NUMBER(cust_id)) + 2) into ls_temp
         from mlogic_paper_sales ;
       end if;

       insert into mlogic_paper_sales
       values (ls_temp,ls_out_act_code,ls_gsm_no,'0','A',null);

--       ls_msg := '欢迎参加第二届深圳购物节"短信也疯狂中大奖活动".本活动设奖品为手机、微波炉等.活动结束更有大奖抽出.资费0.5元/条.询95803322';
       ls_msg := '您的号码接收成功。欢迎参加第二届深圳购物节"短信也疯狂中大奖"活动。敬请关注深圳晚报和短信通知中奖信息。资费1元/条。询95803322';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_msg,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,0,0);


       ls_msg := '您将得一个按答题者顺序排列的编号即时对奖。编号末位为999、666、88、33和11时，奖品依次为29寸纯屏彩电、微波炉、精美茶具、精美礼品';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_msg,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,0,0);


--       ls_msg := '您的号码接收成功,敬请关注深圳晚报和短信通知中奖信息。您可召集朋友参加"短信也疯狂"中大奖活动，回复他的手机号码给他带去一份中大奖的机会。';
       if substr(ls_temp,-3) ='999' then
         ls_win := '你将获得29寸纯屏彩电一台。';
       elsif substr(ls_temp,-3) ='666' then
         ls_win := '你将获得微波炉1台。';
       elsif substr(ls_temp,-2) ='88' then
         ls_win := '你将获得精美茶具一套。';
       elsif substr(ls_temp,-2) in ('11','33') then
         ls_win := '你将获得精美礼品一份。';
       else
         ls_win := '很抱歉，你没有获奖。';
       end if;

       ls_msg := '您是第'||ls_temp||'位参与短信抽奖的顾客！'||ls_win||'再次发送身份证号码赢取奖品吧！您也可回复朋友的手机号码召集他参与抽奖';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_msg,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,0,0);
       commit;
  ELSE
      ls_out_content := '你输入格式错误，请输入你的身份证件号码或者朋友的手机号码,谢谢!';
      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,'PSW',2,'01','0',2,'N',sysdate,0,0);
      commit;
      return;
  end if;
--系统其他错误异常处理
exception when others then
     rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
	    if sqlcode = -06502 then
         ls_out_content := '你输入格式错误，请输入你的身份证件号码或者朋友的手机号码,谢谢!';
     ls_fee_type := '01';--免费
     ln_fee_code := 0;
     ls_servicetype := 'PSW';
     ls_fee_user_type := '0';--对目的终端MSISDN计费
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,'PSW',2,'01','0',2,'N',sysdate,0,0);
         commit;
         return;
      else
          ls_out_content := '系统处理错误'||sqlcode||sqlerrm;
	        dbms_output.put_line(to_char(sqlcode));
          dbms_output.put_line(sqlerrm);
          rollback;
          return;
      end if;
end ;
/
