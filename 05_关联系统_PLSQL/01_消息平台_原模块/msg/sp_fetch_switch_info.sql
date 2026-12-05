-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *****************************************************
 * sp_fetch_smsswitch_info 该过程给前置机取数据传送用，
 * 每次取一条。
 * IN parm : smscenterid  OUT parm: all field
 * respcode : 00 --成功  -9--异常 -8--没数据
 * create by kevin : 03/4/30
 * ************************************************* */

 create or replace procedure sp_fetch_smsswitch_info
 (v_smsid             IN  varchar2,
  v_vspid             OUT varchar2,
  v_sid								OUT varchar2,
  v_sourceno					OUT varchar2,
  v_targetno					OUT varchar2,
  v_sendcontent				OUT varchar2,
  v_smscenterid				OUT varchar2,
  v_servicetype				OUT varchar2,
  v_encodetype				OUT varchar2,
  v_feeno							OUT varchar2,
  v_feetype						OUT varchar2,
  v_feevalue					OUT varchar2,
  v_moflag						OUT varchar2,
  v_feeusertype				OUT varchar2,
  v_datatype					OUT varchar2,
  v_ifencode          OUT varchar2,
  v_mobilevendor			OUT varchar2,
  v_mobilemodel				OUT varchar2,
  v_delivery          OUT varchar2,
  v_respcode					OUT varchar2
)
is
begin
    begin
    Select vsp_id,sid,sourceno,targetno,sendcontent,smscenterid,servicetype,
           encodetype,feeno,feetype,feevalue,moflag,fee_user_type,
           data_type,ifencode,mobile_vendor,mobile_model,Nvl(delivery,0)
    Into v_vspid,v_sid,v_sourceno,v_targetno,v_sendcontent,v_smscenterid,v_servicetype,
         v_encodetype,v_feeno,v_feetype,v_feevalue,v_moflag,v_feeusertype,
         v_datatype,v_ifencode,v_mobilevendor,v_mobilemodel,v_delivery
    From p_smsSwitch  Where smscenterid like '%'||v_smsid||'%' and sendflag='N' and rownum<2 order by sid;
    v_respcode :='00';   --success
    exception WHEN NO_DATA_FOUND Then
        v_respcode :='-8';
    end;
exception when OTHERS then
    v_respcode :='-9';
end;
/  