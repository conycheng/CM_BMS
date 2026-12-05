-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace trigger tr_ay_news
   after insert on mlogic_ay_new_info
   for each row
   
declare
  ls_gsm_no  varchar2(21);
  ls_fee_type  varchar2(10);
  ln_fee_code  number(8);
  ls_servicetype varchar2(20);
  ls_fee_user_type varchar2(1);
  ls_out_content varchar2(140);

  ls_dst_no varchar2(21);

  ls_smscenterid varchar2(21);
 
  cursor c_cust is select * from mlogic_ay_new where status ='A';
  m_cust c_cust%rowtype;
  
begin

      ls_fee_type := '01';--免费
      ln_fee_code := 0;
      ls_servicetype := 'PSW';
      ls_fee_user_type := '0';--对目的终端MSISDN计费

        /*ls_fee_type := '02';
        ln_fee_code := 50;
        ls_servicetype := 'YXZB';
        ls_fee_user_type := '0';--对目的终端MSISDN计费*/

    ls_out_content :=:new.info;    
    open c_cust;
    loop
      fetch c_cust into m_cust;
      if c_cust%notfound then
        exit;
      end if;  
      ls_gsm_no := m_cust.gsm_no;
      
      begin    
        insert into mlogic_ay_integral values(ls_gsm_no,1);
      exception 
        when others then
        update mlogic_ay_integral set integral = integral + 1 where gsm_no =ls_gsm_no;
      end;    
      
      
      if substr(ls_gsm_no,1,3) in ('130','131','132','133') then
        ls_dst_no := '80181';
        ls_smscenterid := '8018';
      else
        ls_dst_no := '095801';
        ls_smscenterid := '09580';      
      end if;
      
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid,
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery)
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_smscenterid,
      0,ls_servicetype,2,ls_fee_type,ln_fee_code,2,'N',sysdate,ls_fee_user_type,0);
    end loop;
    close c_cust;
end;   
/
show errors;
  