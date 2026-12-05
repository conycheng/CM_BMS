-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_footbaby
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
--足球宝贝系列活动
--发送BM到0958096或801896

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
  ln_temp number(8);

  m_ball mlogic_footbaby%rowtype;
  m_ball2 mlogic_footbaby%rowtype;
  
  exception1 exception;
  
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

        ls_fee_type := '02';
        ln_fee_code := 100;
        ls_servicetype := 'SHSAS';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
        
/*        ls_fee_type := '01';--免费
        ln_fee_code := 0;
        ls_servicetype := 'PSW';
        ls_fee_user_type := '0';--对目的终端MSISDN计费*/

    select * into m_ball from mlogic_footbaby where gsm_no = ls_gsm_no;
      if m_ball.seq_no = 1 then
          update mlogic_footbaby set seq_no = 2,nameage = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你的身高（CM）*体重（KG）。例如，你身高172厘米，体重48KG，请回复 172*48';
      end if;  
    
      if m_ball.seq_no = 2 then
          update mlogic_footbaby set seq_no = 3,highweight = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你的三围（CM）。例如你的三围是89CM*67CM*87CM。请回复 89*67*87';
      end if;  

      if m_ball.seq_no = 3 then
          update mlogic_footbaby set seq_no = 4,threeround = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你的籍贯。例如你是黑龙江人，请回复 黑龙江';
      end if;  

      if m_ball.seq_no = 4 then
          update mlogic_footbaby set seq_no = 5,native = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你的学历和职业。例如，你是本科毕业从事外贸工作，请回复 本科*外贸';
      end if;  

      if m_ball.seq_no = 5 then
          update mlogic_footbaby set seq_no = 6,studywork = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你的爱好和自我介绍。例如你喜欢听歌，你的自我介绍是"我爱足球"。你可以回复 听歌*我爱足球';
      end if;  
      
      if m_ball.seq_no = 6 then
           update mlogic_footbaby set seq_no = 7,loveintroduce = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '请回复你最喜欢的一支球队。例如你最喜欢英超查尔顿队。请回复 查尔顿';
      end if;
      if m_ball.seq_no = 7 then
          update mlogic_footbaby set seq_no = 8,team = ls_out_act_code where gsm_no =ls_gsm_no;        
          ls_out_content := '你的参赛编号为'||to_char(m_ball.id)||'。发送PX*'||to_char(m_ball.id)||'到'||ls_smscenterid||'96查询你的评选情况。发送ZBM到'||ls_smscenterid||'96重新报名。咨询95803322';
      end if;    
      if m_ball.seq_no = 8 then
        begin
          if substr(ls_out_act_code,1,2) = 'PX' then
            select * into m_ball2 from mlogic_footbaby 
              where gsm_no = ls_gsm_no and id = substr(ls_out_act_code,4);
            ls_out_content := '你的参赛编号为'||to_char(m_ball2.id)||'。请等待评委的评审。如果你入围，我们将在第一时间通知你。咨询电话95803322';  
          elsif ls_out_act_code = 'ZBM' then             
            ls_out_content := '你的报名资料已经提交，参赛编号为'||to_char(m_ball.id)||'。如确定上次的报名资料有误，需要重新报名请回复Y。重新报名后，资料将以最新一次为准。';            
          elsif ls_out_act_code = 'Y' then                         
            update mlogic_footbaby set seq_no = 1 where gsm_no =ls_gsm_no;              
            ls_out_content := '欢迎参加"深圳首届超级足球宝贝大赛"。请回复你的姓名和年龄到本短信。例如，你叫杜丽莎今年25岁，请回复 杜丽莎*25';
          else
            raise exception1;  
          end if;  
        exception 
          when others then
          raise exception1;
        end;    
      end if; 
   
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

  commit ;    
  
  exception
    when no_data_found then
      select nvl(max(id),100000) + 1 into ln_temp from mlogic_footbaby;
      insert into mlogic_footbaby values(ls_gsm_no,1,ln_temp,null,null,null,null,null,null,null);
    
      ls_out_content := '欢迎参加"深圳首届超级足球宝贝大赛"。请回复你的姓名和年龄到本短信。例如，你叫杜丽莎今年25岁，请回复 杜丽莎*25';
    
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;   
      
    when others then
      ls_out_content := '你的参赛编号为'||to_char(m_ball.id)||'。发送PX*'||to_char(m_ball.id)||'到'||ls_smscenterid||'96查询你的评选情况。发送ZBM到'||ls_smscenterid||'96重新报名。咨询95803322';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;   
    
end ;
/
show errors;

