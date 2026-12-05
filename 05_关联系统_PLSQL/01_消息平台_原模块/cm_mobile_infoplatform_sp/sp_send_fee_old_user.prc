-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_send_fee_old_user
 is
 -- 游标：用来从m_fee_user里取出用户的信息。
   cursor c_cust(count_month date) is
     select * from m_fee_user
     where settle_month = to_char(count_month,'yyyy-mm')
     and status ='A';

   c_cust_det     c_cust%ROWTYPE;
   set_month      varchar2(10);
   set_date       date;
   ls_service_type    varchar2(10);
   ls_port_id         varchar2(20);
   ls_service_id      varchar2(20);
   ls_feetype        varchar2(3);
   ls_feecode        varchar2(7);
   ln_moflag         number;
   ln_usertype       number;
   ln_reg_delivery   number;
   ls_respcode       varchar2(5);
   ls_gsm_no          varchar2(15);
   ls_sid            varchar2(15);
   ls_status         varchar2(3);
   ls_fee_status     varchar2(3);
   ls_mobile_com     varchar2(4);
   ls_create_time     date;
   ls_game_createdate  date;

   -- the error code
        n_sqlcode               number(10);
        v_errtext	        varchar2(200);

 begin
   set transaction use rollback segment r_large;

--   if to_char(sysdate,'dd') ='01' then
    -- 每月1号的处理发送老用户的记费包
   open c_cust(add_months(sysdate,-1));
   loop
   fetch c_cust into c_cust_det;
   exit when c_cust%NOTFOUND;
      ls_service_type := c_cust_det.service_type;
      ls_port_id  := c_cust_det.port_id;
      ls_gsm_no    := c_cust_det.gsm_no;
      ls_service_id :=c_cust_det.service_id;
      ls_create_time :=c_cust_det.create_time;

  --    sp_get_fee_user_parm(ls_service_type,'Y',ls_port_id,ls_service_id,ls_feetype,ls_feecode,ln_moflag,ln_usertype,ln_reg_delivery,ls_respcode,ls_game_createdate);

           --把数据加入m_fee_user 改settle_month 和fee_status
           if to_char(ls_game_createdate,'yyyymmdd')<=to_char(sysdate,'yyyymmdd') then
             ls_fee_status :='3';
           else
             ls_fee_status :='0';
           end if;

           insert into m_fee_user(service_type,service_id,port_id,gsm_no,create_time,status,fee_status,settle_month,last_modified)
           values(ls_service_type,ls_service_id,ls_port_id,ls_gsm_no,ls_create_time,'A',ls_fee_status,to_char(sysdate,'yyyy-mm'),sysdate);
   end loop;
   close c_cust;
 --  end if ;
   commit;
   return;
 exception WHEN OTHERS THEN
    n_sqlcode := sqlcode;
  v_errtext := sqlerrm;
  ROLLBACK;
  insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  values
    ('sp_send_fee_old_user',n_sqlcode,v_errtext,sysdate);
  commit;
  return;
 end sp_send_fee_old_user;
/
