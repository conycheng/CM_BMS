-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/* ***************************************
 *   该过程将m_portsettle_month中的数据按照fee_plan计算后
 *   放入m_debit,m_debit_det中等待收费
 *
 *   create by kevin  2003.4.5
 **********************************8 */

CREATE OR REPLACE procedure sp_feesettle_month
(ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm'))
IS

  ls_comid  varchar2(8);
  ls_msgtype   varchar2(6);
  ls_feeflag   varchar2(1);
  ln_basefee   number;
  ln_lgnum     number;
  ls_feeruler  varchar2(1);
  ln_feerate   number;
  ln_amount     number;
  ls_feeplan    varchar2(2);
  ln_fee        number;
  ls_debitid    varchar2(10);
  -- the error code
  n_sqlcode      number(10);
  v_errtext      varchar2(200);

  CURSOR c_info1 IS
    SELECT com_id,fee_plan   From m_company
      WHERE agent_id='' or agent_id is null and fee_plan is not null;

  CURSOR c_info2 IS
    SELECT agent_id,fee_plan   From m_agent;


BEGIN

  ln_amount :=0;
  OPEN c_info1;
  FETCH c_info1 INTO ls_comid,ls_feeplan;
  WHILE c_info1%FOUND LOOP
     Select sum(m.amount) into ln_amount From m_portsettle_month m,m_sertype_parm p
     Where m.ser_type = p.ser_type and p.fee_object='N' and m.com_id=ls_comid and settle_month=ls_date;

     Select fee_flag,base_fee,NVL(lg_num,0),fee_rule,Nvl(fee_rate,0) Into ls_feeflag,ln_basefee,ln_lgnum,ls_feeruler,ln_feerate
     From m_feeplan Where fee_plan = ls_feeplan;
     If ls_feeflag = 'D' Then   --包月
        if ls_feeruler = 'Y' then
            if ln_amount<=ln_lgnum then
               ln_fee :=ln_basefee;
            else
               ln_fee :=ln_amount * ln_feerate;
               --ln_fee  :=ln_basefee + (ln_amount - ln_lgnum) * ln_feerate;
            end if;
        else
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_basefee + (ln_amount - ln_lgnum)*ln_feerate;
           end if;

        end if;
     Elsif ls_feeflag = 'I' Then
        if ls_feeruler = 'Y' then
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_amount * ln_feerate;
           end if;
        else
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_lgnum * ln_basefee + (ln_amount - ln_lgnum)*ln_feerate;
           end if;
        end if;
     End if;

     if ln_fee>0 then
        Select m_debitid_seq.nextval Into ls_debitid From dual;
        Insert into m_debit(debit_id,com_id,debit_type,settle_flag,amount,debit_date,user_id,tran_date)
        Values(ls_debitid,ls_comid,'D','N',ln_fee,to_date(ls_date,'yyyy.mm'),'kevin',sysdate);

        Insert into m_debit_det(debit_id,fee_type,unit_fee,unit,qty,fee)
        Values(ls_debitid,'YJF',ln_basefee,'条',ln_amount,ln_fee);
     end if;
  FETCH c_info1 INTO ls_comid,ls_feeplan;
  END LOOP;
  CLOSE c_info1;
  commit;

  --计算代理人才的
  ln_amount :=0;
  OPEN c_info2;
  FETCH c_info2 INTO ls_comid,ls_feeplan;
  WHILE c_info2%FOUND LOOP
     Select sum(m.amount) into ln_amount From m_portsettle_month m,m_sertype_parm p
     Where m.ser_type = p.ser_type and  p.fee_object='N' and  m.settle_month=ls_date
     and m.com_id in (select c.com_id from m_company c where c.agent_id=ls_comid);

     Select fee_flag,base_fee,Nvl(lg_num,0),fee_rule,Nvl(fee_rate,0) Into ls_feeflag,ln_basefee,ln_lgnum,ls_feeruler,ln_feerate
     From m_feeplan Where fee_plan = ls_feeplan;
     If ls_feeflag = 'D' Then   --包月
        if ls_feeruler = 'Y' then
            if ln_amount<=ln_lgnum then
               ln_fee :=ln_basefee;
            else
               ln_fee :=ln_amount * ln_feerate;
               --ln_fee  :=ln_basefee + (ln_amount - ln_lgnum) * ln_feerate;
            end if;
        else
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_basefee + (ln_amount - ln_lgnum)*ln_feerate;
           end if;

        end if;
     Elsif ls_feeflag = 'I' Then
        if ls_feeruler = 'Y' then
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_amount * ln_feerate;
           end if;
        else
           if ln_amount<= ln_lgnum then
              ln_fee :=ln_amount * ln_basefee;
           else
              ln_fee  := ln_lgnum * ln_basefee + (ln_amount - ln_lgnum)*ln_feerate;
           end if;
        end if;
     End if;

     if ln_fee>0 then
        Select m_debitid_seq.nextval Into ls_debitid From dual;
        Insert into m_debit(debit_id,com_id,debit_type,settle_flag,amount,debit_date,user_id,tran_date)
        Values(ls_debitid,ls_comid,'D','N',ln_fee,to_date(ls_date,'yyyy.mm'),'kevin',sysdate);

        Insert into m_debit_det(debit_id,fee_type,unit_fee,unit,qty,fee)
        Values(ls_debitid,'YJF',ln_basefee,'条',ln_amount,ln_fee);
     end if;
  FETCH c_info2 INTO ls_comid,ls_feeplan;
  END LOOP;
  CLOSE c_info2;
  commit;
EXCEPTION
  WHEN OTHERS THEN
  n_sqlcode := sqlcode;
  v_errtext := sqlerrm;
  rollback;
  insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  values
    ('sp_portsettle_month',n_sqlcode,v_errtext,sysdate);
  commit;
    raise_application_error(-20007, SQLERRM||'error happen!');
END
;
/