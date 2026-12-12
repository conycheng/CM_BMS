-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_fee_parm 该过程通过给出润迅业务代码，
 * 返回代收费所需要的参数
 * in parm:service_type  out parm:service_id,fee_type,fee_code,mo_flag,respcode
 * create by kevin 2003/03/10
 * modify by kevin 2003/5/14 代收费按端口费率不同
 * modify by kevin 2003/5/14 add in parm v_feeflag if ='N'(包月平时发送信息) =‘Y’ 发记费包
 ************************************************* */

 CREATE OR REPLACE PROCEDURE sp_get_fee_parm
( v_servicetype      IN   VARCHAR2,
  v_feeflag          IN   VARCHAR2,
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
    ln_reg_delivery number default 0;
    ln_fee_usertype number default 0;
    ls_flag   varchar2(1);


 BEGIN
    Select fee_object,to_number(mo_flag),service_id into ls_feeobj,ln_moflag,ls_serviceid
    From m_sertype_parm Where ser_type=v_servicetype;
    If ls_feeobj='Y' Then   --是代收费业务
       begin
          select debit_type,to_char(fee),flag into ls_debittype,ls_feevalue,ls_flag from m_servicetype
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
             v_feecode :='0';
          else
             v_feecode :=ls_feevalue;
          end if;
          v_serviceid	:=ls_serviceid;
          v_feetype	:=ls_feetype;
          v_moflag	:=ln_moflag;
          v_fee_usertype:=ln_fee_usertype;
          v_respcode	:='0';        --成功
          Return;
       exception WHEN NO_DATA_FOUND THEN  --没定义收费代码
          v_respcode	:='-1';        --代收费但没定义收费代码，出错
          Return;
       end;
    Else   --不是代收费业务 则无所谓
          v_serviceid	:=v_servicetype;
          v_feetype	:='01';
          v_feecode	:='0';
          if v_servicetype='FJINF' then
             v_moflag :=3;
          else
             v_moflag	:=2;
          end if;
          v_fee_usertype:=ln_fee_usertype;
          v_reg_delivery:=ln_reg_delivery;
          v_respcode	:='0';        --成功
          Return;

    End if;

 EXCEPTION WHEN OTHERS THEN

    v_respcode :='-2';   --可能业务代码都没定义 出错

 END;
/