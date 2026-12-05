-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_vqt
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
--发短信至 0958096899852（移动）801896899852（联通）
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

  ls_smscenterid varchar2(21);

  ls_resp_code varchar2(200);
  
  ln_dgid number(10);
  ls_gsm_no_dst varchar2(15);
  ls_songcode varchar2(10);
  ls_songname varchar2(30);
  ls_filename varchar2(16);
  ld_sys date := sysdate;
  
  m_dg_song mlogic_dg_song%rowtype;
  
  exception1 exception; 
  
  ls_opr varchar2(5);
  ln_gsm_no_dst number(20);

     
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


  
  if (substr(ls_gsm_no,1,3) in ('130','131','132','133') 
      and ls_dst_no like '801896899852%')
    or (substr(ls_gsm_no,1,3) in ('134','135','136','137','138','139') 
      and ls_dst_no like '0958096899852%')  then
      null;
  else
    goto next_step;
  end if;
  
  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
    ls_gsm_no_dst := ls_out_act_code;                  
  end if;
  
  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
    ls_gsm_no_dst := ls_out_act_code;                      
  end if;

    ln_gsm_no_dst := to_number(ls_gsm_no_dst);--check number
        
    if ls_gsm_no_dst is null or length(ls_gsm_no_dst) < 8 then
        goto next_step;
    end if;

/*    if substr(ls_gsm_no_dst,1,1) <> '0' then
      if length(ls_gsm_no_dst) < 11 then 
        ls_gsm_no_dst := '0755'||ls_gsm_no_dst;
      else
        ls_gsm_no_dst := '0'||ls_gsm_no_dst;      
      end if;
    end if;

    if substr(ls_gsm_no_dst,1,2)<>'00' and length(ls_gsm_no_dst) > 12 then    
        goto next_step;
    end if;*/
    
    select seq_dgid.nextval into ln_dgid from dual;
    
    insert into t_out_order values(ln_dgid,'mqt.vxe',ld_sys,ls_gsm_no_dst,0,'A');
    insert into mlogic_vqt_order values(ln_dgid,ls_gsm_no,ls_gsm_no_dst,ls_out_act_code,ld_sys,
      ld_sys,null,'O');
    
--    ls_out_content := '你点播的《'||ls_songname||'》，系统将很快发送给'||ls_gsm_no_dst||'。发XQ到'||ls_smscenterid||'501看情趣笑话-这里的笑话18禁，现下身份证先！';
/*    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费*/

/*        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费

    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    */
    commit ;
    return;

    <<next_step>>    
      rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm; 
--      ls_out_content := '你的点歌信息格式不对!请重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3.*号可用空格代替.人工查询及辅助电话25588988';      
/*      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费*/
      
/*        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      
      commit ;*/
      return;
    
  
exception
  when others then
      rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm; 
--      ls_out_content := '用户输入错误:'||ls_out_act_code;      
--      ls_out_content := '你的点歌信息格式不对!请重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3.*号可用空格代替.人工查询及辅助电话25588988';      
/*      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费*/
      
/*        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费

     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      
      commit ;*/
      return;
end ;
/
show errors;

