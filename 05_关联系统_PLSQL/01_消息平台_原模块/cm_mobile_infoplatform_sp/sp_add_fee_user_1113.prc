-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_add_fee_user_1113
(
 in_gsm_no            in varchar2,
 in_service_type      in varchar2,
 in_service_id        in varchar2,
 in_port_id           in varchar2,
 out_res_code         out varchar2
)
is
  ls_settle_month    varchar2(10);
  ls_status          varchar2(5);
  ls_create_time     date;
  ls_fee_status      varchar2(5);
  ls_mobile_com     varchar2(4);
  ls_gsm_no         varchar2(21);
  ls_service_id     varchar2(21);
  ls_service_type   varchar2(21);
  ls_port_id        varchar2(21);
  ls_cancel_time    date; --modified by hu haishu 2003/11/13
begin
  ls_settle_month  := to_char(sysdate,'yyyy-mm');
  ls_gsm_no        :=ltrim(rtrim(in_gsm_no));
  ls_service_type  :=ltrim(rtrim(in_service_type));
  ls_service_id    :=ltrim(rtrim(in_service_id));
  ls_port_id       :=ltrim(rtrim(in_port_id));
/*
      select status,create_time,fee_status into ls_status,ls_create_time,ls_fee_status from m_fee_user
         where settle_month = ls_settle_month and gsm_no = ls_gsm_no
         and service_type = ls_service_type; --and service_id = ls_service_id  and  port_id = ls_port_id;   --modified by xuyongzhi@2003-10-08
*/
      --modified by hu haishu 2003/11/13
      select status,create_time,fee_status,cancel_time into ls_status,ls_create_time,ls_fee_status,ls_cancel_time from m_fee_user
         where settle_month = ls_settle_month and gsm_no = ls_gsm_no
         and service_type = ls_service_type; --and service_id = ls_service_id  and  port_id = ls_port_id;   --modified by xuyongzhi@2003-10-08
      if ls_status = 'S' then   --用户本月重开通
          begin
            ls_mobile_com := substrb(in_gsm_no,1,3);
            if ls_mobile_com >='135' then   --区别不同的手机号码是属于那个公司的。>=135是移动，联通为<135

                if to_char(ls_create_time,'dd')>'20' and to_char(ls_create_time,'yyyymm') = to_char(sysdate,'yyyymm') then

                     ls_fee_status :='4';
                else
                     ls_fee_status :='3';
                end if;
            end if;   --结束对移动公司手机用户的处理
            if ls_mobile_com <'135' then --联通手机处理 modified by hu haishu 2330/11/13
            	--当月取消又开通的收当月的费用
            	if to_char(ls_create_time,'yyyymm') = to_char(sysdate,'yyyymm') and to_char(ls_cancel_time,'yyyymm') =  to_char(sysdate,'yyyymm') then
            		ls_fee_status :='3';
            	end if;
            end if;  --结束对联通公司手机用户的处理

               --其他情况保留原先的记费状态
          update m_fee_user set create_time=sysdate,
                              cancel_time='',
                              port_id = ls_port_id,
                              service_id = ls_service_id,
                              status='A',
                              fee_status=ls_fee_status,
                              fee_send_count = 0,
                              last_modified=sysdate
          where settle_month = ls_settle_month and gsm_no = ls_gsm_no
          and service_type = ls_service_type;-- and service_id = ls_service_id and port_id = ls_port_id;  --modified by xu yongzhi@2003-10-08

             out_res_code :='0';

          exception when others then
            out_res_code :='-1';
            return;
        end;
      else
        out_res_code :='-1';
      end if;
   commit;

 return;
exception  when NO_DATA_FOUND then
       --新用户加入
    begin
      ls_mobile_com := substrb(in_gsm_no,1,3);
      if ls_mobile_com >='135' then   --区别不同的手机号码是属于那个公司的。>=135是移动，联通为<135

          if to_char(sysdate,'dd')>'20' then
                ls_fee_status :='4';
          else
                ls_fee_status :='0';
          end if;
       else
          ls_fee_status :='0';
       end if;   --结束对不同公司手机用户的处理
       insert into m_fee_user(gsm_no,service_type,service_id,port_id,settle_month,create_time,

                          status,fee_status,last_modified)
       values(in_gsm_no,in_service_type,in_service_id,in_port_id,ls_settle_month,sysdate,'A',ls_fee_status,sysdate);

       commit;
       out_res_code :='0';
      exception when others then
         out_res_code :='-1';
    return;
   end;

end sp_add_fee_user_1113 ;
/
