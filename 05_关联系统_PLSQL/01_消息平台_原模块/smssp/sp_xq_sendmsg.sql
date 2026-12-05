-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_xq_sendmsg

is
  ls_gsm_no        	varchar2(21);
  ls_out_act_code  	varchar2(140);
  ls_out_content	  varchar2(140);

  ls_dst_no      	varchar2(21);

  ls_temp      varchar2(140);
  ls_temp_str	      varchar2(140);

  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);


  ls_resp_code varchar2(200);

  m_cust   mlogic_xq_cust%rowtype;
  m_xq_type mlogic_xq_type%rowtype;
  m_xq_temp mlogic_xq_temp%rowtype;
  ls_smscenterid varchar2(21);
  ln_seq_no number(3);
  ln_daily_no number(2);
  ld_sysdate date:= sysdate;


  cursor c_cust is select * from mlogic_xq_cust where status = 'A';
  exception1 exception;

procedure get_belong
(in_gsm_no in varchar2,
 out_access_no out varchar2)
is
begin
  if substr(in_gsm_no,1,3) in ('130','131','132','133') then
    out_access_no := '8018';
  else
    out_access_no := '09580';
  end if;
end;


begin
      open c_cust;
      loop
        fetch c_cust into m_cust;
        exit when c_cust%notfound;
        select * into m_xq_type from mlogic_xq_type where xq_type = m_cust.xq_type;
        if (trunc(sysdate) > trunc(m_cust.tran_date)
           or (trunc(sysdate) = trunc(m_cust.tran_date) and m_xq_type.freq > m_cust.daily_no)) then
           if trunc(sysdate) > trunc(m_cust.tran_date) then
             ln_daily_no := 1;
           else
             ln_daily_no := m_cust.daily_no +1;
           end if;
           begin
             select xq_detail into ls_out_content from mlogic_xq_detail
               where xq_type = m_cust.xq_type and seq_no = m_cust.seq_no + 1;
             ln_seq_no := m_cust.seq_no + 1;
           exception
             when others then
             ln_seq_no := 1;
           end;

           update mlogic_xq_cust set seq_no = ln_seq_no,
             daily_no = ln_daily_no where gsm_no = m_cust.gsm_no and xq_type = m_cust.xq_type;

           select xq_detail into ls_out_content from mlogic_xq_detail
             where xq_type = m_cust.xq_type and seq_no = ln_seq_no;

           ls_gsm_no := m_cust.gsm_no;

           get_belong(ls_gsm_no,ls_dst_no);

           ls_smscenterid := ls_dst_no;

           ls_dst_no := ls_dst_no ||m_cust.xq_type;

     if ls_smscenterid = '09580' then
        ls_fee_type := '02';
        ln_fee_code := 10;
        ls_servicetype := 'QTQTZX';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
     else     
        ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费
     end if;

/*           ls_servicetype := m_xq_type.service_id;   
           ls_fee_type := '02';--按条计费
           ln_fee_code := to_number(m_xq_type.feevalue);

           ls_fee_user_type := '0';--对目的终端MSISDN计费*/

    --ls_servicetype := 'PSW';
    --ls_fee_type := '01';--免费
    --ln_fee_code := 0;



           Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
           data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
           Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
           0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
           commit ;
        end if;
      end loop;
      close c_cust;
      return;

exception
  when others then
      rollback;
end ;
/
