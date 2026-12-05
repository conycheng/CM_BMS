-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_carlsberg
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

--0958078,801878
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

  m_cust   mlogic_temp_random%rowtype;
  ls_smscenterid varchar2(21);

  ls_dst_no_temp varchar2(21);

  exception1 exception;
  ls_msg1 varchar2(140):='恭喜你幸运获得由嘉士伯啤酒提供的欧洲杯T恤一件,现在就可以向我们的促销MM索取了!';
  ls_msg2 varchar2(140):='恭喜你幸运获得由嘉士伯啤酒提供的英国队球帽一顶,现在就可以向我们的促销MM索取了!';
  ls_msg3 varchar2(140):='恭喜你幸运获得由嘉士伯啤酒提供的欧洲杯点火器一个,现在就可以向我们的促销MM索取了!';
  ls_msg4 varchar2(140):='恭喜你幸运获得由嘉士伯啤酒提供的欧洲杯双色圆珠笔一支,现在就可以向我们的促销MM索取了!';
  ls_msg5 varchar2(140):='恭喜你幸运获得由嘉士伯啤酒提供的欧洲杯一次性火机一个,现在就可以向我们的促销MM索取了!';
  ls_msg6 varchar2(140):='有点可惜,没有抽中我们的现场奖品.参与冠军竞猜活动就有机会抢到彩屏手机大奖哦!';

procedure sp_get_xqtype
(v_gsm_no in varchar2,
 v_xqtype out varchar2,
 v_interesting out varchar2)
is
cursor c_xq is
  select * from mlogic_xq_type where (interesting is not null)
    and (xq_type not in (select xq_type from mlogic_xq_cust where gsm_no = v_gsm_no));

m_xq mlogic_xq_type%rowtype;
t_xq_id number(3);
t_xq_id_random number(3);

begin
  delete from mlogic_xq_random where gsm_no = v_gsm_no;
  t_xq_id := 1;
  open c_xq;
  loop
    fetch c_xq into m_xq;
    exit when c_xq%notfound;
    insert into mlogic_xq_random values(v_gsm_no,t_xq_id,m_xq.xq_type);
    t_xq_id := t_xq_id + 1;
  end loop;
  close c_xq;
--  dbms_random.seed(12345678);
--  dbms_random.seed(TO_CHAR(SYSDATE,'MM-DD-YYYY HH24:MI:SS'));
  t_xq_id_random := trunc(dbms_random.value(1,t_xq_id));
  select xq_type into v_xqtype from mlogic_xq_random
    where gsm_no = v_gsm_no and xq_id = t_xq_id_random;
  select interesting into v_interesting from mlogic_xq_type where xq_type = v_xqtype;
  commit;
exception
  when others then
  v_xqtype := '0';
  rollback;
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

 if ls_dst_no in ('0958078','801878') then
 -- if ls_dst_no in ('0958069','801869') then
    begin
      select * into m_cust from mlogic_temp_random where random = ls_out_act_code;
    exception
      when others then
      ls_out_content := '很抱歉您输入的号码系统无法辨认,请重新输入一遍您的验证串吧!';
      ls_fee_type := '01';
      ln_fee_code := 0;
      ls_servicetype := 'PSW';

      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit;
      return;

    end;
    if m_cust.flag is not null then
      ls_dst_no := ls_dst_no ||ls_out_act_code;
      goto next_step;
    end if;
    if m_cust.id >= '11201' and m_cust.id <= '11300' then
      ls_out_content := ls_msg1;
    elsif m_cust.id >= '10781' and m_cust.id <= '10880' then
      ls_out_content := ls_msg2;
    elsif m_cust.id >= '13321' and m_cust.id <= '13520' then
      ls_out_content := ls_msg3;
    elsif m_cust.id >= '14631' and m_cust.id <= '14930' then
      ls_out_content := ls_msg4;
    elsif m_cust.id >= '12051' and m_cust.id <= '12350' then
      ls_out_content := ls_msg5;
    else
      ls_out_content := ls_msg6;
    end if;

--      ls_fee_type := '01';
--      ln_fee_code := 0;
--      ls_servicetype := 'PSW';

      ls_fee_type := '02';
      ln_fee_code := 50;
      ls_servicetype := 'YXZB';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      commit;

--下行两性广告
      sp_get_xqtype(ls_gsm_no,ls_temp,ls_temp_str);
      if ls_temp <> '0' then

        ls_out_content := ls_temp_str||'N看下一条';
        ls_dst_no_temp := ls_smscenterid ||ls_temp;

        ls_fee_type := '01';
        ln_fee_code := 0;
        ls_servicetype := 'PSW';

        ls_fee_user_type := '0';--对目的终端MSISDN计费

        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

        commit;
      end if;

      ls_fee_type := '02';
      ln_fee_code := 50;
      ls_servicetype := 'YXZB';
      ls_fee_user_type := '0';--对目的终端MSISDN计费


      ls_dst_no := ls_dst_no ||ls_out_act_code;
      ls_out_content := '只要回答下面3个问题就可以参加欧洲杯冠军竞猜活动,赢取彩屏手机大奖哦!1本界欧洲杯的冠名啤酒赞助商是谁?A嘉士伯啤酒B青岛啤酒';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      update mlogic_temp_random set flag = '1' where random = ls_out_act_code;

      commit ;
      return;
    end if;

    <<next_step>>
    select * into m_cust from mlogic_temp_random where random = substr(ls_dst_no,-8);
    if m_cust.flag = '1' then
      ls_out_content := '2由嘉士伯赞助的英格兰足球俱乐部是哪一个?A查尔顿B利物浦';
      update mlogic_temp_random set flag = '2' where random = substr(ls_dst_no,-8);
    elsif m_cust.flag = '2' then
      ls_out_content := '3由嘉士伯长期赞助的足球项目是哪个?A欧洲超级杯B欧锦赛';
      update mlogic_temp_random set flag = '3' where random = substr(ls_dst_no,-8);
    elsif m_cust.flag = '3' then
      ls_out_content := '谁是球迷预言家!7月4日自见分晓!直接回复你心目中冠军球队的国家名如:法国!每人只有一次机会哦!(一个验证串只能使用一次)资费0.5元/条';
      update mlogic_temp_random set flag = '4' where random = substr(ls_dst_no,-8);
    elsif m_cust.flag = '4' then
      ls_out_content := '您的答案我们已经记录到数据库了!如果猜中,就可以参加我们7月4日的彩屏手机抽奖活动!幸运者将会电话通知!详情咨询:95803322';
      update mlogic_temp_random set flag = '5' where random = substr(ls_dst_no,-8);
    elsif m_cust.flag = '5' then
      ls_out_content := '很抱歉您输入的验证串已经参加过冠军竞猜了哦,是失效号码哦,请重新输入新的验证串进入活动吧.';
    end if;

--      ls_fee_type := '01';
--      ln_fee_code := 0;
--      ls_servicetype := 'PSW';

      ls_fee_type := '02';
      ln_fee_code := 50;
      ls_servicetype := 'YXZB';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      commit;
      return;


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
