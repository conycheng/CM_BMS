-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_chat
(
 in_gsm_no   in	 varchar2,--客户终端号码
 in_dst_no   in	 varchar2,--客户接入号码
 in_act_code in  varchar2,--客户输入操作码
 in_access_no in varchar2,--初始接入聊天室号码,暂时忽略
 in_chat_id in varchar2,--聊天室ID
 out_return  out varchar2 --正常为’OK',错误'ERROR',退出聊天’TZ',增加新用户'NEW'
)

is
  ls_gsm_no        	varchar2(21);
  ls_gsm_no_temp   	varchar2(21);
  ls_out_act_code  	varchar2(150);
  ls_act_code		    varchar2(150);
  ls_out_content	  varchar2(200);
  ls_temp_content	  varchar2(200);
  ls_out_response  	varchar2(10);
  ls_dst_no        	varchar2(21);
  ls_smscenterid        varchar2(21);
  ls_temp			      varchar2(200);
  ls_temp_str	      varchar2(200);
  ls_temp_status    varchar2(20);
  ls_temp_rand      varchar2(10);
  ln_temp_num       number(8);
  ln_temp_num_swap  varchar2(21);
  ls_temp_sn        varchar2(21);

  ls_session_temp   varchar2(20);
  ln_num            number(8);
  ls_temp_act_code  varchar2(50);
  ls_temp_name      varchar2(50);
  ls_chat_gsm_no    varchar2(15);
  ls_chat_port_id   varchar2(21);
  ls_chat_cust_nickname          varchar2(50);

  ls_temp_status_095800          varchar2(50);
  ls_cust_nickname_095800        varchar2(50);
  ls_cust_sex_095800             varchar2(50);
  ls_port_id_095800              varchar2(21);
  ls_integral_095800             varchar2(21);
  cust_session_status_095800     varchar2(50);

  ls_port_id_temp_sou             varchar2(21);
  ls_integral_sou                 varchar2(50);
  ls_cust_nickname_sou            varchar2(50);
  ls_gsm_no_temp_dst              varchar2(21);
  ls_chat_id     varchar2(8);
  ls_chat_item   varchar2(50);
  ln_temp   number(3);
  ln_temp1  number(3);
  ln_temp2  number(3);
  m_chat mlogic_chat_temp%rowtype;
  ls_temp_flag   varchar2(10);
  ls_dst_no_sou  varchar2(21);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);
  ls_feeno varchar2(21);
  
  ls_content varchar2(500);
  ls_out varchar2(100);

  ls_dst_no_like varchar2(30);
  ls_chat_header varchar2(20);
  ls_chat_content varchar2(200);
  ls_inter_msg varchar2(20); 
  ls_belong varchar2(1);
  ls_access_no varchar2(6);
  
  ls_belong_temp varchar2(1);
  ls_access_no_temp varchar2(8);
  ls_smscenterid_temp varchar2(21);  
  ls_resp_code varchar2(200);

  cursor c_chat(v1 varchar2,v2 varchar2,v3 varchar2) is
    select * from mlogic_chat_temp where chat_id = v1 and
      ('Y' = v2 or belong = v3) order by port_id;
      --若移动联通可互发，则v2='Y'；否则belong='Y'只发移动，belong='L'只发联通
      
procedure get_belong
(in_gsm_no in varchar2,
 out_belong out varchar2,
 out_access_no out varchar2,
 out_smscenterid out varchar2)
is 
begin
  if substr(in_gsm_no,1,3) in ('130','131','132','133') then
    out_belong := 'L';
    out_access_no := '801800';
    out_smscenterid := '8018';
  else
    out_belong := 'Y';
    out_access_no := '095800';
    out_smscenterid := '09580';  
  end if;
end;        

begin
  out_return := 'OK';

  ls_gsm_no   := ltrim(rtrim(in_gsm_no));

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_dst_no   :=ltrim(rtrim(in_dst_no));
  
  ls_chat_id := in_chat_id;

  if (substr(ls_gsm_no,1,3) in ('130','131','132','133') 
      and ls_dst_no like '801800%')
    or (substr(ls_gsm_no,1,3) in ('134','135','136','137','138','139') 
      and ls_dst_no like '095800%')  then
    null;
  else
    out_return := 'ERROR:1';
    return;
  end if;

  get_belong(ls_gsm_no,ls_belong,ls_access_no,ls_smscenterid);
