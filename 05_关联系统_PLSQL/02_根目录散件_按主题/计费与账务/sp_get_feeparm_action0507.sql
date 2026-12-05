-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_feeparm_action 该过程通过给出操作码，
 * 返回代收费所需要的参数
 * in parm:act_code  out parm:service_id,fee_type,fee_code,mo_flag,respcode
 * create by kevin 2003/03/10
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_get_feeparm_action
( v_actcode          IN   VARCHAR2,
  v_serviceid        OUT  VARCHAR2,
  v_feetype          OUT  VARCHAR2,
  v_feecode          OUT  VARCHAR2,
  v_moflag	     OUT  NUMBER,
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
    ls_sertype   varchar2(6);
    ln_reg_delivery number default 0;
    ln_fee_usertype number default 0;
    

 BEGIN
    ls_actcode :=v_actcode;
    begin
       select ser_type into ls_sertype from g_service where service_type=ls_actcode;
    exception WHEN NO_DATA_FOUND THEN
       v_respcode :='-2';  --没有该操作码
       return;
    end;
    Select fee_object,to_number(mo_flag),service_id into ls_feeobj,ln_moflag,ls_serviceid
    From m_sertype_parm Where ser_type=ls_sertype;
    If ls_feeobj='Y' Then   --是代收费业务
       begin
          select debit_type,to_char(fee) into ls_debittype,ls_feevalue from m_servicetype
          where service_id=ls_serviceid;
          if ls_debittype='D' then  --包月
             ls_feetype	:='03';
          elsif ls_debittype='F' then --免费
             ls_feetype :='01';
          else
             ls_feetype :='02';
          end if;
          v_serviceid	:=ls_serviceid;
          v_feetype	:=ls_feetype;
          v_feecode	:=ls_feevalue;
          v_moflag	:=ln_moflag;
          v_fee_usertype:=ln_fee_usertype;
          v_reg_delivery:=ln_reg_delivery;
          v_respcode	:='0';        --成功
          Return;
       exception WHEN NO_DATA_FOUND THEN  --没定义收费代码  
          v_respcode	:='-1';        --代收费但没定义收费代码，出错
          Return;
       end;
    Else   --不是代收费业务 则无所谓
          v_serviceid	:=ls_sertype;
          v_feetype	:='01';
          v_feecode	:='0';
          v_moflag	:='2';
          v_fee_usertype:=ln_fee_usertype;
          v_reg_delivery:=ln_reg_delivery;
          v_respcode	:='0';        --成功
          Return;

    End if;
     
 EXCEPTION WHEN OTHERS THEN

    v_respcode :='-2';   --可能业务代码都没定义 出错

 END;
/