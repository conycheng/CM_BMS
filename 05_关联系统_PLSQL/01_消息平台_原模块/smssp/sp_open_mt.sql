-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_open_mt
( v_gsm_nodest_terminal_id  IN   VARCHAR2,--接受短信的手机号码
  v_dst_no   IN   VARCHAR2,--源号码，SP的服务代码或长号码
  v_content  IN   VARCHAR2,--信息内容
  v_service_id   IN   VARCHAR2,--业务代码 
  v_delivery   IN   VARCHAR2,--计费标志：2代表产生话单，否则写0
  v_respcode   	  OUT  VARCHAR2
 )
 IS
    ls_gsmno         varchar2(11);
    ls_feetype       varchar2(3);
    ls_feevalue      varchar2(10);
    ln_moflag        number;
    ls_serviceid     varchar2(8);
    ls_feeobj        varchar2(1);
    ls_debittype     varchar2(1);
    ls_actcode       varchar2(30);
    ls_sertype       varchar2(10);
    ln_reg_delivery  number default 0;
    ln_fee_usertype  number default 0;
    ls_flag          varchar2(1);
    ls_feeflag       varchar2(1);
    ls_service_id    varchar2(10);
    ls_servicetype   varchar2(10);
    
 BEGIN
    ls_gsmno := v_gsmno;
    ls_destno:= v_destno;
    ls_actioncode := Upper(rtrim(ltrim((v_actcode))));
    
      Select debit_type,to_char(fee),flag
      into ls_debittype,ls_feevalue,ls_flag
      from m_servicetype
      where service_id=v_serviceid;
          if ls_flag='Y' then  --需要按端口费率不同
            Select debit_type,to_char(fee) into ls_debittype,ls_feevalue From m_servicetype_det
            Where service_id=ls_serviceid and port_id = ls_real_no;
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
 end;
/