/*    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费*/
  
    ls_fee_type := '02';--按条计费
    ln_fee_code := 10;--每条0.1元
    if ls_smscenterid = '09580' then
       ls_servicetype := 'QTQTZX';
    else     
       ls_servicetype := 'ZXDX';
    end if;
    ls_fee_user_type := '0';
    ls_feeno := ls_gsm_no;

  ls_dst_no_like := ls_access_no||'9%';

  select ltrim(rtrim(parm_val)) into ls_inter_msg from sys_parm 
    where parm_seg = 'CHAT' and parm_name = 'INTER_MSG';
  
  begin
    select chat_header,chat_content into ls_chat_header,ls_chat_content
      from mlogic_chat_id  where chat_id = ls_chat_id;
  exception
    when others then
    out_return := 'ERROR:chat_id'||ls_chat_id;
    return;
  end;

  if ls_out_act_code <> 'ACCESS_CHAT' then
    begin
      select chat_id into ls_chat_id from mlogic_chat_temp where gsm_no = ls_gsm_no
        and chat_id = ls_chat_id;
      goto chat_1;  
    exception when no_data_found then
      if ls_out_act_code = 'N' then--被邀的用户拒绝加入
        return;
      end if;  
    end;  

    begin
      SELECT STATUS  into ls_temp_status FROM mlogic_log_v_nomen 
        WHERE gsm_no = ls_gsm_no and status = 'A';
      ls_temp_status := 'OLD';
      sp_chat(ls_gsm_no,ls_dst_no,'ACCESS_CHAT',in_access_no,ls_chat_id,ls_out);                              
      return;
    exception
      when no_data_found then
      ls_temp_status := 'NEW';
      sp_saloon_adduser(ls_gsm_no,ls_access_no,'100',ls_resp_code);
      commit;
      sp_chat(ls_gsm_no,ls_dst_no,'ACCESS_CHAT',in_access_no,ls_chat_id,ls_out);                      
      return;
    end;
  end if; 
  
  <<chat_1>> 

    select port_id,integral,status,cust_nickname,cust_sex,cust_session_status
    into ls_port_id_095800,ls_integral_095800,ls_temp_status_095800,ls_cust_nickname_095800,ls_cust_sex_095800,cust_session_status_095800
    from mlogic_log_v_nomen where gsm_no = ls_gsm_no and status = 'A';

  if ls_out_act_code = 'ACCESS_CHAT' then
     --标志客户为聊天室状态开始

     if substr(ls_dst_no,7,1) = '9' then--上行已是聊天室编号
       ls_dst_no_sou := ls_dst_no;
     else
       ls_dst_no_sou := ls_access_no||ls_chat_id;
     end if;

     begin
       delete from mlogic_chat_temp where gsm_no = ls_gsm_no;
       insert into mlogic_chat_temp values(ls_chat_id,ls_gsm_no,ls_integral_095800,ls_cust_sex_095800,ls_cust_nickname_095800,0,ls_belong);
     exception
       when others then
       rollback;
     end;
     commit;

     select count(*) into ln_temp from mlogic_chat_temp where chat_id = ls_chat_id
       and (('Y'= ls_inter_msg) or (belong = ls_belong));
     if ln_temp = 1 then
          if ls_smscenterid = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
     
       ls_fee_user_type := '0';     
       ls_content := '你是进入'||ls_chat_header||'聊天室'||'('||ls_chat_id||')的第一人,一个巴掌拍不响,快发Y*对方ID号或手机号(*号可用空格代替),邀请朋友加入吧!';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_smscenterid,
       0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

/*       ls_content := '聊天室内接受信息每条0.3元,发TZ退出聊天室.咨询95803322';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_smscenterid,
       0,'PSW',2,ls_out_fee_type,ls_out_fee_code,2,'N',sysdate,0,0);*/
       commit;
       return;
     else
       select count(*) into ln_temp1 from mlogic_chat_temp 
         where chat_id = ls_chat_id and cust_sex = '男' 
         and (('Y'= ls_inter_msg) or (belong = ls_belong));
       select count(*) into ln_temp2 from mlogic_chat_temp 
         where chat_id = ls_chat_id and cust_sex = '女'
         and (('Y'= ls_inter_msg) or (belong = ls_belong));

       ls_content := '欢迎进入'||ls_chat_header||'聊天室'||'('||ls_chat_id||'),这里共有'||to_char(ln_temp1)||'男'||to_char(ln_temp2)||'女,发言请直接回复短信,发S查看室友名单,发Y*对方ID号或手机号邀请对方加入本室.';
          if ls_smscenterid = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
       
       ls_fee_user_type := '0';         
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_smscenterid,
       0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);

