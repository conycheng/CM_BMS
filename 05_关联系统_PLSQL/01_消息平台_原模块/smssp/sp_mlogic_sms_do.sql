-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_mlogic_sms_do
(
 --客户终端号码
 in_gsm_no          in  varchar2,
 --客户上行消息编号
 in_link_id         in  varchar2,
 --客户接入号码
 in_dst_no          in  varchar2,
 --客户输入操作码
 in_act_code        in  varchar2,
 --输出参数
 out_response       out  varchar2
)
--联通全国接入号码9581业务处理，支持LINK_ID
--write by cony chen at 2004.07.27
 IS
    ln_num			     number;
    ln_num_temp      number;
    ls_menu			varchar2(200);
    ls_gsmno		varchar2(15);
    ls_destno   	varchar2(20);
    ls_menu1   		varchar2(200);
    ls_menuflag 	varchar2(1);
    ls_subservice 	varchar2(10);
    ls_descript   	varchar2(30);
    ls_service    	varchar2(10);
    ls_comid      	varchar2(5);
    ln_splitflag  	number(1);
    ls_actcode    	varchar2(200);
    ls_ans        	varchar2(2);
    ls_zq         	varchar2(20);
    ln_pos1	  		number;
    ln_pos2       	number;
    ls_multflag   	varchar2(1);
    ls_actioncode 	varchar2(200);
    ls_servicetype 	varchar2(10);
    ln_moflag      	number;
    ln_feeusertype  number;
    ln_delivery    	number;
    ls_respcode    	varchar2(2);
    ls_longnb      	varchar2(20);
    -- the error code
  	n_sqlcode      	number(10);
  	v_errtext	    varchar2(200);

    ls_fee_type_temp            varchar2(2);
    ls_fee_code_temp            varchar2(10);
    ls_service_id_temp          varchar2(50);
    ls_out_content_temp         varchar2(140);
    ls_smscenterid_temp         varchar2(21);

    ls_random varchar2(12);
    ln_dg_id number(8);
    
    ls_gsm_no          varchar2(15);
    ls_dst_no          varchar2(20);
    ls_out_act_code    varchar2(140);
    ls_sysdate         varchar2(8);
    ls_smscenterid     varchar2(21);
    ls_link_id         varchar2(30);
    
    ls_out_content     varchar2(140);
    ls_fee_type        varchar2(10);
    ls_fee_code        varchar2(10);
    ls_service_id      varchar2(30);
    
    v_ipaddress        varchar2(140);
    v_portid           varchar2(140);
    v_comid            varchar2(140);
    v_socketstr        varchar2(300);
    
    out_resp_code      varchar2(140);
    
 BEGIN
    --入参数赋值
    ls_gsm_no   := ltrim(rtrim(in_gsm_no));
    --针对客户输入内容转换大写
    ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
    ls_link_id      :=UPPER(ltrim(rtrim(in_link_id)));
    ls_dst_no       :=ltrim(rtrim(in_dst_no));
    ls_sysdate      := to_char(trunc(sysdate),'YYYYMMDD');
    ls_smscenterid  := '9581';
    --客户上行记录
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
    ls_link_id);
    COMMIT;
    --目前暂时备注字段存储客户上行消息的link_id
    --用户输入为空的判断 
    if ( ls_out_act_code is null or
         ls_out_act_code = '' or
         ls_out_act_code = ' '
       ) 
       THEN
       ls_out_content := '你的输入内容为空,润迅动彩时空欢迎你!客服电话:95803322,网址:www.dongcai.net.';
       ls_fee_type := '02';
       ls_fee_code := '10';
       ls_service_id := 'YXJL';
       Insert into mlogic_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery,link_id)
       Values(sid_seq.nextval,'cmimsun','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no,
       0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,0,'N',sysdate,3,0,ls_link_id);
       commit;
       out_response := '0';
       return;
    end if; 
    --客户取消业务处理，用户输入内容为0000 or 00000
    if ( ls_out_act_code = '00000' or ls_out_act_code = '0000' 
         or (ls_out_act_code like 'QX%' and ls_out_act_code <> 'QXXQ') 
       )
       then
       sp_mlogic_cancel_service(in_gsm_no,in_dst_no,in_act_code,out_resp_code);
       return;
    end if;
    /*--广东地区点歌业务处理
    if ( ls_actioncode = 'DG' or ls_actioncode = '168' ) and ls_destno in ('09580','8018') then
       ls_random := to_char(trunc(dbms_random.value(0,999999)));
       select nvl(max(dg_id),0) + 1 into ln_dg_id from mlogic_dg_memo;
       insert into mlogic_dg_memo values(ln_dg_id,ls_gsmno,ls_random,'N',sysdate);
       ls_fee_type_temp := '01';
       ls_fee_code_temp := '00';
       ls_service_id_temp := 'PSW';
       ls_smscenterid_temp := ls_destno;
       ls_out_content_temp := '欢迎您来到9656686588"第五季音乐榜".您的点歌服务密码为'||ls_random||',可以点歌一首.本条信息2元.客服电话25588988.';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_destno,ls_gsmno,ls_out_content_temp,ls_smscenterid_temp,
       0,ls_service_id_temp,2,ls_fee_type_temp,ls_fee_code_temp,2,'N',sysdate,0,0);
       commit;
       v_respcode :='0';
       return;
    end if;
    */
    --判断客户目前是否在某一业务中
    select Nvl(count(*),0),sub_service 
    Into ln_num,ls_servicetype 
    From g_receiveinfo 
    Where user_no = ls_gsmno;
    
    If ln_num <> 0 Then   --the user is not first play game
       --用户目前在注册游戏过程中
         if ( ls_servicetype = 'AQD' )
            then
            out_response := '00'||rpad(ls_gsm_no,15)||rpad(ls_dst_no,20)
              ||rpad(ls_servicetype,5)||rpad(ls_out_act_code,140);
            return;
         --否则提示用户输入错误，按照注册指令注册游戏
         ELSE
             ls_out_content := '润迅动彩时空： AQD 心动百分百 回复代码参与，咨询075595803322';
             ls_fee_type := '02';
             ls_fee_code := '10';
             ls_service_id := 'YXJL';
             Insert into mlogic_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery,link_id)
             Values(sid_seq.nextval,'cmimsun','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no,
             0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,0,'N',sysdate,3,0,ls_link_id);
             commit;
             out_response := '0';
             return;
         end if;
       return;
    elsif ln_num = 0 Then   --the user first play game
         begin
             select service_type 
             into ls_servicetype
             From g_service 
             where service_type=ls_actcode or alias=ls_actcode;
         exception when NO_DATA_FOUND then
             ls_out_content := '润迅动彩时空： AQD 心动百分百 回复代码参与，咨询075595803322';
             ls_fee_type := '02';
             ls_fee_code := '10';
             ls_service_id := 'YXJL';
             Insert into mlogic_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery,link_id)
             Values(sid_seq.nextval,'cmimsun','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no,
             0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,0,'N',sysdate,3,0,ls_link_id);
             commit;
             out_response := '0';
             return;
         end;
         --用户注册游戏
         if ( ls_out_act_code = 'AQD' )
            then
            out_response := '00'||rpad(ls_gsm_no,15)||rpad(ls_dst_no,20)
              ||rpad(ls_servicetype,5)||rpad(ls_out_act_code,140);
            return;
         --否则提示用户输入错误，按照注册指令注册游戏
         ELSE
             ls_out_content := '润迅动彩时空： AQD 心动百分百 回复代码参与，咨询075595803322';
             ls_fee_type := '02';
             ls_fee_code := '10';
             ls_service_id := 'YXJL';
             Insert into mlogic_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
             data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery,link_id)
             Values(sid_seq.nextval,'cmimsun','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no,
             0,ls_service_id,2,ls_gsm_no,ls_fee_type,ls_fee_code,0,'N',sysdate,3,0,ls_link_id);
             commit;
             out_response := '0';
             return;
         end if;
    end if;
    out_response := '0';
    return;
EXCEPTION WHEN OTHERS THEN
    out_response := 'ERROR:'||sqlcode||sqlerrm;
    rollback;
    return;
END;
/