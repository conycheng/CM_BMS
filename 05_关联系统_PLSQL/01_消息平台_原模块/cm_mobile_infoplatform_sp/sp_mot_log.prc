-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_mot_log
(v_vspid	in	varchar2,
 v_moflag	in	varchar2,
 v_portid	in	varchar2,
 v_gsmno	in	varchar2,
 v_actcode	in	varchar2,
 v_msgcontent	in	varchar2,
 v_outcode	out	varchar2
 )
 is
   ls_vspid	varchar2(10);
   ls_portid	varchar2(20);
   ls_moflag	varchar2(2);
   ls_gsmno	varchar2(20);
   ls_content	varchar2(150);
   ls_actcode	varchar2(20);
   ls_sertype	varchar2(6);
   ls_serviceid	varchar2(6);
   ls_outcode	varchar2(3);
   ls_feetype	varchar2(2);
   ls_feecode	varchar2(10);
   ls_servicetype varchar2(10);
   ln_moflag	number;
   ln_reg_delivery number;
   ln_fee_usertype number;
   ln_temp   number;

   ls_resp_code	varchar2(100);
   
   ls_c_gsmno       varchar2(20);
   ls_c_servicetype  varchar2(20);
   ls_c_serviceid    varchar2(20);
   ls_c_portid       varchar2(30);
   ls_c_respcode    varchar2(50);

 begin
   ls_vspid     :=v_vspid;
   ls_moflag	:=upper(v_moflag);
   ls_portid	:=v_portid;
   ls_gsmno	:=v_gsmno;
   ls_actcode	:=upper(v_actcode);
   ls_content	:=v_msgcontent;
   ln_temp    :=0;

   begin
      select service_type into ls_servicetype from g_service where service_type=ls_actcode or alias=ls_actcode;
   exception WHEN NO_DATA_FOUND then
      ls_servicetype :=ls_actcode;
      ln_temp :=0;
   end;
   sp_get_feeparm_action(ls_servicetype,'N',v_portid,ls_serviceid,ls_feetype,ls_feecode,ln_moflag,ln_fee_usertype,ln_reg_delivery,ls_outcode);
   if ls_outcode='0' then
      Insert into m_mot_log(sid,vsp_id,gsm_no,mo_flag,act_code,ser_type,service_id,content,port_id)
      Values(m_motsid_seq.nextval,ls_vspid,ls_gsmno,ls_moflag,ls_servicetype,ls_serviceid,
             ls_serviceid,ls_content,ls_portid);

     if ls_feetype = '03' then  --包月业务
        begin
            Insert into m_action_log(gsm_no,service_type,service_id,port_id,status)
            Values(ls_gsmno,ls_servicetype,ls_serviceid,ls_portid,'A');
            
            --add by cony for 用户计费信息 at 2003-08-14
            begin
            Select gsm_no,service_type,service_id,port_id
            into ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid
            from m_action_log 
            where gsm_no= ls_gsmno and service_type=ls_servicetype;
            --     if ls_portid like '8018%' then
                   sp_add_fee_user(ls_c_gsmno,ls_c_servicetype,ls_c_serviceid,ls_c_portid,ls_c_respcode);
                    if ls_resp_code <> '0' then
                       ln_temp :=1;
                    end if;
            --     end if;
            end; 
            --end by cony 
        
        exception when OTHERS then  --已经存在
            ln_temp :=1;
        end;
     end if;

   else    --取相关参数出错
      Insert into m_mot_log(sid,vsp_id,gsm_no,mo_flag,act_code,ser_type,service_id,content,port_id,memo)
      Values(m_motsid_seq.nextval,ls_vspid,ls_gsmno,ls_moflag,ls_actcode,ls_sertype,
             ls_serviceid,ls_content,ls_portid,'相关参数错误');

   end if;
   commit;
   v_outcode :='0';
 end;
--@sp_check_input;
--@sp_get_game_info;
/
