-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_football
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
--中英超级足球对抗赛有奖问答
--发送YC到0958099或801899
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
  
  ln_temp_max number(8);
  
  ls_win_flag varchar2(1);
  m_ball mlogic_football%rowtype;
  exception1 exception;
  
ls_dst_no_temp varchar2(21);
  
  ls_msg varchar2(140):= '此条免费：欢迎参加中英超级足球对抗赛活动，只需完成3~6题有奖问答，5000张门票免费发放！即抽即中！资费1元/条。询95803322。';
  ls_msg1 varchar2(140):= '1、7月22日赴深圳比赛的英超球队是：A埃弗顿队B查尔顿队C米德尔斯堡队';
  ls_msg2 varchar2(140):= '2、此次参加中英对抗赛的中方球队是：A中国国家队B深圳健力宝队C深圳科健队';
  ls_msg3 varchar2(140):= '3、今年是查尔顿俱乐部成立多少周年？A、100周年B、80周年C、60周年';
  ls_msg4 varchar2(140):= '4、英超查尔顿队所在的城市是A曼切斯特B伦敦C伯明翰';
  ls_msg5 varchar2(140):= '5、查尔顿队的传统队服是什么颜色？A蓝色B红色C白色';
  ls_msg6 varchar2(140):= '6、查尔顿队与健力宝队的比赛时间是：A7月20日B7月21日C7月22日';
--  ls_win1 varchar2(140) := '你将获得价值380元的贵宾票一张。';
ls_win1 varchar2(140) := '很抱歉，你没有获奖。';
  ls_win2 varchar2(140) := '你将获得价值150元的特等票一张。';
  ls_win3 varchar2(140) := '你将获得价值100元的二等票一张。';
  ls_win4 varchar2(140) := '你将获得价值50元的学生票一张。';
  ls_win5 varchar2(140) := '很抱歉，你没有获奖。';
  ls_msg_7 varchar2(140) := '只要完成答题，你就会得到一个编号参加即时抽奖，所有编号按答题者的顺序排列，答题无极限，一次没中没关系，我们给你无限机会再来一次占号抢票啦！';
  ls_msg_8 varchar2(140) := '只要末位为188、388、688、888、988、66、33、55、77、22、11的编号均可获得价值不等的门票！5000张门票多抢多得！';
  ls_msg_9 varchar2(140) := '“有没有一首歌会让你想起我”万首好歌任你点给全国各地的亲朋好友! 3元/首，接收不成功不收费.人工点歌热线25588988或95803322';
  
  ls_fee_flag varchar2(1);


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
    
    if ls_fee_flag = '1' then  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
    end if;

      if ls_fee_flag = '2' then      
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;

  
/*ls_fee_type := '01';--免费
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费*/
  begin
    ls_win_flag := '0';
    --modi by cony chen
    select max(id) into ln_temp_max
    from mlogic_football where gsm_no = ls_gsm_no ;
    
    select * into m_ball from mlogic_football 
    where gsm_no = ls_gsm_no and
    id = ln_temp_max;
    --end
    
    if ls_out_act_code ='YC' then
      if m_ball.seq_no = 1 then
        ls_out_content := ls_msg1;
      end if;
      if m_ball.seq_no = 2 then
        ls_out_content := ls_msg2;
      end if;
      if m_ball.seq_no = 3 then
        ls_out_content := ls_msg3;
      end if;
      if m_ball.seq_no = 4 then
        ls_out_content := ls_msg4;
      end if;
      if m_ball.seq_no = 5 then
        ls_out_content := ls_msg5;
      end if;
      if m_ball.seq_no = 6 then
        ls_out_content := ls_msg6;
      end if;
      if m_ball.seq_no = 7 then
ls_fee_type := '01';--免费
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费
      
      
        ls_out_content := ls_msg;
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

    ls_out_content := ls_msg_9;    

    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

 
