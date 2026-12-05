-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_saloon_adduser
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
is
  ls_gsm_no        	varchar2(21);
  ls_out_act_code  	varchar2(150);
  ls_out_content	  varchar2(200);
  ls_dst_no        	varchar2(21);
  ls_smscenterid        varchar2(21);
  ln_temp_num                    number(8);
  ls_temp varchar2(200);
  ls_sn                          varchar2(21);
  ls_temp_sn                     number(8); 
 
  ls_fee_type       varchar2(2);
  ls_fee_code       varchar2(2);
  ls_service_id varchar2(50);  
  ls_temp_rand      varchar2(21);
  ls_cust_nickname        varchar2(140);
  ls_cust_sex             varchar2(2);
  ls_integral             varchar2(21);
  
  ls_temp_num_swap               varchar2(21);
  ln_nickname_id number(8);
      
begin
  out_resp_code := '0';
  --入参数赋值
  ls_gsm_no   := ltrim(rtrim(in_gsm_no));
  --针对客户输入内容转换大写
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));
  --针对接入号的处理
  ls_dst_no   :=ltrim(rtrim(in_dst_no));

      if ls_dst_no like '095800%' then
         ls_smscenterid := '09580';
      elsif ls_dst_no like '801800%' then
         ls_smscenterid := '8018';
      end if;


  ls_fee_type := '01';
  ls_fee_code := '00';
  ls_service_id := 'PSW';

     select count(*) into ln_temp_num from mlogic_log_v_nomen where 
       gsm_no = ls_gsm_no and service_id ='-LTQTXD';
     if ln_temp_num > 0 then  
        update mlogic_log_v_nomen  set cust_session_status = 'START',status = 'A',
        tran_date = sysdate
           WHERE gsm_no = ls_gsm_no and service_id ='-LTQTXD';
--        commit;   
     else      
         select max(nickname_id) into ln_nickname_id from mlogic_chat_nickname;
         select trunc(dbms_random.value(1,ln_nickname_id))
         into ls_temp_rand
         from dual;
         select nickname_desc
         into ls_temp
         from mlogic_chat_nickname
         where nickname_id = ls_temp_rand;
         --计算客户的第二身份编号
         if ls_dst_no = '095800' then
            select nvl(max(integral),095800)+1,max(to_number(sn)) + 1
            into ln_temp_num,ls_sn
            from mlogic_log_v_nomen;
            ls_temp_num_swap := '095800'||ln_temp_num;
         elsif ls_dst_no = '801800' then
            select nvl(max(integral),801800)+1,max(to_number(sn)) + 1
            into ln_temp_num,ls_sn
            from mlogic_log_v_nomen;
            ls_temp_num_swap := '801800'||ln_temp_num;
         end if;
         
         insert into mlogic_log_v_nomen
         values (ls_gsm_no,'AQD','-LTQTXD',ls_temp_num_swap,SYSDATE,'A',SYSDATE,ln_temp_num,ls_out_act_code,NULL,ls_temp,'START',NULL,'女',ls_sn,null,null,null,null,null,0,'N');
--         commit;
     end if;
     if  ls_out_act_code <> '0' then             
        select integral,cust_nickname,cust_sex
        into   ls_integral,ls_cust_nickname,ls_cust_sex
        from   mlogic_log_v_nomen
        where gsm_no = ls_gsm_no and service_id = '-LTQTXD';

         --第二身份欢迎信息
         ls_out_content := '欢迎来到第二身份社区（5元/月），请回复代码开始游戏：
1搜索会员 
2娱乐之城
3个性设置
4聊天室
5帮助
';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         --欢迎信息结束

         ls_out_content := '你的资料：
会员号：'||ls_integral||'
昵称：'||ls_cust_nickname||'
性别：'||ls_cust_sex||'。
资料不完整会错过很多交友机会哦。请发送3进行修改补充。';

         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);
         

         ls_out_content := '与会员直接聊天，请发送'||substr(ls_dst_no,1,6)||'＋会员编号，例：对方会员编号为100006，则发短信到'||substr(ls_dst_no,1,6)||'100006';
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
         0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0);

--         commit ;
      end if;
         out_resp_code	 :=	'0';
         return;
         

exception when others then
--      rollback;
      out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
      return;
end ;
/
show errors;