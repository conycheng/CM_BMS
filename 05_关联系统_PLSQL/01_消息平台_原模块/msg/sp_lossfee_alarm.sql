-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* *******************************************************************
 * sp_lossfee_alarm 该SP当用户的费用除于押金《10%时报警给相关人员
 * JOB调用
 * create by kevin :03/5/27
 * modify by
 ******************************************************************* */
 Create or Replace Procedure sp_lossfee_alarm
 is
   cursor c_com is
      select com_id,passwd,debit_type,amount,com_gsmno,deposit,info_fee from m_company where agent_id is null;
   cursor c_agent is
      select agent_id,passwd,debit_type,amount,tel_no,deposit,info_fee from m_agent;

   ls_debittype    varchar2(2);
   ln_amount       number;
   ls_comgsmno     varchar2(15);
   ln_deposit      number;
   ln_infofee      number;
   ls_comid        varchar2(8);
   ls_passwd       varchar2(10);
   this_content    varchar2(140);
   this_calltype   varchar2(4);
   this_term_flag  varchar2(2);
   ls_termflag     varchar2(1);
   ls_agentid      varchar2(8);
 begin
     Open c_com;
     Loop
     Fetch c_com into ls_comid,ls_passwd,ls_debittype,ln_amount,ls_comgsmno,ln_deposit,ln_infofee;
     exit WHEN c_com%NOTFOUND;
        if (ln_amount/ln_deposit<0.1) and (ln_amount>ln_infofee) then
           Update m_company Set amount=amount - ln_infofee Where com_id=ls_comid ;
           if substr(ls_comgsmno,1,3)<'135' then
              ls_termflag :='U';
           else
              ls_termflag :='M';
           end if;
           Select p.call_type,p.term_flag into this_calltype,this_term_flag
           From m_port p,m_comport c  Where p.port_id=c.port_id and
           c.com_id=ls_comid and c.mo_flag='MT' and c.term_flag=ls_termflag;

           this_content :='帐号'||ls_comid ||'由于余额小于押金的10%，请及时续缴费用。';
           insert into m_callmsg values  (m_call_id.nextval,ls_comid,ls_passwd,this_calltype,this_term_flag,null,ls_comgsmno,'A00',this_content,'N','N',sysdate,'sp');

        end if;
     End loop;
     close c_com;
     commit;
     Open c_agent;
     Loop
     Fetch c_agent into ls_agentid,ls_passwd,ls_debittype,ln_amount,ls_comgsmno,ln_deposit,ln_infofee;
     exit WHEN c_agent%NOTFOUND ;
        if (ln_amount/ln_deposit<0.1) and (ln_amount>ln_infofee) then
           Update m_agent Set amount=amount - ln_infofee Where agent_id=ls_agentid ;
           select com_id,passwd into ls_comid,ls_passwd from m_company where agent_id=ls_agentid and rownum<2;
           if substr(ls_comgsmno,1,3)<'135' then
              ls_termflag :='U';
           else
              ls_termflag :='M';
           end if;
           Select p.call_type,p.term_flag into this_calltype,this_term_flag
           From m_port p,m_comport c  Where p.port_id=c.port_id and
           c.com_id=ls_comid and c.mo_flag='MT' and c.term_flag=ls_termflag;

           this_content :='用户'||ls_agentid ||'由于余额小于押金的10%，请及时续缴费用。';
           insert into m_callmsg values  (m_call_id.nextval,ls_comid,ls_passwd,this_calltype,this_term_flag,null,ls_comgsmno,'A00',this_content,'N','N',sysdate,'sp');

        end if;
     End loop;
     close c_agent;
     commit;

exception WHEN OTHERS THEN
  ROLLBACK;
 end;
/ 