--下行两性广告
      sp_get_xqtype(ls_gsm_no,ls_temp,ls_temp_str);
      if ls_temp <> '0' then

        ls_out_content := ls_temp_str||'M看下一条';
        ls_dst_no_temp := ls_smscenterid ||ls_temp;

        ls_fee_type := '01';
        ln_fee_code := 0;
        ls_servicetype := 'PSW';

        ls_fee_user_type := '0';--对目的终端MSISDN计费

        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      end if;

    if ls_fee_flag = '1' then  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
    end if;

      if ls_fee_flag = '2' then      
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;
        
        select nvl(max(id),559) + 1 into ln_temp from mlogic_football;
        if (substr(to_char(ln_temp),-3) in ('188','388','688','888','988')
          or substr(to_char(ln_temp),-2) in ('66','33','55','77','22','11')) then
          select nvl(max(id),559) + 2 into ln_temp from mlogic_football;        
        end if;
        insert into mlogic_football values(ls_gsm_no,1,0,ln_temp,sysdate);
        commit;

        ls_out_content := ls_msg1;

        
      end if;
    else
      if m_ball.seq_no = 1 then

      ls_out_content := ls_msg_7;
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      
      ls_out_content := ls_msg_8;
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      
        if substr(ls_out_act_code,1,1) = 'B' then
          ls_out_content := '恭喜您答对了！'||ls_msg2;
          update mlogic_football set seq_no = 2,integral = integral + 1 
          where gsm_no =ls_gsm_no and
          id = ln_temp_max;
        elsif substr(ls_out_act_code,1,1) in ('A','C') then
          ls_out_content := '本题的正确答案是B查尔顿队！'||ls_msg2;
          update mlogic_football set seq_no = 2 where gsm_no =ls_gsm_no
          and id = ln_temp_max;
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg1;
        end if;
      end if;
      if m_ball.seq_no = 2 then
        if substr(ls_out_act_code,1,1) = 'B' then
          ls_out_content := '恭喜您答对了！'||ls_msg3;
          update mlogic_football set seq_no = 3,integral = integral + 1 
          where gsm_no = ls_gsm_no and
          id = ln_temp_max;
        elsif substr(ls_out_act_code,1,1) in ('A','C') then
          ls_out_content := '本题的正确答案是B深圳健力宝队！'||ls_msg3;
          update mlogic_football set seq_no = 3 where gsm_no = ls_gsm_no and id = ln_temp_max;
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg2;
        end if;
      end if;
      if m_ball.seq_no = 3 then
        if substr(ls_out_act_code,1,1) = 'A' then
          ls_out_content := '恭喜您答对了！'||ls_msg4;
          update mlogic_football set seq_no = 4,integral = integral + 1 
          where gsm_no = ls_gsm_no and id = ln_temp_max;
        elsif substr(ls_out_act_code,1,1) in ('B','C') then
          ls_out_content := '本题的正确答案是A100周年！'||ls_msg4;
          update mlogic_football set seq_no = 4 where gsm_no =ls_gsm_no and id = ln_temp_max;
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg3;
        end if;
      end if;
      if m_ball.seq_no = 4 then
        if substr(ls_out_act_code,1,1) = 'B' then
          ls_out_content := '恭喜您答对了！'||ls_msg5;
          update mlogic_football set seq_no = 5, integral = integral + 1 
          where gsm_no = ls_gsm_no and id = ln_temp_max;
        elsif substr(ls_out_act_code,1,1) in ('A','C') then
          ls_out_content := '本题的正确答案是B伦敦！'||ls_msg5;
          update mlogic_football set seq_no = 5 where gsm_no = ls_gsm_no and id = ln_temp_max;
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg4;
        end if;
      end if;
      if m_ball.seq_no = 5 then
        if substr(ls_out_act_code,1,1) = 'B' then
          ls_out_content := '恭喜您答对了！'||ls_msg6;
          update mlogic_football set seq_no = 6,integral = integral + 1 
          where gsm_no = ls_gsm_no and id = ln_temp_max;
        elsif substr(ls_out_act_code,1,1) in ('A','C') then
          ls_out_content := '本题的正确答案是B红色！'||ls_msg6;
          update mlogic_football set seq_no = 6 where gsm_no = ls_gsm_no and id = ln_temp_max;
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg5;
        end if;
      end if;
      if m_ball.seq_no = 6 then
        if substr(ls_out_act_code,1,1) = 'C' then
          update mlogic_football set seq_no = 7, integral = integral + 1 where gsm_no = ls_gsm_no and id = ln_temp_max;
          select integral into ln_temp from mlogic_football where gsm_no =ls_gsm_no and id = ln_temp_max;
          ls_out_content := '恭喜您答对了！你总共答对了'||to_char(ln_temp)||'题，将有机会获得每天50张免费门票！还有终极豪华汽车大奖在后头，让我们拭目以待！询95803322';
          ls_win_flag := '1';
        elsif substr(ls_out_act_code,1,1) in ('A','B') then
          update mlogic_football set seq_no = 7 where gsm_no =ls_gsm_no and id = ln_temp_max;
          select integral into ln_temp from mlogic_football where gsm_no =ls_gsm_no and id = ln_temp_max;
          ls_out_content := '本题正确答案是C！你总共答对了'||to_char(ln_temp)||'题，将有机会获得每天50张免费门票！还有终极豪华汽车大奖在后头，让我们拭目以待！询95803322';
          ls_win_flag := '1';
        else
          ls_out_content := '无法辨认您的信息，请直接回复选项前的字母。'||ls_msg6;
        end if;
      end if;
      if m_ball.seq_no = 7 then
        ls_out_content := ls_msg;
