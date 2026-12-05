-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_feeparm_action 该过程通过给出操作码，
 * 返回代收费所需要的参数
 * in parm:act_code  out parm:service_id,fee_type,fee_code,mo_flag,respcode
 * create by kevin 2003/03/10
 * modify by kevin 2003/5/14 按端口取费率，增加in parm v_feeflag,v_destno
 * modify by kevin 2003/5/28 相同游戏代码对应不同记费代码
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_get_feeparm_action
( v_actcode          IN   VARCHAR2,
  v_feeflag					 IN   VARCHAR2,  --Y 包月出话单 N-平时发信息
  v_destno					 IN   VARCHAR2,
  v_serviceid        OUT  VARCHAR2,
  v_feetype          OUT  VARCHAR2,
  v_feecode          OUT  VARCHAR2,
  v_moflag	         OUT  NUMBER,
  v_fee_usertype     OUT  NUMBER,
  v_reg_delivery     OUT  NUMBER,
  v_respcode         OUT  VARCHAR2
 )
 IS

    ln_num1     number;
    ln_num2  number;
    ln_num3  number;
    ls_gsmno varchar2(11);
    ls_feetype	varchar2(3);
    ls_feevalue	varchar2(10);
    ln_moflag	number;
    ls_serviceid varchar2(8);
    ls_feeobj	varchar2(1);
    ls_debittype varchar2(1);
    ls_actcode   varchar2(30);
    ls_sertype   varchar2(10);
    ln_reg_delivery number default 0;
    ln_fee_usertype number default 0;
    ls_flag   varchar2(1);
    ls_feeflag varchar2(1);
    ls_service_id varchar2(10);
    ls_servicetype varchar2(10);



 BEGIN
    ls_actcode :=v_actcode;
    begin
       select service_type,ser_type,fee_flag into ls_servicetype,ls_serviceid,ls_feeflag from g_service where service_type=ls_actcode or alias=ls_actcode;
    exception WHEN NO_DATA_FOUND THEN
       v_respcode :='-2';  --没有该操作码
       return;
    end;

    --kevin+ 03/5/28
    if ls_feeflag='M' then  --一个代码对应多个记费代码
       begin
          Select service_id into ls_service_id From g_service_mult Where service_type=ls_servicetype and port_id=v_destno;
          ls_serviceid :=ls_service_id;
       exception WHEN NO_DATA_FOUND THEN
          ln_num1 :=0;    --不当一对多处理
       end;
    end if;

    --end +
    begin
      Select debit_type,to_char(fee),flag into ls_debittype,ls_feevalue,ls_flag from m_servicetype
          where service_id=ls_serviceid;

          if ls_flag='Y' then  --需要按端口费率不同
            Select debit_type,to_char(fee) into ls_debittype,ls_feevalue From m_servicetype_det
            Where service_id=ls_serviceid and port_id=v_destno;
          end if;
          if ls_debittype='D' then  --包月
             ls_feetype	:='03';
          elsif ls_debittype='F' then --免费
             ls_feetype :='01';
          else
             ls_feetype :='02';
          end if;
          if ls_debittype='D' and v_feeflag='Y' then
             v_reg_delivery :=2;   --记费话单
             v_feecode :=ls_feevalue;
          elsif ls_debittype='D' and v_feeflag='N' then
             v_reg_delivery :=0;   --记费话单
             v_feecode :=ls_feevalue;
          else
             v_reg_delivery :=ln_reg_delivery;
             v_feecode :=ls_feevalue;
          end if;
          v_serviceid	:=ls_serviceid;
          v_feetype	:=ls_feetype;
          v_moflag	:=0;
          v_fee_usertype:=ln_fee_usertype;
          v_respcode	:='0';        --成功
          Return;
    exception WHEN NO_DATA_FOUND THEN  --没定义收费代码
          v_respcode	:='-1';        --代收费但没定义收费代码，出错
          Return;
    end;


 EXCEPTION WHEN OTHERS THEN

    v_respcode :='-2';

 END;
/