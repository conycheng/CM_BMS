-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_get_fee_user_parm
( v_actcode          IN   VARCHAR2,
  v_feeflag	     IN   VARCHAR2,  --Y 包月出话单 N-平时发信息
  v_destno	     IN OUT   VARCHAR2,
  v_serviceid        OUT  VARCHAR2,
  v_feetype          OUT  VARCHAR2,
  v_feecode          OUT  VARCHAR2,
  v_moflag	         OUT  NUMBER,
  v_fee_usertype     OUT  NUMBER,
  v_reg_delivery     OUT  NUMBER,
  v_respcode         OUT  VARCHAR2,
  v_create_date      OUT  DATE       -- added by xu yongzhi@2003.08.05
 )
 IS
    cursor c_service_mult(mult_type varchar2,mult_port varchar2) is
         Select port_id,service_id,create_date from g_service_mult
           where service_type = mult_type and mult_port like port_id||'%'
           order by port_id desc;

    c_service_mult_det c_service_mult%ROWTYPE;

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
    ls_flag        varchar2(1);
    ls_feeflag     varchar2(1);
    ls_service_id  varchar2(10);
    ls_servicetype  varchar2(10);
    ls_create_date  date;
   ls_temp_number   number;
   ls_real_port     varchar2(21);
   ls_port_id        varchar2(21);

 BEGIN
    ls_actcode :=v_actcode;
    ls_port_id := v_destno;
    begin                -- modified select by xu yongzhi@2003.08.05
       select service_type,ser_type,fee_flag,create_date into ls_servicetype,ls_serviceid,ls_feeflag,ls_create_date from g_service where service_type=ls_actcode or alias=ls_actcode;
    exception WHEN NO_DATA_FOUND THEN
       v_respcode :='-2';  --没有该操作码

       return;
    end;
    --kevin+ 03/5/28
    if ls_feeflag='M' then  --一个代码对应多个记费代码
       begin       -- modified select by xu yongzhi@2003.08.05
         ls_temp_number :=0;
         loop
          open c_service_mult(ls_servicetype,v_destno);
          fetch c_service_mult into c_service_mult_det;
          exit when c_service_mult%NOTFOUND;
           ls_serviceid := c_service_mult_det.service_id;
           ls_create_date := c_service_mult_det.create_date;
           ls_temp_number :=1;
           exit when ls_temp_number =1;
         end loop;
           if ls_temp_number =0 then
              v_respcode :='-5';
              return;
           end if;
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
          v_create_date :=ls_create_date;       -- added by xu yongzhi@2003.08.05
          v_respcode	:='0';        --成功
          begin
            select port_id into ls_port_id from g_service_longnb
              where service_type = ls_servicetype and longnb = v_destno;
            v_destno := ls_port_id;
            exception  when no_data_found then
              null;
          end;
          begin
            select port_id into ls_port_id from g_service_longnb
              where service_type ='PORT' and longnb = v_destno;
            v_destno := ls_port_id;
            exception when no_data_found then
             null;
          end;

          Return;
    exception WHEN NO_DATA_FOUND THEN  --没定义收费代码

          v_respcode	:='-1';        --代收费但没定义收费代码，出错
          Return;
    end;


 EXCEPTION WHEN OTHERS THEN
 dbms_output.put_line('sp_get_fee_user_parm'||sqlerrm);
    v_respcode :='-2';

 END;
/
