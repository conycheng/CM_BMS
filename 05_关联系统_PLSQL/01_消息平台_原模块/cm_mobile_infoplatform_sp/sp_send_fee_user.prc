-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_send_fee_user
 is
 -- 游标：用来从m_fee_user里取出用户信息。0为还没发记费信息，3为一定要发记费信息的
   cursor c_current is
     select service_type,service_id,port_id,gsm_no,status,fee_status,fee_send_count,create_time,cancel_time,last_modified
      from m_fee_user
     where settle_month = to_char(sysdate,'yyyy-mm')
     and (fee_status ='0' or fee_status ='3' or fee_status ='1') for update;

   c_current_det     c_current%ROWTYPE;
   set_month      varchar2(10);
   set_date       date;
   ls_service_type   varchar2(10);
   ls_port_id        varchar2(21);
   ls_service_id     varchar2(10);
   ls_feetype        varchar2(3);
   ls_feecode        varchar2(7);
   ls_fee_send_count number;
   ln_moflag         number;
   ln_usertype       number;
   ln_reg_delivery   number;
   ls_respcode       varchar2(5);
   ls_gsm_no         varchar2(21);
   ls_sid            varchar2(15);
   ls_status         varchar2(5);
   ls_fee_status     varchar2(5);
   ls_last_modified  date;
   ls_mobile_com     varchar2(4);
   ls_cancel_time     date;
   ls_create_time     date;
   ls_game_createdate date;
   ls_confirm        number; -- 0 不发，1 发
   ls_flag           varchar2(10);

   -- the error code
        n_sqlcode               number(10);
        v_errtext               varchar2(200);

 begin
 set transaction use rollback segment r_large;
   open c_current;
   loop
   <<start_loop_point>>
   fetch c_current into c_current_det;
   exit when c_current%NOTFOUND;
      ls_confirm      := 0;
     ls_service_type := c_current_det.service_type;
      ls_port_id      := c_current_det.port_id;
      ls_gsm_no       := c_current_det.gsm_no;
      ls_service_id   := c_current_det.service_id;
      ls_create_time  := c_current_det.create_time;
      ls_cancel_time  := c_current_det.cancel_time;
      ls_fee_status   := c_current_det.fee_status;
      ls_fee_send_count := c_current_det.fee_send_count;
      ls_status       := c_current_det.status;
      ls_last_modified := c_current_det.last_modified;
      ls_flag         :='首发';

      --开始判断是否要发记费包的过程
      sp_get_fee_user_parm(ls_service_type,'Y',ls_port_id,ls_service_id,ls_feetype,ls_feecode,ln_moflag,ln_usertype,ln_reg_delivery,ls_respcode, ls_game_createdate);

      if ls_respcode !='0' then
        GOTO start_loop_point;
      end if;

      if to_char(ls_game_createdate,'yyyymmdd')<=to_char(sysdate,'yyyymmdd') then   --游戏已开？


         ls_mobile_com := substrb(ls_gsm_no,1,3);
         if ls_mobile_com >='135' then   --区别不同的手机号码是属于那个公司的。>=135是移动，联通为<135
              --开始处理移动的手机的记费情况
             if to_char(ls_game_createdate,'dd')>'15' and to_char(ls_game_createdate,'yyyymm')>=to_char(sysdate,'yyyymm') then   --用户必须交本月的？

                  update m_fee_user set fee_status ='4',last_modified = sysdate where current of c_current;
             else if to_char(ls_create_time,'dd')>'20' and to_char(ls_create_time,'yyyymm')>=to_char(sysdate,'yyyymm') then    --用户在20号后注册
                      update m_fee_user set fee_status ='4',last_modified = sysdate where current of c_current;
                  else if ls_fee_status ='3' then  --用户必须交本月的钱
                       ls_confirm := 1;
                       else  if ls_fee_status ='0' then  --其他正常使用的用户
                                 if ls_status ='A' then --没有取消服务的
                                     if sysdate - ls_create_time >= 3  then  --并且使用超过了72小时
                                        ls_confirm := 1;
                                     end if;
                                 end if;

                              end if;
                       end if;
                  end if;
             end if;
        --结束移动手机的记费包情况处理
      else
        --开始联通手机的记费包处理情况  modified by xuyongzhi@2003-09-19
        -- 下列是20号前的情况 同时是89598的处理情况
         if ls_port_id like '89598%' then
               if ls_fee_status ='0' then
                   ls_confirm :=1 ; --需要发记费包
               end if;
               if ls_fee_status ='3' then
                   ls_confirm :=1 ;
               end if;
               --结束89598端口处理
         else
          --  9.20后深圳联通新的记费包发送规定,
            ls_confirm :=1;  --先假设所有的联通用户都需要发记费包

            if to_char(sysdate,'dd')>=15 then  --处理15号后的情况
               if ls_create_time<to_date(to_char(sysdate,'yyyymm')||'01','yyyymmdd') then  --老用户
                  if ls_status ='S' then
                     ls_feecode :=to_char(to_number(ls_feecode)/2);
                   end if;  --结束老用户15号前取消的费用扣半处理
                  --结束老用户的处理
               else
                  --开始本月新用户的处理
                 if ls_create_time>to_date(to_char(sysdate,'yyyymm')||'15','yyyymmdd') then --新用户如果其在15号后注册
                    ls_feecode :=to_char(to_number(ls_feecode)/2);
                 end if ;--结束新用户15号后的费用扣半处理
               end if;  --结束本月用户的处理

           else  --处理15号前的情况
              if ls_create_time<to_date(to_char(sysdate,'yyyymm')||'01','yyyymmdd') then  --老用户
                ls_confirm :=0 ; --老用户在15号前不发记费包
              end if; --其他用户，发记费包，费用全额

            end if;  --结束按时间分段的处理。
            if (sysdate - ls_create_time) <=3 then --新包月用户免费试用3天 modified by hu haishu 2003/11/13
            	ls_confirm := 0;
            end if; --新包月用户免费试用3天处理结束
         end if; --结束除89598的其他情况处理
        --结束联通手机的记费包处理情况
      end if;
     else --游戏还没有开始
     ls_confirm :=0; --游戏还没开始，不发记费包
     end if;
      --处理手机在等待回收状态的情况,如果在再次发记费包时还没有回收状态的，再次发记费包
      if ls_fee_status ='1' then
              if ls_fee_send_count <20 then
                  ls_confirm := 1;
                  ls_flag    := '再发';
              else
                 -- ls_confirm := 0;
		  ls_confirm := 1;
              end if;
      else if ls_fee_send_count >30 then
                 ls_confirm :=0;
           end if;
      end if;

     --结束处理等待回收状态的情况
      if ls_confirm = 1 then
         --开始发记费包过程
          -- 把记录加入p_smsswitch来发送记费包
       select sid_seq.nextval into ls_sid from dual;
       --发送记费包中moflag等参数有特殊含义，需要修改时需要先查请再改
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
        Values(ls_sid,'cmims','0',ls_port_id,ls_gsm_no,'发送计费包',ls_port_id,
              0,ls_service_id,2,ls_feetype,ls_feecode,3,'N',sysdate,0,2);

         insert into m_mwfee_send_log(sid,gsm_no,service_type,port_id,settle_month,status,flag)
         values(ls_sid,ls_gsm_no,ls_service_type,ls_port_id,to_char(sysdate,'yyyy-mm'),'S',ls_flag);

         update m_fee_user set fee_status = '1',fee_send_count = fee_send_count+1,last_modified = sysdate
         where current of c_current;

      end if; --  end ls_confirm =1 发记费包
   end loop;
   close c_current;

   commit;
   return;
 exception WHEN OTHERS THEN
  n_sqlcode := sqlcode;
  v_errtext := sqlerrm;
  ROLLBACK;
  insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  values
    ('sp_send_fee_user',n_sqlcode,v_errtext,sysdate);
  commit;
  return;
 end sp_send_fee_user;
/