/*       ls_content := '聊天室内接受信息每条0.3元,发TZ退出聊天室.咨询95803322';
       Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
       data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
       Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_smscenterid,
       0,'PSW',2,ls_out_fee_type,ls_out_fee_code,2,'N',sysdate,0,0);*/

       if ls_chat_content <> '00' then
         ls_content := ls_chat_content;
         ls_fee_user_type := '0';                  
         Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
         data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
         Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no,ls_content,ls_smscenterid,
         0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
       end if;

       ls_fee_user_type := '3';
       ls_content := '又有一个'||ls_cust_sex_095800||'生('||ls_cust_nickname_095800||',ID号:'||ls_integral_095800||')进入,这里共有'||to_char(ln_temp1)||'男'||to_char(ln_temp2)||'女';
       open c_chat(ls_chat_id,ls_inter_msg,ls_belong);
       loop
         fetch c_chat into m_chat;
         exit when c_chat%notfound;
         ls_gsm_no_temp_dst := m_chat.gsm_no;
         if ls_gsm_no_temp_dst <> ls_gsm_no then
         
           get_belong(ls_gsm_no_temp_dst,ls_belong_temp,ls_access_no_temp,ls_smscenterid_temp);
           ls_dst_no_sou := ls_access_no_temp ||ls_chat_id;

          if ls_smscenterid_temp = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
           
           ls_feeno := ls_gsm_no_temp_dst;
           
           Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
           Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no_temp_dst,ls_content,ls_smscenterid_temp,
           0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
         end if;
       end loop;
       commit;
       close c_chat;

/*       if (length(ls_out_act_code) > 1 or ls_out_act_code = 'S') then
         sp_chat(ls_gsm_no,ls_dst_no_sou,ls_out_act_code,in_access_no,ls_chat_id,ls_out);
       end if;*/
       return;
     end if;
   end if;


--发信息给聊天室
   if (ls_dst_no like ls_dst_no_like)  then
      if ls_out_act_code = 'TZ' then--退出聊天室
        delete from mlogic_chat_temp where gsm_no = ls_gsm_no;
        commit;
        out_return := 'TZ';
        return;
      end if;

      if substr(ls_out_act_code,1,2) in ('Y*','Y ') then--邀请朋友加入
        if length(substr(ls_out_act_code,3)) = 11 then
          begin
            select integral into ls_integral_sou from mlogic_log_v_nomen where gsm_no = substr(ls_out_act_code,3);
            ls_temp_flag := 'OLD_GSM';
          exception
            when others then
            ls_temp_flag := 'NEW';
          end;
          ls_gsm_no_temp_dst := substr(ls_out_act_code,3);
        else
          begin
            select gsm_no into ls_gsm_no_temp_dst from mlogic_log_v_nomen where integral=substr(ls_out_act_code,3);
            ls_temp_flag := 'OLD_ID';
          exception
            when others then
            ls_temp_flag := 'ERROR:gsm_no'||ls_out_act_code;
          end;
        end if;
        if ls_temp_flag = 'ERROR' then
          return;
        end if;
          if ls_smscenterid = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
        
        ls_fee_user_type := '0';        
        ls_content :='你的邀请已成功发送,你的朋友已经在赶来的路上了,很快就到!发S查室友资料;发Y*对方ID号或手机号邀朋友加入;发TZ退出聊天室';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_smscenterid,
        0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        commit;


        if ls_temp_flag = 'NEW' then --被邀的为新用户
          ls_content :='有人想你了,'||ls_cust_nickname_095800||'(手机号'||ls_gsm_no||',ID号'||ls_integral_095800||')邀请你去'||ls_chat_header||'聊天室坐坐.回复字母Y立即加入';
        elsif substr(ls_temp_flag,1,3) = 'OLD' then --被邀的为老用户
          ls_content :='有人想你了,'||ls_cust_nickname_095800||'(ID号'||ls_integral_095800||')邀请你去'||ls_chat_header||'聊天室坐坐.回复字母Y立即加入';
        end if;
        
        get_belong(ls_gsm_no_temp_dst,ls_belong_temp,ls_access_no_temp,ls_smscenterid_temp);
        ls_dst_no_sou := ls_access_no_temp ||ls_chat_id;    