ls_fee_type := '01';--免费
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费
        
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

    ls_out_content := ls_msg_9;    

    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

 
--下行两性广告
      sp_get_xqtype(ls_gsm_no,ls_temp,ls_temp_str);
      if ls_temp <> '0' then

        ls_out_content := ls_temp_str||'M看下一条';
        ls_dst_no_temp := ls_smscenterid ||ls_temp;

        ls_fee_type := '01';
        ln_fee_code := 0;
        ls_servicetype := 'PSW';

        ls_fee_user_type := '0';--对目的终端MSISDN计费

        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      end if;

        
        --modi by cony chen
        select nvl(max(id),559) + 1 into ln_temp from mlogic_football;

        if (substr(to_char(ln_temp),-3) in ('188','388','688','888','988')
          or substr(to_char(ln_temp),-2) in ('66','33','55','77','22','11')) then

          select nvl(max(id),559) + 2 into ln_temp from mlogic_football;        
        end if;
        
        insert into mlogic_football values(ls_gsm_no,1,0,ln_temp,sysdate);
        commit;
        --update mlogic_football set seq_no = 1,integral = 0 where gsm_no = ls_gsm_no;
        ls_out_content := ls_msg1;
        --end 
      end if;
    end if;
    if ls_fee_flag = '1' then  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
    end if;

      if ls_fee_flag = '2' then      
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;
    
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    if ls_win_flag = '1' then
      if m_ball.id is not null then
        if substr(to_char(m_ball.id),-3) in ('188','388','688','888','988') then
          ls_out_content := '你是第'||to_char(m_ball.id)||'位参与有奖问答的球迷！'||ls_win1||'回复YC再来一次再赢一张门票吧！领奖咨询电话95803322';
        elsif substr(to_char(m_ball.id),-2) = '66' then
          ls_out_content := '你是第'||to_char(m_ball.id)||'位参与有奖问答的球迷！'||ls_win2||'回复YC再来一次再赢一张门票吧！领奖咨询电话95803322';
        elsif (substr(to_char(m_ball.id),-2) in ('33','55')) then
          ls_out_content := '你是第'||to_char(m_ball.id)||'位参与有奖问答的球迷！'||ls_win3||'回复YC再来一次再赢一张门票吧！领奖咨询电话95803322';
        elsif (substr(to_char(m_ball.id),-2) in ('11','22','77')) then
          ls_out_content := '你是第'||to_char(m_ball.id)||'位参与有奖问答的球迷！'||ls_win4||'回复YC再来一次再赢一张门票吧！领奖咨询电话95803322';
        else
          ls_out_content := '你是第'||to_char(m_ball.id)||'位参与有奖问答的球迷！'||ls_win5||'回复YC再来一次赢一张门票吧！领奖咨询电话95803322';
        end if;
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    end if;
  end if;
  commit ;
  exception
    when no_data_found then
    select nvl(max(id),559) + 1 into ln_temp from mlogic_football;
        if (substr(to_char(ln_temp),-3) in ('188','388','688','888','988')
          or substr(to_char(ln_temp),-2) in ('66','33','55','77','22','11')) then

          select nvl(max(id),559) + 2 into ln_temp from mlogic_football;        
        end if;
    
    insert into mlogic_football values(ls_gsm_no,1,0,ln_temp,sysdate);
    ls_out_content := ls_msg;
ls_fee_type := '01';--免费
  ln_fee_code := 0;
  ls_servicetype := 'PSW';
  ls_fee_user_type := '0';--对目的终端MSISDN计费
    
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

    ls_out_content := ls_msg_9;    

    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

 
--下行两性广告
      sp_get_xqtype(ls_gsm_no,ls_temp,ls_temp_str);
      if ls_temp <> '0' then

        ls_out_content := ls_temp_str||'M看下一条';
        ls_dst_no_temp := ls_smscenterid ||ls_temp;

        ls_fee_type := '01';
        ln_fee_code := 0;
        ls_servicetype := 'PSW';

        ls_fee_user_type := '0';--对目的终端MSISDN计费

        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      end if;
 
    
    ls_out_content := ls_msg1;

    if ls_fee_flag = '1' then  
      ls_fee_type := '02';
      ln_fee_code := 100;
      ls_servicetype := 'SHSAS';
      ls_fee_user_type := '0';--对目的终端MSISDN计费
    end if;

      if ls_fee_flag = '2' then      
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;
    
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
  end;
end ;
/
