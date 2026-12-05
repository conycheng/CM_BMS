-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_dg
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
--直接发送"DG*歌曲编号*接受方号码"到移动095803或联通80183进行点歌 DG*00001*82189673
--'DGF','DGZ','DGX'
--客服操作员点歌时在#号间带操作员工号DG*00001*82189673#123#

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
  ls_gsm_no_dst_temp varchar2(15);

begin

  out_resp_code := 'OK';

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_gsm_no   := ltrim(rtrim(in_gsm_no));

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_dst_no   :=ltrim(rtrim(in_dst_no));

    select seq_dgid.nextval into ln_dgid from dual;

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
  to_char(ln_dgid));
  COMMIT;



  if (substr(ls_gsm_no,1,3) in ('130','131','132','133')
      and ls_dst_no like '8018%')
    or (substr(ls_gsm_no,1,3) in ('134','135','136','137','138','139')
      and ls_dst_no like '09580%')  then
      null;
  else
    goto next_step;
  end if;

  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;

  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
  end if;


/*  if ((substr(ls_out_act_code,1,2) <>'DG')
    or (substr(ls_out_act_code,3,1) not in ('*',' '))
    or (substr(ls_out_act_code,9,1) not in ('*',' ')))  then
    goto next_step;
  end if;*/

  if substr(ls_out_act_code,1,2) <>'DG' then
    goto next_step;
  end if;


    if substr(ls_out_act_code,1,3) in ('DGF','DGZ','DGX','DGR','DGA','DGB','DGC',
      'DGW','DGY','DGL','DGS') then
      ls_songcode := substr(ls_out_act_code,5,5);
      if substr(ls_out_act_code,-5) like '#___#' then
        ls_opr := substr(ls_out_act_code,-4,3);
        ls_gsm_no_dst := ltrim(rtrim(substr(ls_out_act_code,11,length(substr(ls_out_act_code,11))-5)));
      else
        ls_gsm_no_dst := ltrim(rtrim(substr(ls_out_act_code,11)));
      end if;

    else
      ls_songcode := substr(ls_out_act_code,4,5);
      if substr(ls_out_act_code,-5) like '#___#' then
        ls_opr := substr(ls_out_act_code,-4,3);
        ls_gsm_no_dst := ltrim(rtrim(substr(ls_out_act_code,10,length(substr(ls_out_act_code,10))-5)));
      else
        ls_gsm_no_dst := ltrim(rtrim(substr(ls_out_act_code,10)));
      end if;
    end if;

    ln_gsm_no_dst := to_number(ls_gsm_no_dst);--check number

    if ls_gsm_no_dst is null or length(ls_gsm_no_dst) < 8 then
        goto next_step;
    end if;

    if substr(ls_gsm_no_dst,1,3) = '013' then
        ls_gsm_no_dst := substr(ls_gsm_no_dst,2);
        sp_chk_szmobile(ls_gsm_no_dst,ls_gsm_no_dst_temp); 
        ls_gsm_no_dst := ls_gsm_no_dst_temp;
    else
     if substr(ls_gsm_no_dst,1,1) <> '0' then
      if length(ls_gsm_no_dst) < 11 then
        ls_gsm_no_dst := '0755'||ls_gsm_no_dst;
      else
--        ls_gsm_no_dst := '0'||ls_gsm_no_dst;
        sp_chk_szmobile(ls_gsm_no_dst,ls_gsm_no_dst_temp); 
        ls_gsm_no_dst := ls_gsm_no_dst_temp;
      end if;
     end if;
    end if; 

    if substr(ls_gsm_no_dst,1,2)<>'00' and length(ls_gsm_no_dst) > 12 then
        goto next_step;
    end if;

    select * into m_dg_song from mlogic_dg_song where songcode = ls_songcode;
    ls_songname := m_dg_song.songname;
    ls_filename := m_dg_song.filename;

    ls_temp_str := substr(ls_out_act_code,1,3);
    if ls_temp_str = 'DGF' then
      ls_temp := '法制报';
    elsif ls_temp_str = 'DGR' then
      ls_temp := '卖场屏幕广告';
    elsif ls_temp_str = 'DGX' then
      ls_temp := '新快报';
    elsif ls_temp_str = 'DGB' then
      ls_temp := '北行线';
    elsif ls_temp_str = 'DGA' then
      ls_temp := '宝安日报';
    elsif ls_temp_str = 'DGZ' then
      ls_temp := '折页';
    elsif ls_temp_str = 'DGW' then
      ls_temp := '中国游戏中心';
    elsif ls_temp_str = 'DGY' then
      ls_temp := '亚太经济时报';
    elsif ls_temp_str = 'DGC' then
      ls_temp := '中山国际网';
    elsif ls_temp_str = 'DGL' then
      ls_temp := '爱屋网';
    elsif ls_temp_str = 'DGS' then
      ls_temp := '中山信息港';
    else
      ls_temp_str := 'DG';
      ls_temp := null;
    end if;

    insert into t_out_order values(ln_dgid,'dg.vxe',ld_sys,ls_gsm_no_dst,0,'A');
    insert into mlogic_dg_order values(ln_dgid,ls_gsm_no,ls_gsm_no_dst,'SONG\'||ls_filename,ld_sys,
      ld_sys,null,'O',ls_songcode,ls_songname,'dg.vxe',ls_temp_str,ls_temp,ls_opr,'0');

    ls_out_content := '你点播的《'||ls_songname||'》，系统将很快发送给'||ls_gsm_no_dst||'。发XQ到'||ls_smscenterid||'501看情趣笑话-这里的笑话18禁，现下身份证先！';
/*    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费*/

      if ls_smscenterid ='09580' then
         ls_fee_type := '02';--按条计费
         ln_fee_code := 10;--每条0.1元
         ls_servicetype := 'QTQTZX';
         ls_fee_user_type := '0';--对目的终端MSISDN计费        
      else      
        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;

    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
    data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
    Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
    0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
    return;

    <<next_step>>
      rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
      ls_out_content := '你的点歌信息格式不对!请重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3.*号可用空格代替.人工查询及辅助电话25588988';
/*      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费*/

      if ls_smscenterid ='09580' then
         ls_fee_type := '02';--按条计费
         ln_fee_code := 10;--每条0.1元
         ls_servicetype := 'QTQTZX';
         ls_fee_user_type := '0';--对目的终端MSISDN计费        
      else      
        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;
      
     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      commit ;
      return;


exception
  when others then
      rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
--      ls_out_content := '用户输入错误:'||ls_out_act_code;
      ls_out_content := '你的点歌信息格式不对!请重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3.*号可用空格代替.人工查询及辅助电话25588988';
/*      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费*/

      if ls_smscenterid ='09580' then
         ls_fee_type := '02';--按条计费
         ln_fee_code := 10;--每条0.1元
         ls_servicetype := 'QTQTZX';
         ls_fee_user_type := '0';--对目的终端MSISDN计费        
      else      
        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'ZXDX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;

     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
       0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      commit ;
      return;
end ;
/