/*          if ls_smscenterid_temp = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
        ls_fee_user_type := '3';        */

    ls_fee_type := '01';--免费
    ln_fee_code := 0;
    ls_servicetype := 'PSW';
    ls_fee_user_type := '0';--对目的终端MSISDN计费
        
        ls_feeno :='';
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no_temp_dst,ls_content,ls_smscenterid_temp,
        0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        commit;
        return;
      end if;

      if ls_out_act_code in( 'S','N') then--查看聊友名单
        if ls_out_act_code = 'S' then
          ln_temp := 0;
        else
          select page_no into ln_temp from mlogic_chat_temp 
          where gsm_no = ls_gsm_no and (('Y'= ls_inter_msg) or (belong = ls_belong));
        end if;
        <<look>>
        ls_temp_str := '';
        ln_temp1 := 1;
        open c_chat(ls_chat_id,ls_inter_msg,ls_belong);
        loop
          fetch c_chat into m_chat;
          ln_temp2 := c_chat%rowcount;                    
          exit when c_chat%notfound;
          if (ln_temp1 > ln_temp*4) and (ln_temp1 <= (ln_temp + 1)*4) then
            ls_temp := m_chat.cust_nickname ||'('||m_chat.port_id||');';
            ls_temp_str := ls_temp_str ||ls_temp;
          end if;
          ln_temp1 := ln_temp1 + 1;
        end loop;
        close c_chat;
/*       --内容翻页例外处理
        IF ( ls_temp_str = '' ) or ( ls_temp_str is null ) then
            ln_temp := 0;
            update mlogic_log_v_nomen set page = '0' where gsm_no = ls_gsm_no;
            commit;
            goto look;
        END IF;

        update mlogic_chat_temp set page_no = ln_temp + 1 where gsm_no = ls_gsm_no;
        if ln_temp2 > (ln_temp +1)*4 then          
          ls_content := '室友名单:'||ls_temp_str||'N看下一页';
        else        
          ls_content := '室友名单:'||ls_temp_str;
        end if; */
        
        update mlogic_chat_temp set page_no = ln_temp + 1 where gsm_no = ls_gsm_no;
        if ln_temp2 <= (ln_temp +1)*4 then 
          ls_content := '室友名单:'||ls_temp_str;
          update mlogic_chat_temp set page_no = 0 where gsm_no = ls_gsm_no;        
        else  
          ls_content := '室友名单:'||ls_temp_str||'N看下一页';                
        end if; 
          if ls_smscenterid = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;

            ls_fee_user_type := '0';               
            Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
            data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
            Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_content,ls_smscenterid,
            0,ls_servicetype,2,ls_feeno,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        commit;
        return;
      end if;

      --以下为正常聊天部分

      ls_content := ls_cust_nickname_095800||'('||ls_integral_095800||'):'||ls_out_act_code;
      open c_chat(ls_chat_id,ls_inter_msg,ls_belong);
      loop
        fetch c_chat into m_chat;
        exit when c_chat%notfound;
        ls_gsm_no_temp_dst := m_chat.gsm_no;
        if ls_gsm_no_temp_dst <> ls_gsm_no then
        
          get_belong(ls_gsm_no_temp_dst,ls_belong_temp,ls_access_no_temp,ls_smscenterid_temp);
          ls_dst_no_sou := ls_access_no_temp ||ls_chat_id;    
          
          if ls_smscenterid_temp = '09580' then
            ls_servicetype := 'QTQTZX';
          else     
            ls_servicetype := 'ZXDX';
          end if;
          
          ls_fee_user_type := '3';
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
          data_type,servicetype,encodetype,feeno,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
          Values(sid_seq.nextval,'cmims','0',ls_dst_no_sou,ls_gsm_no_temp_dst,ls_content,ls_smscenterid_temp,
          0,ls_servicetype,2,ls_gsm_no_temp_dst,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
        end if;
      end loop;
      close c_chat;
      commit;
    end if;


  --系统其他错误异常处理
  exception when others then
    rollback;
    out_return := 'ERROR:sp_chat系统处理错误';
    return;
end;
/