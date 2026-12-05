-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger tr_dg
   after update of flag on mlogic_dg_order
   for each row
   
when (new.flag in ('Y','N'))
declare
  ls_gsm_no  varchar2(21);
  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);
  ls_out_content varchar2(140);

  ls_dst_no varchar2(21);

  ls_smscenterid varchar2(21);

  m_dg_song mlogic_dg_song%rowtype;

  ls_fee_flag varchar2(1);
  ls_temp varchar2(200);

begin
    if substr(:new.sendno,1,3) in ('130','131','132','133') then
      ls_dst_no := '80183';
      ls_smscenterid := '8018';
    else
      ls_dst_no := '095803';
      ls_smscenterid := '09580';
    end if;

    if substr(:new.sendno,1,3) in ('130','131','132','133') then
      ls_fee_flag := '2';
    else
/*      begin
        select gsm_range into ls_temp from mlogic_gsm_range
          where gsm_range =substr(:new.sendno,1,6); --动感地带
        ls_fee_flag := '2';
      exception
        when others then
        ls_fee_flag := '1';
      end;*/
        ls_fee_flag := '1';
    end if;


   ls_gsm_no := :new.sendno;


    if :new.flag = 'Y' then
      /*ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费*/

      if ls_fee_flag = '1' then
/*        ls_fee_type := '02';
        ln_fee_code := 100;
        ls_servicetype := 'SHSAS';
        ls_fee_user_type := '0';--对目的终端MSISDN计费*/
        ls_fee_type := '02';--按条计费
       ln_fee_code := 10;--每条0.1元
       ls_servicetype := 'QTQTZX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费        
      end if;

      if ls_fee_flag = '2' then
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
      end if;


      ls_out_content := '你点播的歌曲，已被'||:new.recvno||'成功接听！发送XQ到'||ls_smscenterid||'510看姿势大全-做爱做的事，注意姿势！一起来HIGH过头吧！';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

      ls_out_content := '润迅短信点歌系统谢谢你的使用！发送XQ到'||ls_smscenterid||'511订阅洞房大事业务-点亮洞房花烛，引你进入垂帘后的轻吟世界。';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);


       ls_out_content := '你可重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3，继续点歌。也可拨打人工查询及辅助电话25588988';
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

--      if ls_fee_flag = '2' then
        ls_dst_no := ls_smscenterid ||'503';
        ls_out_content := '泡妞秘籍―女性是相当喜欢变化的,到熟悉的地点约会可试着改变自己的装扮，如让她有意外的惊喜，可使原本不易接近的她变得亲近。本条免费发N看下一条';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

        ls_dst_no := ls_smscenterid ||'512';
        ls_out_content := '调情艺术―一位吸引人的调情者重点并不在於拥有美貌，而是展现自信与专注。专注的眼神与美好的仪态是最有效的调情手段。本条免费发N看下一条';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

        ls_dst_no := ls_smscenterid ||'502';
        ls_out_content := '恶心笑话―实习医生跟老医师查房，实习生问：为什么你要夹一支温度计在耳朵上？老医生说：完了！我又把钢笔插在病人屁眼里了！ 本条免费发N看下一条';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
        0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

--      end if;

    else--flag='N'
     if :new.fail_flag = '1' then --第一次flag='N'时才发信息   
/*       ls_fee_type := '01';--免费
         ln_fee_code := 0;
         ls_servicetype := 'PSW';
         ls_fee_user_type := '0';--对目的终端MSISDN计费*/

      if ls_fee_flag = '1' then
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

      ls_out_content := '对不起，无法接通对方电话，未收取你的费用。请重新发送DG*歌曲编号*接受方号码 到'||ls_smscenterid||'3。*号可用空格代替。咨询电话25588988';

--    ls_gsm_no := :new.sendno;

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
     end if;
    end if;
end;
/

