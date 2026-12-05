-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_mlogic_cancel_service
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
  ls_gsmno        	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);
  ls_dst_no      	varchar2(21);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype2 varchar2(20);
  ls_fee_user_type varchar2(1);

  ls_smscenterid varchar2(21);

   ls_servicetype    varchar2(10);
   ls_actcode        varchar2(20);
   ls_desc           varchar2(20);
   ls_portid         varchar2(20);
   ls_nenu			 varchar2(200);
   ls_socketstr      varchar2(200);
   ln_splitflag      number(1);
   ls_comid          varchar2(5);
   ls_ipaddress      varchar2(30);
   ls_service        varchar2(10);
   ls_subservice     varchar2(10);
   ls_stype          varchar2(2);
   ln_moflag         number;
   ln_usertype       number;
   ln_delivery       number;
   ls_seleitem       varchar2(20);
   ln_num            number;
   ln_row            number;

   ln_num2 number;
   ln_num3 number;
   ls_portid2         varchar2(20);

   ls_descript           varchar2(100);
   ls_game_str           varchar2(200);

   ls_xq_type            varchar2(10);
   ls_xq_name            varchar2(20);
   ls_xq_str             varchar2(200);

   ls_qx_type            varchar2(10);

   Cursor c_yx(cur_gsmno varchar2) is
     Select service_type,port_id From m_action_log Where gsm_no=cur_gsmno
     and status='A';

   Cursor c_yx2(cur_gsmno varchar2) is
     Select distinct a.service_type,b.descript from m_action_log a,g_service b
     Where a.service_type = b.service_type and a.gsm_no=cur_gsmno and status='A';

   Cursor c_yx3(cur_gsmno varchar2,cur_type varchar2) is
     Select service_type,port_id from m_action_log
     Where gsm_no=cur_gsmno and service_type = cur_type and status='A';

   Cursor c_xq(cur_gsmno varchar2) is
     Select a.xq_type,b.xq_name from mlogic_xq_cust a,mlogic_xq_type b
     Where a.xq_type = b.xq_type and a.gsm_no=cur_gsmno and status='A';

 begin

  out_resp_code := 'OK';
  ls_gsmno   := ltrim(rtrim(in_gsm_no));

  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code)));

  ls_dst_no   :=ltrim(rtrim(in_dst_no));

  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;
  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
  end if;
  if ls_dst_no like '9581%' then
    ls_smscenterid := '9581';
  end if;

      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype2 := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费


   ln_num :=0;

   If ls_out_act_code = '00000' Then  -- cancel all service

      Insert into m_moinfo(info_id,service_type,content,source_no,dest_no,due_flag,opr_date)
      Values(seq_infoid.nextval,'0000','00000',ls_gsmno,ls_gsmno,'N',sysdate);

      ls_servicetype :='';
      Open c_yx(ls_gsmno);
      Loop
      Fetch c_yx Into ls_servicetype,ls_portid;
      EXIT WHEN c_yx%NOTFOUND;
        if (ls_servicetype is not null) or ls_servicetype <>'' then
           Select split_flag into ln_splitflag From g_service Where service_type=ls_servicetype or alias=ls_servicetype;
           if ln_splitflag>0 then
              ls_service :=Rtrim(substrb(ls_servicetype,1,length(ls_servicetype)-ln_splitflag));
              ls_subservice :=substrb(ls_servicetype,length(ls_servicetype)-ln_splitflag + 1,ln_splitflag);
           else
              ls_service :=ls_servicetype;
              ls_subservice :=ls_servicetype;
           end if;

           Select m.company_id,m.ipaddress,m.portid Into ls_comid,ls_ipaddress,ls_portid2
           From g_gamecompany m,g_subservice g
           Where g.company_id=m.company_id and g.service_type=ls_service and g.sub_service=ls_subservice;

           ls_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_smscenterid,20)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',140);
           Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
           Values(seq_cancelid.nextval,ls_gsmno,ls_smscenterid,ls_comid,ls_socketstr,ls_ipaddress,ls_portid2,'N',sysdate);

           --cancel all service

           update m_fee_user set status ='S',cancel_time=sysdate,last_modified=sysdate
             where settle_month = to_char(sysdate,'yyyy-mm') and gsm_no = ls_gsmno
             and service_type = ls_servicetype;

           Insert into m_action_cancel(gsm_no,service_type,service_id,port_id,tran_date,status,modify_date)
             Select gsm_no,service_type,service_id,port_id,tran_date,'S',sysdate
             from m_action_log where gsm_no=ls_gsmno and service_type=ls_servicetype
             and port_id = ls_portid;

           delete from m_action_log where gsm_no=ls_gsmno and service_type=ls_servicetype
             and port_id = ls_portid;
           ln_num :=ln_num+1;

        end if;
      End loop;
      Close c_yx;
      commit;

      update mlogic_xq_cust set status ='S' where gsm_no = ls_gsmno and status = 'A';
      if sql%rowcount > 0 then
        ln_num2 := 1;
      else
        ln_num2 := 0;
      end if;

      delete from mlogic_chat_temp where gsm_no =ls_gsmno;
      update mlogic_log_v_nomen set status ='S' where gsm_no = ls_gsmno and status = 'A'; 
      if sql%rowcount > 0 then
        ln_num3 := 1;
      else
        ln_num3 := 0;
      end if;      
      
      if ln_num > 0 or ln_num2 > 0 or ln_num3 > 0 then
        ls_out_content := '您已取消润迅提供的所有服务。更多精彩游戏，发送YX到'||ls_smscenterid||'，咨询电话95803322，网站www.dongcai.com（本信息免费）';
      else
        ls_out_content := '感谢光临!您未定制润迅的服务。更多精彩游戏，发送YX到'||ls_smscenterid||'，咨询电话95803322，网站www.dongcai.com（本信息免费）';
      end if;

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsmno,ls_out_content,ls_smscenterid,
      0,ls_servicetype2,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;

   elsif ls_out_act_code = '0000' then-- cancel one service
      open c_yx2(ls_gsmno);
      loop
        fetch c_yx2 into ls_servicetype,ls_descript;
        exit when c_yx2%NOTFOUND;
        ls_game_str := ls_game_str||ls_descript||':QX '||ls_servicetype||';';
      end loop;
      close c_yx2;

      open c_xq(ls_gsmno);
      loop
        fetch c_xq into ls_xq_type,ls_xq_name;
        exit when c_xq%NOTFOUND;
        ls_xq_str := ls_xq_str||ls_xq_name||':QX '||ls_xq_type||';';
      end loop;
      close c_xq;

      if ls_game_str is null and ls_xq_str is null then
        ls_out_content := '感谢光临!您未定制润迅的服务。更多精彩游戏，发送YX到'||ls_smscenterid||'，咨询电话95803322，网站www.dongcai.com（本信息免费）';
      else
        ls_out_content := '请回复代码取消相关业务：'||ls_game_str||ls_xq_str;
      end if;
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsmno,ls_out_content,ls_smscenterid,
      0,ls_servicetype2,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;

   else                  -- cancel one service
     ls_qx_type := substr(ls_out_act_code,4,3);
     if ls_qx_type like '5__' then
       update mlogic_xq_cust set status ='S' where gsm_no = ls_gsmno and xq_type =
       ls_qx_type;
       if sql%rowcount > 0 then
         select xq_name into ls_xq_name from mlogic_xq_type where xq_type = ls_qx_type;
         ls_out_content := '您已取消"'||ls_xq_name||'"业务';
       else
         ls_out_content := '输入错误1';
       end if;
     else
       Open c_yx3(ls_gsmno,ls_qx_type);
       Loop
         Fetch c_yx3 Into ls_servicetype,ls_portid;
         EXIT WHEN c_yx3%NOTFOUND;
         if (ls_servicetype is not null) or ls_servicetype <>'' then
           Select split_flag into ln_splitflag From g_service Where service_type=ls_servicetype or alias=ls_servicetype;
           if ln_splitflag>0 then
              ls_service :=Rtrim(substrb(ls_servicetype,1,length(ls_servicetype)-ln_splitflag));
              ls_subservice :=substrb(ls_servicetype,length(ls_servicetype)-ln_splitflag + 1,ln_splitflag);
           else
              ls_service :=ls_servicetype;
              ls_subservice :=ls_servicetype;
           end if;

           Select m.company_id,m.ipaddress,m.portid Into ls_comid,ls_ipaddress,ls_portid2
           From g_gamecompany m,g_subservice g
           Where g.company_id=m.company_id and g.service_type=ls_service and g.sub_service=ls_subservice;

           ls_socketstr :=RPAD(ls_gsmno,15)||RPAD(ls_smscenterid,20)||RPAD(ls_service||ls_subservice,5)||RPAD('0000',140);
           Insert into m_service_cancel(cancel_id,gsm_no,destno,company_id,content,ipaddress,portid,due_flag,due_date)
           Values(seq_cancelid.nextval,ls_gsmno,ls_smscenterid,ls_comid,ls_socketstr,ls_ipaddress,ls_portid2,'N',sysdate);

           update m_fee_user set status ='S',cancel_time=sysdate,last_modified=sysdate
             where settle_month = to_char(sysdate,'yyyy-mm') and gsm_no = ls_gsmno
             and service_type = ls_servicetype;

           Insert into m_action_cancel(gsm_no,service_type,service_id,port_id,tran_date,status,modify_date)
             Select gsm_no,service_type,service_id,port_id,tran_date,'S',sysdate
             from m_action_log where gsm_no=ls_gsmno and service_type=ls_servicetype
             and port_id = ls_portid;

           delete from m_action_log where gsm_no=ls_gsmno and service_type=ls_servicetype
             and port_id = ls_portid;
           ln_num :=ln_num+1;
         end if;
       End loop;
       Close c_yx3;
       if ln_num > 0 then
         select descript into ls_descript from g_service where service_type = ls_qx_type;
         ls_out_content := '你已取消"'||ls_descript||'"业务';
       else
         ls_out_content := '输入错误2';
       end if;
     end if;

     Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsmno,ls_out_content,ls_smscenterid,
        0,ls_servicetype2,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
      commit ;
   end if;
exception
  when others then
   out_resp_code := 'ERROR:'||sqlcode||sqlerrm;
   rollback;
   ls_out_content := '输入错误3';
    Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsmno,ls_out_content,ls_smscenterid,
      0,ls_servicetype2,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    commit ;
end;
/