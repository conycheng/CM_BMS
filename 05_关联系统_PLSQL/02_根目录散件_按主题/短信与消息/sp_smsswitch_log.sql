-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_smsswitch_log 该SP完成从P_smsswitch到
 * p_smsswitch_log的数据搬移，每5分钟执行一
 * 次，条件是sendflag<>'N'
 * create by kevin 03/5/7
 * modify by :
 * ********************************************* */
 Create or Replace Procedure sp_smsswitch_log

 is
    v_SmsSwitchData p_smsswitch%ROWTYPE;
    CURSOR c_Statistics IS
    SELECT *
      FROM p_smsswitch
      WHERE sendflag<>'N' For update;
 begin
   OPEN c_Statistics;
   FETCH c_Statistics INTO v_SmsSwitchData;
   WHILE c_Statistics%FOUND LOOP
     Insert into P_SmsSwitch_log
     Values(v_SmsSwitchData.sid,
            v_SmsSwitchData.vsp_id,
            v_SmsSwitchData.sourceno,
            v_SmsSwitchData.targetno,
            v_SmsSwitchData.sendcontent,
            v_SmsSwitchData.smscenterid,
            v_SmsSwitchData.data_type,
            v_SmsSwitchData.ifencode,
            v_SmsSwitchData.service_id,
            v_SmsSwitchData.mobile_vendor,
            v_SmsSwitchData.mobile_model,
            v_SmsSwitchData.servicetype,
            v_SmsSwitchData.encodetype,
            v_SmsSwitchData.feeno,
            v_SmsSwitchData.feetype,
            v_SmsSwitchData.feevalue,
            v_SmsSwitchData.moflag,
            v_SmsSwitchData.sendflag,
            v_SmsSwitchData.intime,
            v_SmsSwitchData.fee_user_type,
            v_SmsSwitchData.delivery
            );
      DELETE FROM P_SmsSwitch WHERE current of c_Statistics;
   FETCH c_Statistics INTO v_SmsSwitchData;
   END LOOP;
   CLOSE c_Statistics;
   Commit;

 exception WHEN OTHERS THEN
     Rollback;

 end;
/ 