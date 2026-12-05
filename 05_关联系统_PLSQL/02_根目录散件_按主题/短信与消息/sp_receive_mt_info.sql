-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *****************************************************
 * sp_receive_mt_info 该过程给业务前置机接收下行信息用
 * 存于p_smsswitch表中，等待处理
 * 返回值  00--成功  -1 --非空项没填  -2 --所填值出错  -9 --其他错误
 * create by kevin 03/4/28
 ****************************************************** */
 CREATE OR REPLACE PROCEDURE sp_receive_mt_info
 (v_vspid       IN  varchar2,
  v_sourceno		IN	varchar2,
  v_targetno		IN 	varchar2,
  v_sendcontent	IN	varchar2,
  v_servicetype	IN	varchar2,
  v_encodetype	IN	varchar2,
  v_feeno				IN	varchar2,
  v_feetype			IN	varchar2,
  v_feevalue		IN	varchar2,
  v_moflag			IN	varchar2,
  v_feeusertype	IN	varchar2,
  v_datatype		IN	varchar2,
  v_ifencode    IN  varchar2,
  v_mobilevendor	IN	varchar2,
  v_mobilemodel		IN	varchar2,
  v_reg_delivery  IN  varchar2,
  v_respcode		OUT		varchar2
  )
IS
  ls_smsid      varchar2(10);
  ls_str				varchar2(1000);
  ls_str1				varchar2(1000);

BEGIN

if (v_sourceno is null) or (v_targetno is null) or (v_sendcontent is null) or (v_servicetype is null) or (v_feetype is null) then
   v_respcode :='-1';
   return;
end if;
   If v_sourceno='' or v_targetno='' or v_sendcontent='' or v_servicetype='' or v_feetype='' Then
      v_respcode := '-1';
      Return;
   End if;
   If v_feetype not in ('01','02','03','04','05') Then
      v_respcode :='-2';
      Return;
   End if ;
   If substr(v_sourceno,1,2)<>'13' Then
      ls_smsid  :=v_sourceno;
   else
      ls_smsid  :='09580';
   End if;

   Insert into p_smsswitch(sid,vsp_id,sourceno,targetno,sendcontent,smscenterid,servicetype,encodetype,
                           feeno,feetype,feevalue,moflag,fee_user_type,data_type,ifencode,
                           mobile_vendor,mobile_model,intime,sendflag,delivery)
   Values(sid_seq.nextval,v_vspid,v_sourceno,v_targetno,v_sendcontent,ls_smsid,v_servicetype,v_encodetype,
          v_feeno,v_feetype,v_feevalue,v_moflag,v_feeusertype,v_datatype,v_ifencode,v_mobilevendor,
          v_mobilemodel,sysdate,'N',v_reg_delivery);
   commit;
   v_respcode :='00';
EXCEPTION WHEN OTHERS THEN
   rollback;
   v_respcode :='-9';

END;
/  