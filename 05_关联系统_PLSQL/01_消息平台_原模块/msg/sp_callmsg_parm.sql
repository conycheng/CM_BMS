-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*  procedure  sp_callmsg_parm                *
 *  create by  kevin 2001.4                  *
 *  modify by kevin 01/9/7  add com_id(cust_id) & passwd
 *  modify by kevin 01/12/11 infoplat change
 *  modify by kevin 02/1/09  support send big & big5 information,use
 *         as_flag identify this function
 *         'G'--big  'B'--big5  'D'--binary
 *         kevin 02/08/12 为新网关而改造，源自sp_callmsg_pay
 *******************************************8 */


create or replace procedure sp_callmsg_parm
( ascom_id          in   varchar2,     --add kevin 01/9/7
  aspasswd          in   varchar2,     --add kevin 01/9/7
  as_termflag     in   varchar2,
  as_stnid        in   varchar2,
  as_userno       in   varchar2,
  as_msgtype      in   varchar2,
  as_payflag      in   varchar2,
  as_flag         out  varchar2,
  as_respcode     out  varchar2
  )
  is
     ls_custid    varchar2(10);
     ls_debittype  varchar2(1);
     ls_status     varchar2(1);
     ld_duedate    date;
     ln_amount     number;
     ls_tranid     varchar2(10);
     ls_sinprice   varchar2(7);
     ln_fee        number;
     ls_msgtype    varchar2(10);
     ls_through    varchar2(8);
     ls_comflag    varchar2(1);
     ls_sertypelist varchar2(100);
     ls_tablename   varchar2(40);
     ls_infocode    varchar2(50);
     ls_comid       varchar2(10); --mps modify 2002-01-31
     ls_feetype		varchar2(2);
     ls_moflag		varchar2(1);
     


  begin
     as_flag :='                 ';
     as_respcode :='1';

     ls_msgtype :=as_msgtype;
     ls_comflag :=substrb(ascom_id,1,1);
     begin
     IF ls_comflag='8' then
        Select status,debit_type,service_type,end_date,amount,info_fee,term
         Into  ls_status,ls_debittype,ls_through,ld_duedate,ln_amount,ln_fee,ls_infocode
        From m_company
        Where com_id=ascom_id and passwd=aspasswd;
        --kevin+ 2002.5.30
        begin
            select to_char(Nvl(fee_value,0)),fee_type,mo_flag
             into ls_sinprice,ls_feetype,ls_moflag from m_sertype_parm
            where ser_type=ls_msgtype;
        exception WHEN OTHERS THEN
            ls_sinprice :='10';
            ls_feetype :='02';
            ls_moflag :='2';
            ls_msgtype  :='A00';
        end;
        --end kevin
        if ls_infocode not in ('G','B','D') then
           ls_infocode :='G';
        elsif ls_infocode is null then
           ls_infocode :='G';
        end if;
        if ls_through = 'through' then
           as_flag :='0'||ls_infocode;    --用户名需透传
        else
           as_flag :='1'||ls_infocode;    --传公共用户名和密码
        end if;

        if ls_status<>'A' then
           as_respcode := '2';   --user already stop service
           Return;
        end if;
        if ls_debittype='I' and (ln_amount - ln_fee)<=0 then
           as_respcode :='3';   -- balance not enough to pay
           Return;
        end if;
        if ls_debittype='D' and (trunc(sysdate) > trunc(ld_duedate)) then
           as_respcode :='4';   -- now is duedate(服务期已到)
           Return;
        end if;
        --kevin + 2002.5.30
        as_flag :=as_flag ||RPAD(ls_msgtype,6)||ls_feetype||ls_moflag||LPAD(ls_sinprice,6,0);
        --end kevin
     ELSIF ls_comflag='1' then
        as_flag :='1G';
        --mps modify 2002-01-31
        Select ser_type_list, amount,due_date,com_id Into ls_sertypelist,ln_amount,ld_duedate,ls_comid
        From m_cust Where cust_id=ascom_id and passwd=aspasswd;

        --mps modify 2002-01-31
        If ls_msgtype='A00' Then
            if trunc(sysdate)>trunc(ld_duedate) then
               as_respcode :='4';   -- now is duedate(服务期已到)
               Return;
            end if;

            if ls_comid='' then
               as_respcode :='1';   ---user not found
               Return;
            End if;
            Select status,debit_type,service_type,end_date,amount,info_fee,term
            Into  ls_status,ls_debittype,ls_through,ld_duedate,ln_amount,ln_fee,ls_infocode
            From m_company Where com_id=ls_comid;
            if ls_infocode not in ('G','B','D') then
               ls_infocode :='G';
            elsif ls_infocode is null then
                  ls_infocode :='G';
            end if;
            if ls_through = 'through' then
               as_flag :='0'||ls_infocode;    --用户名需透传
            else
                as_flag :='1'||ls_infocode;    --传公共用户名和密码
            end if;
        begin
            select to_char(Nvl(fee_value,0)*100),fee_type,mo_flag
             into ls_sinprice,ls_feetype,ls_moflag from m_sertype_parm
            where ser_type=ls_msgtype;
        exception WHEN OTHERS THEN
            ls_sinprice :='10';
            ls_msgtype  :='A00';
        end;
           if ls_status<>'A' then
              as_respcode := '2';   --user already stop service
              Return;
           end if;
           if ls_debittype='I' and (ln_amount - ln_fee)<=0 then
              as_respcode :='3';   -- balance not enough to pay
              Return;
           end if;
           if ls_debittype='D' and (trunc(sysdate) > trunc(ld_duedate)) then
              as_respcode :='4';   -- now is duedate(服务期已到)
              Return;
           end if;
           as_flag :=as_flag ||RPAD(ls_msgtype,6)||ls_feetype||ls_moflag||RPAD(ls_sinprice,7);
           
           as_respcode :='0';
           return;
        End if; --mps modify
        If ls_msgtype='WEB' Then
            if trunc(sysdate)>trunc(ld_duedate) then
               as_respcode :='4';   -- now is duedate(服务期已到)
               Return;
            end if;
            Else
           Select debit_type,status,due_date Into ls_debittype,ls_status,ld_duedate
           From  m_football_info Where cust_id=ascom_id and ser_type=ls_msgtype;

           If (ls_sertypelist is null) Or (ls_sertypelist='') Then
             as_respcode := '1'; ---user no  service
             Return;
           End if;
           If ls_debittype='D' and trunc(sysdate)>trunc(ld_duedate) Then
              as_respcode :='4';   -- now is duedate(服务期已到)
              Return;
           End if;
           If ls_debittype='I' and (ln_amount - ln_fee)<=0 then
              as_respcode :='3';   -- balance not enough to pay
              Return;
           End if;
           End if;

     ELSE
         as_respcode := '1'; ---user not found
         Return;
     END IF;
     EXCEPTION WHEN NO_DATA_FOUND THEN
         as_respcode := '1'; ---user not found
         Return;
     end;
     If ls_debittype='I' and (ln_amount - ln_fee)>0 then
        if ls_comflag='8' then
           Update m_company Set amount=amount - ln_fee
           Where com_id=ascom_id ;
           COMMIT;
        else
           Update m_cust Set amount=amount - ln_fee
           Where cust_id=ascom_id ;
           COMMIT;
        end if;
     End if;
     as_respcode :='0';
     EXCEPTION WHEN OTHERS THEN
       as_respcode :='9';    --other error
       Rollback;
 end;
/
